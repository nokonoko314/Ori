//! HTML のプレビュー：表示部品（`crate::windows::webview`）の位置と内容を画面に合わせる。

use std::time::Instant;

use winc_editor::{PreviewKind, PreviewMode};

use crate::app::hover::Hover;
use crate::app::{App, UserEvent};
use crate::windows::webview::{Page, take_focus};

impl App {
    /// HTML のプレビューを描く範囲。表示していないときは `None`。
    fn web_area(&self) -> Option<cpui_render::Rect> {
        let doc = self.editor.active()?;
        if doc.preview_kind() != Some(PreviewKind::Html) {
            return None;
        }
        let area = match doc.preview_mode() {
            PreviewMode::Preview => self.layout.editor,
            PreviewMode::Split => self.layout.split,
            PreviewMode::Source => return None,
        };
        (area.w >= 1.0 && area.h >= 1.0).then_some(area)
    }

    /// 部品は常に手前に出るため、編集領域に重なるものを開いている間は隠す。
    pub(super) fn web_covered(&self) -> bool {
        self.overlays.alert.is_some()
            || self.overlays.has_dialog()
            || self.overlays.color_picker.is_some()
            || self.overlays.picker.open
            || self.popup().is_some()
            || self.settings.open
    }

    pub(super) fn parent_window(&self) -> Option<isize> {
        use winit::raw_window_handle::{HasWindowHandle, RawWindowHandle};
        match self.window.handle.as_ref()?.window_handle().ok()?.as_raw() {
            RawWindowHandle::Win32(handle) => Some(handle.hwnd.get()),
            _ => None,
        }
    }

    /// 描画のあとに呼び、部品の表示を今の画面に合わせる。
    pub(in crate::app) fn sync_web_preview(&mut self) {
        let Some(parent) = self.parent_window() else {
            return;
        };
        let now = Instant::now();
        let area = self.web_area();
        if self.unseen() || self.web_covered() || area.is_none() {
            // 重なりで隠すだけなら、閉じるまでの時間は数えない。
            let release = area.is_none() || self.unseen();
            self.window.web.hide(parent, release, now);
            return;
        }
        let (Some(area), Some(doc)) = (area, self.editor.active()) else {
            return;
        };
        let Some(rope) = doc.text().rope().cloned() else {
            return;
        };
        let path = doc.path.as_deref().filter(|p| !winc_backend::is_remote(p));
        let folder = self.editor.root().filter(|r| !winc_backend::is_remote(r));
        let inside = path.zip(folder).and_then(|(path, folder)| {
            let name = path.strip_prefix(folder).ok()?;
            Some((folder.to_path_buf(), name))
        });
        let trusted = inside.is_some();
        let (root, name) = inside
            .or_else(|| {
                let path = path?;
                Some((path.parent()?.to_path_buf(), path.file_name()?.as_ref()))
            })
            .map(|(root, name)| (root, name.to_string_lossy().replace('\\', "/")))
            // 未保存の新しい文書：読めるフォルダーはない。
            .unwrap_or_else(|| (std::path::PathBuf::new(), "untitled.html".to_owned()));
        let page = Page {
            key: (doc.id.0 as u64, doc.revision),
            root,
            name,
            trusted,
        };
        let scale = (self.frame.renderer.as_ref()).map_or(1.0, |renderer| renderer.scale());
        let px = |v: f32| (v * scale).round() as i32;
        let bounds = windows::Win32::Foundation::RECT {
            left: px(area.x),
            top: px(area.y),
            right: px(area.right()),
            bottom: px(area.bottom()),
        };
        let proxy = self.link.proxy.clone();
        let before = self.window.web.failed().is_some();
        let html = move || rope.to_string();
        let wake = move || {
            if let Some(proxy) = &proxy {
                let _ = proxy.send_event(UserEvent::WebPreviewReady);
            }
        };
        (self.window.web).show(parent, page, bounds, now, html, wake);
        if self.window.web.failed().is_some() != before {
            self.request_redraw();
        }
    }

    /// 更新や終了の時刻を過ぎていれば処理し、次に処理が必要な時刻を返す。
    pub(in crate::app) fn web_preview_tick(&mut self, now: Instant) -> Option<Instant> {
        if self.unseen() {
            // 最小化中は描画しないので、ここで隠す。
            self.sync_web_preview();
        }
        let warm = self.parent_window().and_then(|parent| {
            let proxy = self.link.proxy.clone();
            let wake = move || {
                if let Some(proxy) = &proxy {
                    let _ = proxy.send_event(UserEvent::WebPreviewReady);
                }
            };
            let aimed = self.aims_at_web_page();
            self.window.web.warm(parent, aimed, now, wake)
        });
        let (next, redraw) = self.window.web.tick(now);
        if redraw && !self.unseen() {
            self.request_redraw();
        }
        next.into_iter().chain(warm).min()
    }

    /// サイドバーで、開くとプレビューになる HTML ファイルにマウスが乗っているか。
    fn aims_at_web_page(&self) -> bool {
        let Hover::TreeRow(index) = self.pointer.hover else {
            return false;
        };
        let row = (self.editor.workspace.as_ref()).and_then(|w| w.rows().get(index));
        self.pointer.cursor_inside
            && self.editor.preview_defaults[PreviewKind::Html as usize] != PreviewMode::Source
            && row.is_some_and(|row| {
                let extension = row.path.extension().and_then(|e| e.to_str());
                extension.is_some_and(|e| {
                    (super::PAGE_EXTENSIONS.iter()).any(|page| e.eq_ignore_ascii_case(page))
                })
            })
    }

    /// アプリ側をクリックしたとき、ページにあるキーボードの入力先を戻す。
    pub(in crate::app) fn leave_web_preview(&self) {
        if self.window.web.running()
            && let Some(parent) = self.parent_window()
        {
            take_focus(parent);
        }
    }

    /// 失敗したプレビューを作り直す。
    pub(crate) fn retry_web_preview(&mut self) {
        self.window.web.retry();
        self.request_redraw();
    }
}
