//! ファイル種類の色：編集領域のすぐ上（タブ欄との境目）に細い帯を引き、何の種類を開いているかを色で示す。
//!
//! 色はファイル種類別アイコン（`brand/make.py` の `TONE`）と同じものを使う。

use super::*;

/// 帯の高さ（論理ピクセル）。
const HEIGHT: f32 = 3.0;

/// 拡張子 `extension` の色。色を決めていない種類では `None`。
fn color(extension: &str) -> Option<Color> {
    let rgb = match extension.to_ascii_lowercase().as_str() {
        "pdf" => 0x8A4145,
        "png" | "jpg" | "jpeg" | "gif" | "webp" | "bmp" | "ico" | "tif" | "tiff" | "svg" => {
            0x3F706B
        }
        "html" | "htm" | "xhtml" => 0x96603C,
        "docx" => 0x43587F,
        "xlsx" | "csv" | "tsv" => 0x46704F,
        "pptx" => 0x7B4A69,
        "md" | "markdown" => 0x5B5380,
        _ => return None,
    };
    Some(Color::hex(rgb))
}

/// いま開いている文書の色。
fn of(app: &App) -> Option<Color> {
    let path = app.editor.active()?.path.as_deref()?;
    color(path.extension()?.to_str()?)
}

/// 帯を描く。
pub(in crate::view) fn draw(app: &App, frame: &mut Frame<'_>) {
    let editor = app.layout.editor;
    let Some(color) = of(app).filter(|_| editor.w > 0.0 && editor.h > HEIGHT) else {
        return;
    };
    // 左右に分けているときは、プレビュー側まで 1 本につなげる。
    let split = app.layout.split;
    let (mut left, mut right) = (editor.x, editor.right());
    if split.w > 0.0 && split.y == editor.y {
        left = left.min(split.x);
        right = right.max(split.right());
    }
    frame.rect(
        Rect::new(left, editor.y - HEIGHT, right - left, HEIGHT),
        color,
    );
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn each_family_has_its_own_color() {
        let colors = ["pdf", "PNG", "html", "docx", "xlsx", "pptx", "md"].map(|e| color(e));
        for (i, c) in colors.iter().enumerate() {
            assert!(c.is_some());
            assert!(!colors[..i].contains(c));
        }
        assert_eq!(color("rs"), None);
    }
}
