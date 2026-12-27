//! HTML プレビュー：Edge と同じ表示部品（WebView2）を編集領域に重ねる。
//!
//! 起動時間と常駐メモリを増やさないため、HTML のプレビューを初めて表示したときにだけ部品を作り、
//! 表示しなくなって [`IDLE_CLOSE`] が過ぎたら閉じる（閉じるとブラウザー側のプロセスも終了する）。
//!
//! ページは `file://` ではなく仮のホスト [`ORIGIN`] から渡す。保存していない編集内容をそのまま
//! 表示でき、読める範囲をフォルダー `root` の中に限定できる。

// COM の呼び出しと子ウィンドウの操作。各 `unsafe` に `// SAFETY:` を付ける。
#![allow(unsafe_code)]

use std::cell::{Cell, RefCell};
use std::path::{Path, PathBuf};
use std::rc::Rc;
use std::time::{Duration, Instant};

use webview2_com::Microsoft::Web::WebView2::Win32::*;
use webview2_com::{
    AcceleratorKeyPressedEventHandler, CreateCoreWebView2ControllerCompletedHandler,
    CreateCoreWebView2EnvironmentCompletedHandler, NavigationStartingEventHandler,
    NewWindowRequestedEventHandler, PermissionRequestedEventHandler, ProcessFailedEventHandler,
    WebResourceRequestedEventHandler, take_pwstr,
};
use windows::Win32::Foundation::{E_POINTER, HWND, LPARAM, RECT, WPARAM};
use windows::Win32::UI::Shell::SHCreateMemStream;
use windows::core::{BOOL, HSTRING, PCWSTR, PWSTR};
use windows_sys::Win32::UI::Input::KeyboardAndMouse::{
    GetFocus, GetKeyState, SetFocus, VK_CONTROL, VK_MENU,
};
use windows_sys::Win32::UI::WindowsAndMessaging::{IsChild, PostMessageW, WM_KEYDOWN};

/// プレビューするページの仮のホスト。
const ORIGIN: &str = "https://ori.preview/";
/// 表示しなくなってから部品を閉じるまでの時間。タブを行き来する間は開いたままにする。
const IDLE_CLOSE: Duration = Duration::from_secs(20);
/// HTML ファイルにマウスを乗せてから部品を起動するまでの時間。通り過ぎただけでは起動しない。
const WARM_DELAY: Duration = Duration::from_millis(60);
/// 入力が止まってからプレビューを更新するまでの時間。
const RELOAD_DELAY: Duration = Duration::from_millis(250);
/// 1 ファイルとして渡す大きさの上限（64 MiB）。
const MAX_FILE: u64 = 64 << 20;

/// 表示するページ。
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct Page {
    /// 文書の番号と版。版だけが変わったときは同じ位置のまま再読み込みする。
    pub key: (u64, u64),
    /// ページから読めるフォルダー。
    pub root: PathBuf,
    /// `root` から見たページの位置（`/` 区切り）。
    pub name: String,
    /// ユーザーが開いたフォルダーの中のページか。そうでないときは、同じフォルダーの別の文書を
    /// スクリプトから読ませない（ダウンロードした HTML を開いた場合など）。
    pub trusted: bool,
}

/// 表示中のページと、部品の呼び出しから参照する内容。
#[derive(Default)]
struct Served {
    root: PathBuf,
    name: String,
    html: String,
    trusted: bool,
    /// 本体のページとして移動した先。`trusted` でないときも表示を許す。
    visited: String,
}

/// 部品の呼び出しと共有する状態。
#[derive(Default)]
struct Shared {
    controller: RefCell<Option<ICoreWebView2Controller>>,
    environment: RefCell<Option<ICoreWebView2Environment>>,
    served: RefCell<Served>,
    failed: RefCell<Option<String>>,
    /// 作成中に閉じられた：できあがったら捨てる。
    closed: Cell<bool>,
}

/// 開いている部品。破棄すると閉じる。
struct Host {
    shared: Rc<Shared>,
    /// 最後に読み込ませたページ。
    loaded: Option<Page>,
    bounds: Option<RECT>,
    visible: bool,
}

impl Drop for Host {
    fn drop(&mut self) {
        self.shared.closed.set(true);
        if let Some(controller) = self.shared.controller.take() {
            // SAFETY: 作成したスレッドで、有効な部品を一度だけ閉じる。
            let _ = unsafe { controller.Close() };
        }
    }
}

/// 1 つのウィンドウの HTML プレビュー。
#[derive(Default)]
pub(crate) struct WebPreview {
    host: Option<Host>,
    failed: Option<String>,
    /// 表示しなくなった時刻。
    idle: Option<Instant>,
    /// 編集に追い付くために更新する版と時刻。
    due: Option<(u64, Instant)>,
    /// HTML ファイルにマウスを乗せた時刻。
    aimed: Option<Instant>,
}

impl WebPreview {
    /// 表示できなかった理由。
    pub fn failed(&self) -> Option<&str> {
        self.failed.as_deref()
    }

    /// 部品が動いているか。
    pub fn running(&self) -> bool {
        self.host.is_some()
    }

    /// 失敗の記録を消し、次の描画で作り直す。
    pub fn retry(&mut self) {
        self.host = None;
        self.failed = None;
        self.due = None;
    }

    /// `page` を親ウィンドウ `parent` の `bounds`（物理ピクセル）に表示する。
    ///
    /// `html` は内容が必要なときだけ呼ぶ。`wake` は部品の用意が済んだときに再描画を頼む。
    pub fn show(
        &mut self,
        parent: isize,
        page: Page,
        bounds: RECT,
        now: Instant,
        html: impl FnOnce() -> String,
        wake: impl Fn() + 'static,
    ) {
        self.idle = None;
        if let Some(host) = &self.host
            && let Some(reason) = host.shared.failed.take()
        {
            self.failed = Some(reason);
            self.host = None;
        }
        if self.failed.is_some() {
            return;
        }
        let host = match &mut self.host {
            Some(host) => host,
            None => {
                let shared = Rc::new(Shared::default());
                if let Err(e) = open(parent, &shared, wake) {
                    self.failed = Some(e.message());
                    return;
                }
                self.host.insert(Host {
                    shared,
                    loaded: None,
                    bounds: None,
                    visible: true,
                })
            }
        };
        let controller = host.shared.controller.borrow().clone();
        let Some(controller) = controller else {
            return;
        };
        // SAFETY: 有効な部品を、作成したスレッドで操作する。
        let Ok(view) = (unsafe { controller.CoreWebView2() }) else {
            return;
        };
        let same = host.loaded.as_ref().is_some_and(|old| {
            old.key.0 == page.key.0 && old.root == page.root && old.name == page.name
        });
        let stale = host.loaded.as_ref() != Some(&page);
        let ready = if !same {
            self.due = None;
            true
        } else if stale {
            // 入力のたびに待ち直し、入力が止まってから更新する。
            let at = match self.due {
                Some((version, at)) if version == page.key.1 => at,
                _ => now + RELOAD_DELAY,
            };
            self.due = Some((page.key.1, at));
            now >= at
        } else {
            false
        };
        if stale && ready {
            self.due = None;
            let url = page_url(&page.name);
            *host.shared.served.borrow_mut() = Served {
                root: std::fs::canonicalize(&page.root).unwrap_or_else(|_| page.root.clone()),
                name: page.name.clone(),
                html: html(),
                trusted: page.trusted,
                visited: page.name.clone(),
            };
            // SAFETY: 同上。`source` は `take_pwstr` が解放する。
            unsafe {
                let mut source = PWSTR::null();
                let current = view.Source(&mut source).map(|()| take_pwstr(source));
                let here = current.is_ok_and(|s| s.split('#').next() == Some(url.as_str()));
                let _ = if same && here {
                    view.Reload()
                } else if same {
                    // ページ内のリンクで別のページへ移っている：編集しても引き戻さない。
                    Ok(())
                } else {
                    view.Navigate(&HSTRING::from(url))
                };
            }
            host.loaded = Some(page);
        }
        // SAFETY: 同上。
        unsafe {
            if host.bounds != Some(bounds) {
                let _ = controller.SetBounds(bounds);
                host.bounds = Some(bounds);
            }
            if !host.visible {
                let _ = controller.SetIsVisible(true);
                host.visible = true;
            }
        }
    }

    /// マウスが HTML ファイルに乗っているか（`aimed`）を伝える。乗ったままなら、開く前に部品を
    /// 見えない状態で起動しておく。開かれなければ [`IDLE_CLOSE`] 後に閉じる。次に呼ぶ時刻を返す。
    pub fn warm(
        &mut self,
        parent: isize,
        aimed: bool,
        now: Instant,
        wake: impl Fn() + 'static,
    ) -> Option<Instant> {
        if !aimed {
            self.aimed = None;
            return None;
        }
        if self.host.is_some() || self.failed.is_some() {
            // 乗せている間は閉じない。
            if let Some(idle) = &mut self.idle {
                *idle = now;
            }
            return None;
        }
        let at = *self.aimed.get_or_insert(now) + WARM_DELAY;
        if now < at {
            return Some(at);
        }
        let shared = Rc::new(Shared::default());
        // 失敗しても、開くときにもう一度試して理由を表示する。
        if open(parent, &shared, wake).is_ok() {
            self.host = Some(Host {
                shared,
                loaded: None,
                bounds: None,
                visible: false,
            });
            self.idle = Some(now);
        }
        None
    }

    /// 表示をやめる。`release` のときは [`IDLE_CLOSE`] 後に部品を閉じる。
    pub fn hide(&mut self, parent: isize, release: bool, now: Instant) {
        if release {
            self.failed = None;
        }
        let Some(host) = &mut self.host else {
            return;
        };
        self.idle = if release {
            self.idle.or(Some(now))
        } else {
            None
        };
        if !host.visible {
            return;
        }
        take_focus(parent);
        if let Some(controller) = host.shared.controller.borrow().as_ref() {
            // SAFETY: 有効な部品を、作成したスレッドで操作する。
            let _ = unsafe { controller.SetIsVisible(false) };
            host.visible = false;
        }
    }

    /// 次に処理が必要な時刻と、いま再描画が必要かを返す。閉じる時刻を過ぎた部品は閉じる。
    pub fn tick(&mut self, now: Instant) -> (Option<Instant>, bool) {
        if let Some(at) = self.idle.map(|at| at + IDLE_CLOSE) {
            if now < at {
                return (Some(at), false);
            }
            self.host = None;
            self.idle = None;
            self.due = None;
            return (None, false);
        }
        match self.due {
            Some((_, at)) if now >= at => (None, true),
            Some((_, at)) => (Some(at), false),
            None => (None, false),
        }
    }

    /// ウィンドウが動いたことを伝える（ページ内のメニューの位置に使われる）。
    pub fn moved(&self) {
        if let Some(host) = &self.host
            && let Some(controller) = host.shared.controller.borrow().as_ref()
        {
            // SAFETY: 有効な部品を、作成したスレッドで操作する。
            let _ = unsafe { controller.NotifyParentWindowPositionChanged() };
        }
    }
}

/// ページにあるキーボードの入力先をウィンドウ `parent` に戻す。
pub(crate) fn take_focus(parent: isize) {
    let parent = parent as windows_sys::Win32::Foundation::HWND;
    // SAFETY: `parent` は呼び出し側が持つ有効なウィンドウで、このスレッドが作成したもの。
    unsafe {
        let focus = GetFocus();
        if !focus.is_null() && IsChild(parent, focus) != 0 {
            SetFocus(parent);
        }
    }
}

/// `name` を表示する URL。
fn page_url(name: &str) -> String {
    let mut url = ORIGIN.to_owned();
    for byte in name.bytes() {
        match byte {
            b'a'..=b'z' | b'A'..=b'Z' | b'0'..=b'9' | b'-' | b'_' | b'.' | b'~' | b'/' => {
                url.push(char::from(byte));
            }
            _ => url.push_str(&format!("%{byte:02X}")),
        }
    }
    url
}

/// 仮のホストの URL が指す位置。ほかのホストのときは `None`。
fn local_name(url: &str) -> Option<String> {
    let rest = url.strip_prefix(ORIGIN)?;
    let path = rest.split(['?', '#']).next().unwrap_or_default();
    let mut bytes = Vec::with_capacity(path.len());
    let mut rest = path.as_bytes();
    while let [first, tail @ ..] = rest {
        rest = tail;
        if *first == b'%'
            && let [a, b, tail @ ..] = tail
            && let (Some(a), Some(b)) = (char::from(*a).to_digit(16), char::from(*b).to_digit(16))
        {
            bytes.push((a * 16 + b) as u8);
            rest = tail;
        } else {
            bytes.push(*first);
        }
    }
    let mut name = String::from_utf8(bytes).ok()?;
    if name.is_empty() || name.ends_with('/') {
        name.push_str("index.html");
    }
    Some(name)
}

/// `root` の中の `name` を指すファイル。外を指すときや、ないときは `None`。
///
/// `root` は正規化済み。シンボリックリンクの先も正規化して確かめる。
fn resolve(root: &Path, name: &str) -> Option<PathBuf> {
    // `:` はドライブと代替データストリーム、`\` は別の区切り、`..` は外への移動に使える。
    let safe = |part: &str| !part.is_empty() && part != ".." && !part.contains([':', '\\', '\0']);
    if !name.split('/').all(safe) {
        return None;
    }
    let path = std::fs::canonicalize(root.join(name)).ok()?;
    (path.starts_with(root) && path.is_file()).then_some(path)
}

/// 拡張子に対応する Content-Type。
fn content_type(name: &str) -> &'static str {
    let extension = name.rsplit_once('.').map_or("", |(_, e)| e);
    match extension.to_ascii_lowercase().as_str() {
        "html" | "htm" => "text/html",
        "xhtml" => "application/xhtml+xml",
        "css" => "text/css",
        "js" | "mjs" => "text/javascript",
        "json" | "map" => "application/json",
        "svg" => "image/svg+xml",
        "png" => "image/png",
        "jpg" | "jpeg" => "image/jpeg",
        "gif" => "image/gif",
        "webp" => "image/webp",
        "avif" => "image/avif",
        "ico" => "image/x-icon",
        "woff" => "font/woff",
        "woff2" => "font/woff2",
        "ttf" => "font/ttf",
        "otf" => "font/otf",
        "mp4" => "video/mp4",
        "webm" => "video/webm",
        "mp3" => "audio/mpeg",
        "wav" => "audio/wav",
        "ogg" => "audio/ogg",
        "wasm" => "application/wasm",
        "pdf" => "application/pdf",
        "txt" | "md" | "csv" => "text/plain",
        _ => "application/octet-stream",
    }
}

/// 要求への答え：状態、Content-Type、内容。
fn answer(served: &Served, url: &str, reads_text: bool) -> (i32, &'static str, Vec<u8>) {
    let Some(name) = local_name(url) else {
        return (404, "text/plain", Vec::new());
    };
    if name == served.name {
        // 編集領域の文字は UTF-8 で渡す（元のファイルの文字コードによらない）。
        let kind = if content_type(&name) == "application/xhtml+xml" {
            "application/xhtml+xml; charset=utf-8"
        } else {
            "text/html; charset=utf-8"
        };
        return (200, kind, served.html.clone().into_bytes());
    }
    if reads_text && !served.trusted && name != served.visited {
        return (403, "text/plain", Vec::new());
    }
    let Some(path) = resolve(&served.root, &name) else {
        return (404, "text/plain", Vec::new());
    };
    if path.metadata().map_or(true, |m| m.len() > MAX_FILE) {
        return (413, "text/plain", Vec::new());
    }
    match std::fs::read(&path) {
        Ok(bytes) => (200, content_type(&name), bytes),
        Err(_) => (404, "text/plain", Vec::new()),
    }
}

/// `Range` 要求（`bytes=開始-終了`）が指す範囲。終わりは含まない。読めない書き方なら `None`。
///
/// 動画と音声は、これに答えないと再生位置を動かせない。
fn requested_range(header: &str, len: usize) -> Option<std::ops::Range<usize>> {
    let (start, end) = header.trim().strip_prefix("bytes=")?.split_once('-')?;
    let range = if start.is_empty() {
        len.saturating_sub(end.parse().ok()?)..len
    } else {
        let end = match end {
            "" => len,
            end => end.parse::<usize>().ok()?.saturating_add(1).min(len),
        };
        start.parse().ok()?..end
    };
    (range.start < range.end).then_some(range)
}

/// 部品の作成を始める。できあがると `shared` に入れて `wake` を呼ぶ。
fn open(
    parent: isize,
    shared: &Rc<Shared>,
    wake: impl Fn() + 'static,
) -> windows::core::Result<()> {
    let data = winc_config::files::cache_dir()
        .unwrap_or_else(|| std::env::temp_dir().join("ori"))
        .join("webview");
    let _ = std::fs::create_dir_all(&data);
    let shared = shared.clone();
    let wake = Rc::new(wake);
    let failed = {
        let (shared, wake) = (shared.clone(), wake.clone());
        move |error: windows::core::Error| {
            *shared.failed.borrow_mut() = Some(error.message());
            wake();
        }
    };
    let created = CreateCoreWebView2EnvironmentCompletedHandler::create(Box::new(
        move |result, environment| {
            let environment = match result.and(environment.ok_or_else(|| E_POINTER.into())) {
                Ok(environment) => environment,
                Err(e) => {
                    failed(e);
                    return Ok(());
                }
            };
            if shared.closed.get() {
                return Ok(());
            }
            *shared.environment.borrow_mut() = Some(environment.clone());
            let failed = failed.clone();
            let done = CreateCoreWebView2ControllerCompletedHandler::create(Box::new(
                move |result, controller| {
                    let ready = result
                        .and(controller.ok_or_else(|| E_POINTER.into()))
                        .and_then(|controller| {
                            if shared.closed.get() {
                                // SAFETY: 受け取ったばかりの有効な部品。
                                return unsafe { controller.Close() };
                            }
                            prepare(&controller, parent, &shared, wake.clone())?;
                            *shared.controller.borrow_mut() = Some(controller);
                            Ok(())
                        });
                    match ready {
                        Ok(()) => wake(),
                        Err(e) => failed(e),
                    }
                    Ok(())
                },
            ));
            // SAFETY: `parent` はこのスレッドのウィンドウ。閉じるより先に部品を破棄する。
            unsafe { environment.CreateCoreWebView2Controller(HWND(parent as *mut _), &done) }
        },
    ));
    // SAFETY: 文字列は呼び出しの間有効。COM は winit がこのスレッドで初期化済み。
    unsafe {
        CreateCoreWebView2EnvironmentWithOptions(
            PCWSTR::null(),
            &HSTRING::from(data.as_os_str()),
            None,
            &created,
        )
    }
}

/// 部品の設定と呼び出しの登録。
fn prepare(
    controller: &ICoreWebView2Controller,
    parent: isize,
    shared: &Rc<Shared>,
    wake: Rc<impl Fn() + 'static>,
) -> windows::core::Result<()> {
    let mut token = 0;
    // SAFETY: 有効な部品を作成したスレッドで設定する。出力先は呼び出しの間有効。
    unsafe {
        let view = controller.CoreWebView2()?;
        let settings = view.Settings()?;
        // プレビューにはアプリとの通信を許さない。
        settings.SetAreHostObjectsAllowed(false)?;
        settings.SetIsWebMessageEnabled(false)?;
        settings.SetIsStatusBarEnabled(false)?;

        view.AddWebResourceRequestedFilter(
            &HSTRING::from(format!("{ORIGIN}*")),
            COREWEBVIEW2_WEB_RESOURCE_CONTEXT_ALL,
        )?;
        let state = Rc::downgrade(shared);
        view.add_WebResourceRequested(
            &WebResourceRequestedEventHandler::create(Box::new(move |_, args| {
                let (Some(state), Some(args)) = (state.upgrade(), args) else {
                    return Ok(());
                };
                let Some(environment) = state.environment.borrow().clone() else {
                    return Ok(());
                };
                let mut uri = PWSTR::null();
                args.Request()?.Uri(&mut uri)?;
                let mut context = COREWEBVIEW2_WEB_RESOURCE_CONTEXT_ALL;
                args.ResourceContext(&mut context)?;
                // 画像、CSS、スクリプト、フォント、音声、動画はページから中身を読み出せない。
                let reads_text = ![
                    COREWEBVIEW2_WEB_RESOURCE_CONTEXT_IMAGE,
                    COREWEBVIEW2_WEB_RESOURCE_CONTEXT_STYLESHEET,
                    COREWEBVIEW2_WEB_RESOURCE_CONTEXT_SCRIPT,
                    COREWEBVIEW2_WEB_RESOURCE_CONTEXT_FONT,
                    COREWEBVIEW2_WEB_RESOURCE_CONTEXT_MEDIA,
                ]
                .contains(&context);
                let (mut status, kind, mut body) =
                    answer(&state.served.borrow(), &take_pwstr(uri), reads_text);
                let mut headers = format!(
                    "Content-Type: {kind}\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nAccept-Ranges: bytes"
                );
                let mut range = PWSTR::null();
                // `Range` がない要求ではエラーが返る。そのときは全体を渡す。
                if status == 200
                    && args
                        .Request()?
                        .Headers()?
                        .GetHeader(&HSTRING::from("Range"), &mut range)
                        .is_ok()
                    && let Some(part) = requested_range(&take_pwstr(range), body.len())
                {
                    headers.push_str(&format!(
                        "\r\nContent-Range: bytes {}-{}/{}",
                        part.start,
                        part.end - 1,
                        body.len()
                    ));
                    body = body[part].to_vec();
                    status = 206;
                }
                let response = environment.CreateWebResourceResponse(
                    SHCreateMemStream(Some(&body)).as_ref(),
                    status,
                    &HSTRING::from(match status {
                        200 => "OK",
                        206 => "Partial Content",
                        _ => "Error",
                    }),
                    &HSTRING::from(headers),
                )?;
                args.SetResponse(&response)
            })),
            &mut token,
        )?;

        let state = Rc::downgrade(shared);
        view.add_NavigationStarting(
            &NavigationStartingEventHandler::create(Box::new(move |_, args| {
                let Some(args) = args else {
                    return Ok(());
                };
                let mut uri = PWSTR::null();
                args.Uri(&mut uri)?;
                let uri = take_pwstr(uri);
                if let Some(name) = local_name(&uri) {
                    if let Some(state) = state.upgrade() {
                        state.served.borrow_mut().visited = name;
                    }
                    return Ok(());
                }
                if uri.starts_with("about:") {
                    return Ok(());
                }
                // 外のページはプレビューの中では開かず、クリックしたときだけブラウザーへ渡す。
                args.SetCancel(true)?;
                let mut clicked = BOOL::default();
                args.IsUserInitiated(&mut clicked)?;
                if clicked.as_bool() {
                    open_outside(uri);
                }
                Ok(())
            })),
            &mut token,
        )?;

        view.add_NewWindowRequested(
            &NewWindowRequestedEventHandler::create(Box::new(move |view, args| {
                let Some(args) = args else {
                    return Ok(());
                };
                args.SetHandled(true)?;
                let mut clicked = BOOL::default();
                args.IsUserInitiated(&mut clicked)?;
                let mut uri = PWSTR::null();
                args.Uri(&mut uri)?;
                let uri = take_pwstr(uri);
                if !clicked.as_bool() {
                    return Ok(());
                }
                match (local_name(&uri), view) {
                    (Some(_), Some(view)) => view.Navigate(&HSTRING::from(uri)),
                    (Some(_), None) => Ok(()),
                    (None, _) => {
                        open_outside(uri);
                        Ok(())
                    }
                }
            })),
            &mut token,
        )?;

        // カメラ、マイク、位置情報などは求められても許可しない。
        view.add_PermissionRequested(
            &PermissionRequestedEventHandler::create(Box::new(|_, args| match args {
                Some(args) => args.SetState(COREWEBVIEW2_PERMISSION_STATE_DENY),
                None => Ok(()),
            })),
            &mut token,
        )?;

        let state = Rc::downgrade(shared);
        view.add_ProcessFailed(
            &ProcessFailedEventHandler::create(Box::new(move |_, args| {
                let mut kind = COREWEBVIEW2_PROCESS_FAILED_KIND_BROWSER_PROCESS_EXITED;
                if let Some(args) = args {
                    args.ProcessFailedKind(&mut kind)?;
                }
                let fatal = kind == COREWEBVIEW2_PROCESS_FAILED_KIND_BROWSER_PROCESS_EXITED
                    || kind == COREWEBVIEW2_PROCESS_FAILED_KIND_RENDER_PROCESS_EXITED;
                if let Some(state) = state.upgrade().filter(|_| fatal) {
                    *state.failed.borrow_mut() = Some("WebView2".to_owned());
                    wake();
                }
                Ok(())
            })),
            &mut token,
        )?;

        controller.add_AcceleratorKeyPressed(
            &AcceleratorKeyPressedEventHandler::create(Box::new(move |_, args| {
                let Some(args) = args else {
                    return Ok(());
                };
                let mut kind = COREWEBVIEW2_KEY_EVENT_KIND_KEY_UP;
                args.KeyEventKind(&mut kind)?;
                let mut key = 0;
                args.VirtualKey(&mut key)?;
                let mut detail = 0;
                args.KeyEventLParam(&mut detail)?;
                let down = |key: u16| GetKeyState(i32::from(key)) < 0;
                if kind == COREWEBVIEW2_KEY_EVENT_KIND_KEY_DOWN
                    && down(VK_CONTROL)
                    && !down(VK_MENU)
                    && belongs_to_app(key)
                {
                    // 保存やタブの切り替えはアプリのショートカットとして扱う。
                    args.SetHandled(true)?;
                    let parent = parent as windows_sys::Win32::Foundation::HWND;
                    SetFocus(parent);
                    let (WPARAM(w), LPARAM(l)) = (WPARAM(key as usize), LPARAM(detail as isize));
                    PostMessageW(parent, WM_KEYDOWN, w, l);
                }
                Ok(())
            })),
            &mut token,
        )?;
    }
    Ok(())
}

/// Ctrl と一緒に押された `key` をページではなくアプリに渡すか。
///
/// コピー、貼り付け、全選択、元に戻す、検索、拡大縮小、再読み込みはページの操作に残す。
fn belongs_to_app(key: u32) -> bool {
    const TAB: u32 = 0x09;
    const DIGITS: std::ops::RangeInclusive<u32> = 0x31..=0x39;
    let letter = u8::try_from(key).ok().filter(u8::is_ascii_uppercase);
    key == TAB || DIGITS.contains(&key) || letter.is_some_and(|k| !b"ACVXYZFGR".contains(&k))
}

/// `url` を既定のブラウザーで開く。開ける種類は `open_url` が確かめる。
fn open_outside(url: String) {
    winc_editor::background::spawn_blocking(move || {
        let _ = crate::system::open_url(&url);
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    fn served(root: &Path, trusted: bool) -> Served {
        Served {
            root: std::fs::canonicalize(root).unwrap(),
            name: "日本 語.html".into(),
            html: "<p>未保存</p>".into(),
            trusted,
            visited: String::new(),
        }
    }

    #[test]
    fn page_address_round_trips() {
        let url = page_url("サブ/日本 語#1.html");
        assert!(url.is_ascii());
        assert_eq!(local_name(&url).as_deref(), Some("サブ/日本 語#1.html"));
        assert_eq!(local_name(ORIGIN).as_deref(), Some("index.html"));
        assert_eq!(local_name("https://ori.preview.example.com/a"), None);
        assert_eq!(local_name("https://example.com/a"), None);
    }

    #[test]
    fn unsaved_text_is_served_instead_of_the_file() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("日本 語.html"), "old").unwrap();
        let (status, kind, body) =
            answer(&served(dir.path(), false), &page_url("日本 語.html"), true);
        assert_eq!((status, kind), (200, "text/html; charset=utf-8"));
        assert_eq!(body, "<p>未保存</p>".as_bytes());
    }

    #[test]
    fn media_ranges_are_read() {
        assert_eq!(requested_range("bytes=0-", 10), Some(0..10));
        assert_eq!(requested_range("bytes=4-6", 10), Some(4..7));
        assert_eq!(requested_range("bytes=4-99", 10), Some(4..10));
        assert_eq!(requested_range("bytes=-3", 10), Some(7..10));
        for bad in [
            "bytes=10-",
            "bytes=6-4",
            "bytes=-0",
            "bytes=0-1,4-5",
            "items=0-1",
            "",
        ] {
            assert_eq!(requested_range(bad, 10), None, "{bad}");
        }
    }

    #[test]
    fn files_outside_the_folder_are_refused() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path().join("site");
        std::fs::create_dir(&root).unwrap();
        std::fs::write(dir.path().join("secret.txt"), "x").unwrap();
        std::fs::write(root.join("a.css"), "a{}").unwrap();
        let served = served(&root, true);
        let get = |path: &str| answer(&served, &format!("{ORIGIN}{path}"), false).0;
        assert_eq!(get("a.css?v=2"), 200);
        for path in [
            "../secret.txt",
            "%2e%2e/secret.txt",
            "..%5Csecret.txt",
            "a.css::$DATA",
            "C:/Windows/win.ini",
            "/a.css",
        ] {
            assert_eq!(get(path), 404, "{path}");
        }
    }

    #[test]
    fn a_loose_page_cannot_read_its_neighbours() {
        let dir = tempfile::tempdir().unwrap();
        std::fs::write(dir.path().join("note.txt"), "x").unwrap();
        let url = page_url("note.txt");
        assert_eq!(answer(&served(dir.path(), false), &url, true).0, 403);
        assert_eq!(answer(&served(dir.path(), false), &url, false).0, 200);
        assert_eq!(answer(&served(dir.path(), true), &url, true).0, 200);
    }

    #[test]
    fn page_keeps_its_own_editing_shortcuts() {
        for key in *b"SWPBN" {
            assert!(belongs_to_app(u32::from(key)));
        }
        for key in *b"CVXAZF" {
            assert!(!belongs_to_app(u32::from(key)));
        }
    }

    #[test]
    fn idle_component_is_closed_after_the_delay() {
        let now = Instant::now();
        let mut web = WebPreview {
            host: Some(Host {
                shared: Rc::default(),
                loaded: None,
                bounds: None,
                visible: false,
            }),
            ..WebPreview::default()
        };
        web.hide(0, true, now);
        assert_eq!(web.tick(now), (Some(now + IDLE_CLOSE), false));
        assert!(web.running());
        assert_eq!(web.tick(now + IDLE_CLOSE), (None, false));
        assert!(!web.running());
    }
}
