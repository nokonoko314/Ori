//! 動画と音声のプレビューの描画。映像は子ウィンドウが上に重なる（`App::sync_media`）。

use winc_i18n::t;

use super::*;
use crate::app::preview::media::{BAR_H, MediaTool, clock};

/// 音量のつまみが動く幅（論理ピクセル）。
const VOLUME_W: f32 = 72.0;
/// 音量を出すのに必要な幅。これより狭いときは消音のボタンだけにする。
const WIDE: f32 = 420.0;

/// 編集領域に、音声ならファイル名、下に操作の列を描く。
pub(super) fn draw(app: &mut App, frame: &mut Frame<'_>, index: usize) {
    let area = app.layout.editor;
    let pane = app.editor.panes.focused;
    let media = (app.editor.active == Some(index))
        .then(|| app.active_media())
        .flatten();
    let shown = (media.as_ref()).is_some_and(|media| app.window.media.shows(pane, media.key));
    if let Some(media) = media {
        let place = crate::windows::media::Place { pane, media, area };
        app.window.media.places.push(place);
    }
    if shown && app.window.media.failed() {
        use PlaceholderAction::*;
        let actions = [
            (Retry, t!("editor-retry")),
            (OpenWithDefaultApp, t!("common-open-with-default-app")),
        ];
        draw_placeholder(app, frame, t!("preview-media-failed"), &actions);
        return;
    }
    frame.surface(area, app.palette.editor_bg);
    let status = shown.then(|| app.window.media.status()).flatten();
    if !status.is_some_and(|s| s.video) {
        let name = app.editor.documents[index].name().into_owned();
        let h = (area.h - BAR_H).max(0.0);
        let row = Rect::new(area.x, area.y + (h - 28.0) / 2.0, area.w, 28.0);
        let name = ellipsize(frame, &name, app.fonts.ui, (area.w - 48.0).max(0.0)).into_owned();
        let w = frame.measure(Font::ui(app.fonts.ui), &name);
        let x = (area.x + (area.w - w) / 2.0).round();
        ui_text(frame, app, x, row, &name, app.palette.text_muted, area);
    }
    if let Some(status) = status {
        frame.within(area, |frame| draw_bar(app, frame, area, status));
    }
}

fn draw_bar(
    app: &mut App,
    frame: &mut Frame<'_>,
    area: Rect,
    status: crate::windows::media::Status,
) {
    let p = app.palette.clone();
    let bar = Rect::new(area.x, area.bottom() - BAR_H, area.w, BAR_H);
    frame.surface(bar, p.editor_bg);
    frame.rect(Rect::new(bar.x, bar.y, bar.w, 1.0), p.border);
    let middle = (bar.y + BAR_H / 2.0).round();

    let play = Rect::new(bar.x + 8.0, middle - 16.0, 32.0, 32.0);
    let color = button(app, frame, play, MediaTool::Play);
    let icon = if status.playing {
        crate::icons::pause
    } else {
        crate::icons::play
    };
    icon(frame, (play.x + 16.0, middle), color, bar);

    // 時刻の幅は全体の長さで決め、再生中に動かないようにする。
    let total = clock(status.duration);
    let text = format!("{} / {total}", clock(status.position));
    let widest = frame.measure(Font::ui(app.fonts.ui_small), &format!("{total} / {total}"));
    ui_text_small(
        frame,
        app,
        play.right() + 8.0,
        bar,
        &text,
        p.text_muted,
        bar,
    );
    let left = play.right() + 8.0 + widest.ceil() + 16.0;

    let mut right = bar.right() - 16.0;
    if bar.w >= WIDE {
        let track = Rect::new(right - VOLUME_W, middle - 12.0, VOLUME_W, 24.0);
        let part = if status.muted { 0.0 } else { status.volume };
        slider(app, frame, track, MediaTool::Volume, part as f32);
        right = track.x - 8.0;
    }
    let mute = Rect::new(right - 32.0, middle - 16.0, 32.0, 32.0);
    let color = button(app, frame, mute, MediaTool::Mute);
    let silent = status.muted || status.volume <= 0.0;
    speaker(frame, (mute.x + 16.0, middle), silent, color, bar);

    let track = Rect::new(left, middle - 12.0, (mute.x - 12.0 - left).max(0.0), 24.0);
    if track.w >= 24.0 {
        let part = if status.duration > 0.0 {
            (status.position / status.duration) as f32
        } else {
            0.0
        };
        slider(app, frame, track, MediaTool::Seek, part);
    }
}

/// ボタンの下地を描いて押せる範囲を登録し、アイコンの色を返す。
fn button(app: &mut App, frame: &mut Frame<'_>, rect: Rect, tool: MediaTool) -> Color {
    app.hits.media.push((rect, tool));
    let hovered = app.pointer.hover == Hover::Media(tool);
    if hovered {
        frame.rounded(rect, winc_theme::RADIUS_POPUP - 4.0, app.palette.hover);
        app.palette.text
    } else {
        app.palette.text_muted
    }
}

/// 横に動かすつまみを描く。`part` は左端からの割合（0〜1）。
fn slider(app: &mut App, frame: &mut Frame<'_>, rect: Rect, tool: MediaTool, part: f32) {
    app.hits.media.push((rect, tool));
    let hovered = app.pointer.hover == Hover::Media(tool);
    let middle = rect.y + rect.h / 2.0;
    let line = Rect::new(rect.x, middle - 2.0, rect.w, 4.0);
    frame.rounded(line, 2.0, app.palette.border);
    let filled = rect.w * part.clamp(0.0, 1.0);
    if filled > 0.0 {
        let line = Rect::new(rect.x, line.y, filled, 4.0);
        frame.rounded(line, 2.0, app.palette.accent);
    }
    let r = if hovered { 7.0 } else { 5.0 };
    let knob = Rect::new(rect.x + filled - r, middle - r, r * 2.0, r * 2.0);
    frame.rounded(knob, r, app.palette.accent);
}

/// スピーカーの絵。`silent` のときは音の波の代わりに × を描く。
fn speaker(frame: &mut Frame<'_>, (x, y): (f32, f32), silent: bool, color: Color, clip: Rect) {
    use cpui_render::Stroke::{Arc, Line};
    let cone = [
        (x - 7.0, y - 2.5),
        (x - 4.0, y - 2.5),
        (x - 0.5, y - 5.5),
        (x - 0.5, y + 5.5),
        (x - 4.0, y + 2.5),
        (x - 7.0, y + 2.5),
    ];
    frame.polygon(&cone, color, clip);
    if silent {
        let cross = [
            Line(x + 3.0, y - 2.5, x + 8.0, y + 2.5),
            Line(x + 3.0, y + 2.5, x + 8.0, y - 2.5),
        ];
        frame.stroke(&cross, 1.4, color, clip);
    } else {
        let waves = [Arc(x, y, 3.5, -0.8, 0.8), Arc(x, y, 7.0, -0.8, 0.8)];
        frame.stroke(&waves, 1.4, color, clip);
    }
}
