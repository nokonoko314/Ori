//! 動画と音声のファイルの種類。再生は界面側（`winc-app` の `windows::media`）が行う。

use std::path::Path;

/// `path` が Ori の中で再生できる動画か音声か（拡張子で判断する）。
///
/// 再生は Windows に入っている機能を使うので、ほかの OS では常に `false`。
pub fn is_media(path: &Path) -> bool {
    cfg!(windows) && (is_audio(path) || has_extension(path, "mp4"))
}

/// `path` が音声だけのファイルか（拡張子で判断する）。
pub fn is_audio(path: &Path) -> bool {
    has_extension(path, "mp3") || has_extension(path, "wav")
}

fn has_extension(path: &Path, wanted: &str) -> bool {
    path.extension()
        .and_then(|e| e.to_str())
        .is_some_and(|e| e.eq_ignore_ascii_case(wanted))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn media_files_are_told_by_their_extension() {
        for name in ["a.mp4", "a.MP3", "a.b.wav"] {
            assert_eq!(is_media(Path::new(name)), cfg!(windows), "{name}");
        }
        for name in ["mp4", "a.mp4.txt", "a.html", ""] {
            assert!(!is_media(Path::new(name)), "{name}");
        }
        assert!(is_audio(Path::new("a.Wav")) && !is_audio(Path::new("a.mp4")));
    }
}
