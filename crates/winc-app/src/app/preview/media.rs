//! 動画と音声のプレビュー：再生部品（`crate::windows::media`）と、下の操作の列。

#[cfg(windows)]
use winit::keyboard::{Key, NamedKey};

#[cfg(windows)]
use crate::app::{App, Drag, UserEvent};

/// 下の操作の列の高さ（論理ピクセル）。
pub(crate) const BAR_H: f32 = 48.0;
/// 左右の矢印キーで移動する秒数。
#[cfg(windows)]
const KEY_STEP: f64 = 5.0;
/// 上下の矢印キーで変える音量。
#[cfg(windows)]
const VOLUME_STEP: f64 = 0.1;

/// 操作の列にあるもの。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum MediaTool {
    /// 再生と一時停止。
    Play,
    /// 再生位置。
    Seek,
    /// 消音。
    Mute,
    /// 音量。
    Volume,
}

/// 秒数を `1:05`、1 時間以上は `1:02:03` の形にする。
pub(crate) fn clock(seconds: f64) -> String {
    let all = seconds.max(0.0) as u64;
    let (h, m, s) = (all / 3600, all / 60 % 60, all % 60);
    if h > 0 {
        format!("{h}:{m:02}:{s:02}")
    } else {
        format!("{m}:{s:02}")
    }
}

#[cfg(windows)]
impl App {
    /// 今の画面（`draw_panes` の途中では描いている画面）の動画か音声。
    pub(crate) fn active_media(&self) -> Option<crate::windows::media::Media> {
        let doc = self.editor.active()?;
        if doc.unsupported != Some(winc_editor::Unsupported::Media) || doc.hex.is_some() {
            return None;
        }
        Some(crate::windows::media::Media {
            key: (doc.id.0 as u64, doc.revision),
            path: doc.path.clone()?,
        })
    }

    /// 描画のあとに呼び、再生部品を今の画面に合わせる。
    pub(in crate::app) fn sync_media(&mut self) {
        let places = std::mem::take(&mut self.window.media.places);
        let front = self.editor.panes.focused;
        let before = (
            self.window.media.shown.clone(),
            self.window.media.failed(),
            self.window.media.status().is_some(),
        );
        let place = crate::windows::media::choose(&places, front, self.window.media.open());
        let (Some(place), Some(parent)) = (place, self.parent_window()) else {
            self.window.media.leave();
            return;
        };
        let crate::windows::media::Place { pane, media, area } = place;
        let shown = Some((pane, media.clone()));
        let scale = (self.frame.renderer.as_ref()).map_or(1.0, |renderer| renderer.scale());
        let px = |v: f32| (v * scale).round() as i32;
        let bounds = windows::Win32::Foundation::RECT {
            left: px(area.x),
            top: px(area.y),
            right: px(area.right()),
            bottom: px((area.bottom() - BAR_H).max(area.y)),
        };
        let covered = self.web_covered() || area.w < 1.0 || area.h <= BAR_H;
        let proxy = self.link.proxy.clone();
        let wake = move || {
            if let Some(proxy) = &proxy {
                let _ = proxy.send_event(UserEvent::WebPreviewReady);
            }
        };
        (self.window.media).show(parent, media, bounds, covered, wake);
        self.window.media.shown = shown;
        let after = (
            self.window.media.shown.clone(),
            self.window.media.failed(),
            self.window.media.status().is_some(),
        );
        if before != after {
            self.request_redraw();
        }
    }

    /// 操作の列を押したとき。
    pub(in crate::app) fn press_media(&mut self, tool: MediaTool, x: f32) {
        match tool {
            MediaTool::Play => self.window.media.toggle(),
            MediaTool::Mute => self.window.media.toggle_mute(),
            MediaTool::Seek | MediaTool::Volume => {
                self.pointer.drag = Drag::Media(tool);
                self.drag_media(tool, x);
            }
        }
        self.request_redraw();
    }

    /// 再生位置か音量のつまみを横位置 `x` に動かす。
    pub(in crate::app) fn drag_media(&mut self, tool: MediaTool, x: f32) {
        let track = (self.hits.media.iter()).find_map(|(r, t)| (*t == tool).then_some(*r));
        let Some(track) = track.filter(|r| r.w > 0.0) else {
            return;
        };
        let part = f64::from(((x - track.x) / track.w).clamp(0.0, 1.0));
        match tool {
            MediaTool::Seek => {
                if let Some(status) = self.window.media.status() {
                    self.window.media.seek(part * status.duration);
                }
            }
            MediaTool::Volume => self.window.media.set_volume(part),
            MediaTool::Play | MediaTool::Mute => {}
        }
        self.request_redraw();
    }

    /// 動画か音声の表示中のキー操作：スペースで再生と一時停止、左右で移動、上下で音量。
    /// 処理したかを返す。
    pub(in crate::app) fn media_key(&mut self, key: &Key, cmd: bool) -> bool {
        if cmd || self.pointer.modifiers.alt_key() || self.active_media().is_none() {
            return false;
        }
        let player = &mut self.window.media;
        let Some(status) = player.status() else {
            return false;
        };
        match key {
            Key::Named(NamedKey::Space) => player.toggle(),
            Key::Named(NamedKey::ArrowLeft) => player.seek(status.position - KEY_STEP),
            Key::Named(NamedKey::ArrowRight) => player.seek(status.position + KEY_STEP),
            Key::Named(NamedKey::ArrowUp) => player.set_volume(status.volume + VOLUME_STEP),
            Key::Named(NamedKey::ArrowDown) => player.set_volume(status.volume - VOLUME_STEP),
            Key::Named(NamedKey::Home) => player.seek(0.0),
            _ => return false,
        }
        self.request_redraw();
        true
    }

    /// 再生できなかったファイルを開き直す。
    pub(in crate::app) fn retry_media(&mut self) {
        self.window.media.retry();
        self.request_redraw();
    }
}

#[cfg(test)]
mod tests {
    use super::clock;

    #[test]
    fn times_are_written_like_a_clock() {
        for (seconds, text) in [
            (-1.0, "0:00"),
            (0.9, "0:00"),
            (65.0, "1:05"),
            (3599.9, "59:59"),
            (3723.0, "1:02:03"),
        ] {
            assert_eq!(clock(seconds), text);
        }
    }
}
