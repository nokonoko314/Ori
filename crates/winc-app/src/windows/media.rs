//! 動画と音声の再生：Windows に入っている Media Foundation を直接使う。
//!
//! ブラウザーの部品（[`super::webview`]）を使わないので、別のプロセスは起動しない。ファイルは
//! 少しずつ読まれ、使うメモリはファイルの大きさで増えない。
//!
//! 起動時間と常駐メモリを増やさないため、使う DLL は初めて表示するときに読み込む。Windows の
//! N エディションなど、再生の機能が入っていない PC でも Ori は起動できる。

// COM の呼び出しと子ウィンドウの操作。各 `unsafe` に `// SAFETY:` を付ける。
#![allow(unsafe_code)]

use std::ffi::c_void;
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::{Duration, Instant};

use winc_editor::panes::PaneId;
use windows::Win32::Foundation::RECT;
use windows::Win32::Graphics::Direct3D::{D3D_DRIVER_TYPE, D3D_DRIVER_TYPE_HARDWARE};
use windows::Win32::Graphics::Direct3D11::{
    D3D11_CREATE_DEVICE_BGRA_SUPPORT, D3D11_CREATE_DEVICE_VIDEO_SUPPORT, D3D11_SDK_VERSION,
    ID3D11Device, ID3D11Multithread,
};
use windows::Win32::Graphics::Dxgi::IDXGIDevice3;
use windows::Win32::Media::MediaFoundation::*;
use windows::Win32::System::Com::{CLSCTX_INPROC_SERVER, CoCreateInstance};
use windows::core::{BSTR, HRESULT, IUnknown, Interface, PCSTR, implement, s};
use windows_sys::Win32::Foundation::HWND;
use windows_sys::Win32::System::LibraryLoader::{
    GetProcAddress, LOAD_LIBRARY_SEARCH_SYSTEM32, LoadLibraryExW,
};
use windows_sys::Win32::UI::WindowsAndMessaging::{
    CreateWindowExW, DestroyWindow, SW_HIDE, SW_SHOWNA, SWP_NOACTIVATE, SWP_NOZORDER, SetWindowPos,
    ShowWindow, WS_CHILD, WS_CLIPSIBLINGS, WS_DISABLED,
};

/// `STATIC` を黒で塗る指定（`SS_BLACKRECT`）。
const SS_BLACKRECT: u32 = 4;

/// 再生するファイル。
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct Media {
    /// 文書の番号と版。ファイルが書き換えられると版が変わる。
    pub key: (u64, u64),
    pub path: PathBuf,
}

/// 画面に出ている動画か音声と、その場所（論理ピクセル）。
#[derive(Debug, Clone, PartialEq)]
pub(crate) struct Place {
    pub pane: PaneId,
    pub media: Media,
    pub area: cpui_render::Rect,
}

/// `places` のうち再生部品を置くもの。操作中の画面 `front` を優先し、そこが動画や音声でなければ
/// 今開いているもの（`open`）を続ける。どちらもなければ最初のものにする。
pub(crate) fn choose(places: &[Place], front: PaneId, open: Option<&Media>) -> Option<Place> {
    let find = |wanted: &dyn Fn(&Place) -> bool| places.iter().find(|place| wanted(place));
    find(&|place| place.pane == front)
        .or_else(|| find(&|place| Some(&place.media) == open))
        .or(places.first())
        .cloned()
}

/// 画面に出す再生の状態。
#[derive(Debug, Clone, Copy, PartialEq)]
pub(crate) struct Status {
    pub playing: bool,
    /// 再生位置と全体の長さ（秒）。長さが分かるまでは 0。
    pub position: f64,
    pub duration: f64,
    /// 映像があるか。
    pub video: bool,
    pub muted: bool,
    /// 音量（0〜1）。
    pub volume: f64,
}

/// 再生部品からの知らせ。部品のスレッドから呼ばれる。
#[implement(IMFMediaEngineNotify)]
struct Events {
    failed: Arc<AtomicBool>,
    wake: Box<dyn Fn() + Send + Sync>,
}

impl IMFMediaEngineNotify_Impl for Events_Impl {
    fn EventNotify(&self, event: u32, _: usize, _: u32) -> windows::core::Result<()> {
        let event = MF_MEDIA_ENGINE_EVENT(event as i32);
        if event == MF_MEDIA_ENGINE_EVENT_ERROR {
            self.failed.store(true, Ordering::Release);
        }
        // 再生中は `TIMEUPDATE` が約 0.25 秒ごとに届くので、時刻の表示もこれで進む。
        if matches!(
            event,
            MF_MEDIA_ENGINE_EVENT_ERROR
                | MF_MEDIA_ENGINE_EVENT_LOADEDMETADATA
                | MF_MEDIA_ENGINE_EVENT_FIRSTFRAMEREADY
                | MF_MEDIA_ENGINE_EVENT_DURATIONCHANGE
                | MF_MEDIA_ENGINE_EVENT_PLAYING
                | MF_MEDIA_ENGINE_EVENT_PAUSE
                | MF_MEDIA_ENGINE_EVENT_ENDED
                | MF_MEDIA_ENGINE_EVENT_SEEKED
                | MF_MEDIA_ENGINE_EVENT_TIMEUPDATE
        ) {
            (self.wake)();
        }
        Ok(())
    }
}

/// 映像を出す子ウィンドウ。無効にしてあるので、マウスの操作は親ウィンドウに届く。
struct Screen(HWND);

impl Drop for Screen {
    fn drop(&mut self) {
        // SAFETY: このスレッドが作成したウィンドウを一度だけ破棄する。
        unsafe { DestroyWindow(self.0) };
    }
}

/// 開いている再生部品。破棄すると閉じる。
struct Host {
    engine: IMFMediaEngine,
    /// 部品が描画しなくなってから破棄されるよう、`engine` より後に置く。
    screen: Option<Screen>,
    /// 映像を処理する GPU の部品。閉じたあとに [`release`] で片付ける。
    device: Option<ID3D11Device>,
    media: Media,
    failed: Arc<AtomicBool>,
    bounds: Option<RECT>,
    visible: bool,
    /// 移動したい位置と、部品に渡したか。前の移動が終わるまで次を渡さない。
    seek: Option<(f64, bool)>,
}

impl Drop for Host {
    fn drop(&mut self) {
        // SAFETY: 作成したスレッドで、有効な部品を一度だけ終了する。
        let _ = unsafe { self.engine.Shutdown() };
        if let Some(device) = self.device.take() {
            release(device);
        }
    }
}

/// `Shutdown` のあとの片付けは Windows の別のスレッドで進み、終わる前に GPU の部品を手放すと、
/// 映像用のメモリが残る。画面を止めないよう別のスレッドで終わりを待ち、メモリを返させる。
fn release(device: ID3D11Device) {
    /// 待つ時間の上限。
    const LIMIT: Duration = Duration::from_secs(3);
    struct Shared(ID3D11Device);
    // SAFETY: `video_device` が複数のスレッドからの利用を有効にした部品だけを渡す。
    unsafe impl Send for Shared {}
    let shared = Shared(device);
    let wait = move || {
        let shared = shared;
        let device = &shared.0;
        let Ok(counted) = device.cast::<IUnknown>() else {
            return;
        };
        let started = Instant::now();
        // SAFETY: 参照の数を調べるため 1 つ増やしてすぐ戻す。部品は `shared` が持っている。
        unsafe {
            loop {
                std::thread::sleep(Duration::from_millis(50));
                let table = counted.vtable();
                (table.AddRef)(counted.as_raw());
                // このスレッドが持つ 2 つだけになれば、再生部品は手放している。
                if (table.Release)(counted.as_raw()) <= 2 || started.elapsed() > LIMIT {
                    break;
                }
            }
            if let Ok(context) = device.GetImmediateContext() {
                context.ClearState();
                context.Flush();
            }
            if let Ok(device) = device.cast::<IDXGIDevice3>() {
                device.Trim();
            }
        }
    };
    // スレッドを作れないときは、部品をそのまま手放す。
    let _ = std::thread::Builder::new()
        .name("media-release".into())
        .spawn(wait);
}

/// 1 つのウィンドウの動画と音声の再生。
pub(crate) struct MediaPlayer {
    host: Option<Host>,
    failed: Option<Media>,
    /// この描画で画面に出した動画と音声。描画のあとに [`choose`] で選ぶ。
    pub places: Vec<Place>,
    /// 部品を置いている画面とファイル。
    pub shown: Option<(PaneId, Media)>,
    /// 閉じたファイルごとの再生位置。
    left: Vec<(PathBuf, f64)>,
    muted: bool,
    volume: f64,
}

impl Default for MediaPlayer {
    fn default() -> Self {
        MediaPlayer {
            host: None,
            failed: None,
            places: Vec::new(),
            shown: None,
            left: Vec::new(),
            muted: false,
            volume: 1.0,
        }
    }
}

impl MediaPlayer {
    /// 開いているファイル。再生できなかったものも含む。
    pub fn open(&self) -> Option<&Media> {
        (self.host.as_ref().map(|host| &host.media)).or(self.failed.as_ref())
    }

    /// 画面 `pane` の文書 `key` に部品を置いているか。
    pub fn shows(&self, pane: PaneId, key: (u64, u64)) -> bool {
        (self.shown.as_ref()).is_some_and(|(at, media)| *at == pane && media.key == key)
    }

    /// 今のファイルを再生できなかったか。
    pub fn failed(&self) -> bool {
        self.failed.is_some()
    }

    /// 失敗の記録を消し、次の描画で開き直す。
    pub fn retry(&mut self) {
        self.failed = None;
    }

    /// 再生の状態。開いていないときは `None`。
    pub fn status(&self) -> Option<Status> {
        let host = self.host.as_ref()?;
        let engine = &host.engine;
        // SAFETY: 有効な部品を、作成したスレッドで読む。
        let (paused, ended, now, length, video) = unsafe {
            (
                engine.IsPaused().as_bool(),
                engine.IsEnded().as_bool(),
                engine.GetCurrentTime(),
                engine.GetDuration(),
                engine.HasVideo().as_bool(),
            )
        };
        let duration = if length.is_finite() {
            length.max(0.0)
        } else {
            0.0
        };
        let position = host.seek.map_or(now, |(to, _)| to);
        Some(Status {
            playing: !paused && !ended,
            position: position.clamp(0.0, duration.max(0.0)),
            duration,
            video,
            muted: self.muted,
            volume: self.volume,
        })
    }

    /// `media` を開き、映像を親ウィンドウ `parent` の `bounds`（物理ピクセル）に出す。
    /// `covered` のときは映像だけを隠し、再生は続ける。
    pub fn show(
        &mut self,
        parent: isize,
        media: Media,
        bounds: RECT,
        covered: bool,
        wake: impl Fn() + Send + Sync + 'static,
    ) {
        if self.failed.as_ref() == Some(&media) {
            return;
        }
        self.failed = None;
        if self.host.as_ref().is_none_or(|host| host.media != media) {
            self.leave();
            match open(parent, &media, Box::new(wake)) {
                Ok(mut host) => {
                    let at = self.left.iter().position(|(path, _)| *path == media.path);
                    host.seek = at.map(|at| (self.left.swap_remove(at).1, false));
                    self.host = Some(host);
                    self.apply_volume();
                }
                Err(_) => {
                    self.failed = Some(media);
                    return;
                }
            }
        }
        let Some(host) = &mut self.host else { return };
        if host.failed.load(Ordering::Acquire) {
            self.host = None;
            self.failed = Some(media);
            return;
        }
        host.flush_seek();
        // SAFETY: 有効な部品を、作成したスレッドで読む。
        let visible = !covered && unsafe { host.engine.HasVideo() }.as_bool();
        host.place(bounds, visible);
    }

    /// 表示をやめて部品を閉じ、メモリを返す。再生位置は覚えておく。
    pub fn leave(&mut self) {
        self.failed = None;
        self.shown = None;
        let Some(status) = self.status() else { return };
        if let Some(host) = self.host.take() {
            // 長さが分かる前に離れたときは、渡せていない位置を残す。
            let at = host.seek.map_or(status.position, |(to, _)| to);
            let ended = status.duration > 0.0 && at >= status.duration - 0.05;
            if at > 0.0 && !ended {
                self.left.push((host.media.path.clone(), at));
            }
        }
    }

    /// 再生と一時停止を切り替える。最後まで再生したあとは最初から再生する。
    pub fn toggle(&mut self) {
        let Some(status) = self.status() else { return };
        let Some(host) = &self.host else { return };
        // SAFETY: 有効な部品を、作成したスレッドで操作する。
        let _ = unsafe {
            if status.playing {
                host.engine.Pause()
            } else {
                host.engine.Play()
            }
        };
    }

    /// 再生位置を `to` 秒に移す。
    pub fn seek(&mut self, to: f64) {
        let Some(status) = self.status() else { return };
        if let Some(host) = &mut self.host
            && status.duration > 0.0
        {
            host.seek = Some((to.clamp(0.0, status.duration), false));
            host.flush_seek();
        }
    }

    /// 音を消す、または戻す。
    pub fn toggle_mute(&mut self) {
        self.muted = !self.muted;
        self.apply_volume();
    }

    /// 音量（0〜1）を変える。消音は解除する。
    pub fn set_volume(&mut self, volume: f64) {
        self.volume = volume.clamp(0.0, 1.0);
        self.muted = false;
        self.apply_volume();
    }

    fn apply_volume(&self) {
        if let Some(host) = &self.host {
            // SAFETY: 有効な部品を、作成したスレッドで操作する。
            unsafe {
                let _ = host.engine.SetVolume(self.volume);
                let _ = host.engine.SetMuted(self.muted);
            }
        }
    }
}

impl Host {
    /// 待っている移動を、部品が受け取れるようになっていれば渡す。
    fn flush_seek(&mut self) {
        let Some((to, sent)) = self.seek else { return };
        // SAFETY: 有効な部品を、作成したスレッドで操作する。
        unsafe {
            // 長さと形式が分かる前（`HAVE_METADATA` より前）の移動は無視される。
            if self.engine.GetReadyState() < MF_MEDIA_ENGINE_READY_HAVE_METADATA.0 as u16
                || self.engine.IsSeeking().as_bool()
            {
                return;
            }
            if sent {
                self.seek = None;
            } else {
                let sent = self.engine.SetCurrentTime(to).is_ok();
                self.seek = sent.then_some((to, true));
            }
        }
    }

    fn place(&mut self, bounds: RECT, visible: bool) {
        let Some(screen) = &self.screen else { return };
        // SAFETY: このスレッドが作成した有効なウィンドウと部品を操作する。
        unsafe {
            if self.bounds != Some(bounds) {
                let (w, h) = (bounds.right - bounds.left, bounds.bottom - bounds.top);
                let flags = SWP_NOACTIVATE | SWP_NOZORDER;
                let top = std::ptr::null_mut();
                SetWindowPos(screen.0, top, bounds.left, bounds.top, w, h, flags);
                if let Ok(engine) = self.engine.cast::<IMFMediaEngineEx>() {
                    let whole = RECT {
                        left: 0,
                        top: 0,
                        right: w,
                        bottom: h,
                    };
                    let _ = engine.UpdateVideoStream(None, Some(&whole), None);
                }
                self.bounds = Some(bounds);
            }
            if self.visible != visible {
                ShowWindow(screen.0, if visible { SW_SHOWNA } else { SW_HIDE });
                self.visible = visible;
            }
        }
    }
}

/// システムの DLL `library` にある関数 `name` の位置。DLL は読み込んだままにする。
fn system_function(library: &str, name: PCSTR) -> Option<unsafe extern "system" fn() -> isize> {
    let library: Vec<u16> = library.encode_utf16().chain([0]).collect();
    // SAFETY: どちらも終端のある文字列。検索先はシステムのフォルダーに限る。
    unsafe {
        let library = LoadLibraryExW(
            library.as_ptr(),
            std::ptr::null_mut(),
            LOAD_LIBRARY_SEARCH_SYSTEM32,
        );
        if library.is_null() {
            return None;
        }
        GetProcAddress(library, name.0)
    }
}

fn missing() -> windows::core::Error {
    windows::core::Error::from(windows::Win32::Foundation::E_NOTIMPL)
}

/// Media Foundation の関数。初めて使うときに読み込み、準備を済ませる。
#[derive(Clone, Copy)]
struct Foundation {
    create_attributes: unsafe extern "system" fn(*mut *mut c_void, u32) -> HRESULT,
    create_device_manager: unsafe extern "system" fn(*mut u32, *mut *mut c_void) -> HRESULT,
}

fn foundation() -> windows::core::Result<Foundation> {
    type Startup = unsafe extern "system" fn(u32, u32) -> HRESULT;
    static READY: std::sync::OnceLock<Option<Foundation>> = std::sync::OnceLock::new();
    let ready = READY.get_or_init(|| {
        let find = |name| system_function("mfplat.dll", name);
        // SAFETY: 型は mfapi.h の宣言と一致する。
        unsafe {
            let startup = std::mem::transmute::<unsafe extern "system" fn() -> isize, Startup>(
                find(s!("MFStartup"))?,
            );
            let functions = Foundation {
                create_attributes: std::mem::transmute::<
                    unsafe extern "system" fn() -> isize,
                    unsafe extern "system" fn(*mut *mut c_void, u32) -> HRESULT,
                >(find(s!("MFCreateAttributes"))?),
                create_device_manager: std::mem::transmute::<
                    unsafe extern "system" fn() -> isize,
                    unsafe extern "system" fn(*mut u32, *mut *mut c_void) -> HRESULT,
                >(find(s!("MFCreateDXGIDeviceManager"))?),
            };
            startup(MF_VERSION, MFSTARTUP_LITE)
                .is_ok()
                .then_some(functions)
        }
    });
    ready.ok_or_else(missing)
}

/// 映像を GPU で処理するための部品。使えない PC では `None`（CPU で処理する）。
fn video_device(foundation: Foundation) -> Option<(ID3D11Device, IMFDXGIDeviceManager)> {
    type Create = unsafe extern "system" fn(
        *mut c_void,
        D3D_DRIVER_TYPE,
        *mut c_void,
        u32,
        *const c_void,
        u32,
        u32,
        *mut *mut c_void,
        *mut c_void,
        *mut *mut c_void,
    ) -> HRESULT;
    let create = system_function("d3d11.dll", s!("D3D11CreateDevice"))?;
    let null = std::ptr::null_mut();
    // SAFETY: 型は d3d11.h の宣言と一致する。成功したときに返る参照は一度だけ受け取る。
    unsafe {
        let create = std::mem::transmute::<unsafe extern "system" fn() -> isize, Create>(create);
        let flags = D3D11_CREATE_DEVICE_VIDEO_SUPPORT.0 | D3D11_CREATE_DEVICE_BGRA_SUPPORT.0;
        let mut device = null;
        create(
            null,
            D3D_DRIVER_TYPE_HARDWARE,
            null,
            flags,
            std::ptr::null(),
            0,
            D3D11_SDK_VERSION,
            &mut device,
            null,
            std::ptr::null_mut(),
        )
        .ok()
        .ok()?;
        let device = ID3D11Device::from_raw(device);
        // 再生部品は別のスレッドからも使う。
        let _ = (device.cast::<ID3D11Multithread>().ok()?).SetMultithreadProtected(true);
        let (mut token, mut manager) = (0, null);
        (foundation.create_device_manager)(&mut token, &mut manager)
            .ok()
            .ok()?;
        let manager = IMFDXGIDeviceManager::from_raw(manager);
        manager.ResetDevice(&device, token).ok()?;
        Some((device, manager))
    }
}

/// `media` を開いた再生部品を作る。読み込みは部品のスレッドで進む。
fn open(
    parent: isize,
    media: &Media,
    wake: Box<dyn Fn() + Send + Sync>,
) -> windows::core::Result<Host> {
    let foundation = foundation()?;
    let audio = winc_preview::media::is_audio(&media.path);
    let failed = Arc::new(AtomicBool::new(false));
    let events: IMFMediaEngineNotify = Events {
        failed: failed.clone(),
        wake,
    }
    .into();
    // SAFETY: 部品はこのスレッドで作って使う。渡すウィンドウは `Host` が部品より長く持つ。
    unsafe {
        let mut attributes = std::ptr::null_mut();
        (foundation.create_attributes)(&mut attributes, 3).ok()?;
        let attributes = IMFAttributes::from_raw(attributes);
        attributes.SetUnknown(&MF_MEDIA_ENGINE_CALLBACK, &events.cast::<IUnknown>()?)?;
        let (mut screen, mut device) = (None, None);
        if !audio {
            let window = create_screen(parent)?;
            attributes.SetUINT64(&MF_MEDIA_ENGINE_PLAYBACK_HWND, window.0 as usize as u64)?;
            screen = Some(window);
            if let Some((gpu, manager)) = video_device(foundation) {
                attributes.SetUnknown(&MF_MEDIA_ENGINE_DXGI_MANAGER, &manager)?;
                device = Some(gpu);
            }
        }
        let factory: IMFMediaEngineClassFactory =
            CoCreateInstance(&CLSID_MFMediaEngineClassFactory, None, CLSCTX_INPROC_SERVER)?;
        let flags = if audio {
            MF_MEDIA_ENGINE_AUDIOONLY.0 as u32
        } else {
            0
        };
        let host = Host {
            engine: factory.CreateInstance(flags, &attributes)?,
            screen,
            device,
            media: media.clone(),
            failed,
            bounds: None,
            visible: false,
            seek: None,
        };
        host.engine.SetPreload(MF_MEDIA_ENGINE_PRELOAD_AUTOMATIC)?;
        host.engine.SetSource(&source(&media.path))?;
        Ok(host)
    }
}

/// 部品に渡すファイルの位置。
fn source(path: &Path) -> BSTR {
    BSTR::from(path.to_string_lossy().as_ref())
}

fn create_screen(parent: isize) -> windows::core::Result<Screen> {
    let class: Vec<u16> = "STATIC".encode_utf16().chain([0]).collect();
    let null = std::ptr::null_mut();
    // SAFETY: `parent` はこのスレッドの有効なウィンドウ。クラスはシステムのもの。
    let window = unsafe {
        CreateWindowExW(
            0,
            class.as_ptr(),
            std::ptr::null(),
            WS_CHILD | WS_DISABLED | WS_CLIPSIBLINGS | SS_BLACKRECT,
            0,
            0,
            0,
            0,
            parent as HWND,
            null,
            null,
            std::ptr::null(),
        )
    };
    if window.is_null() {
        return Err(windows::core::Error::from_thread());
    }
    Ok(Screen(window))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn place(pane: u32, key: u64) -> Place {
        Place {
            pane: PaneId(pane),
            media: Media {
                key: (key, 0),
                path: PathBuf::from("a.mp4"),
            },
            area: cpui_render::Rect::default(),
        }
    }

    #[test]
    fn the_player_stays_while_another_pane_is_used() {
        let places = [place(1, 10), place(2, 20)];
        let chosen = |front, open: Option<&Media>| {
            choose(&places, PaneId(front), open).map(|place| place.media.key.0)
        };
        // 操作中の画面が動画なら、それを開く。
        assert_eq!(chosen(1, Some(&places[1].media)), Some(10));
        // 文章の画面（3）を操作している間は、開いているものを続ける。
        assert_eq!(chosen(3, Some(&places[1].media)), Some(20));
        // 何も開いていなければ、見えている最初のものを開く。
        assert_eq!(chosen(3, None), Some(10));
        assert_eq!(choose(&[], PaneId(1), Some(&places[0].media)), None);
    }
}
