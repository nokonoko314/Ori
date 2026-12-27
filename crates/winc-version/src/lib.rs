//! 产品版本号。
//!
//! 版本号写在仓库根目录的 `VERSION` 文件里，编译时嵌入；发布脚本读的是同一个文件
//! （`release/common/version.mjs`）。各 crate 的包版本（`CARGO_PKG_VERSION`）不随发布变化：
//! 包版本参与编译产物的散列，一变所有 crate 都要从头重新编译，旧产物留在 `target` 里。

/// 产品版本号，例如 `0.1.592`。
pub const VERSION: &str = include_str!("../../../VERSION").trim_ascii();

/// 所基于的 Winc 版本，例如 [`VERSION`] 为 `0.3.1030.1` 时是 `0.3.1030`。
///
/// Ori 的版本号在 Winc 的三段版本号之后再加一段。插件清单里的版本范围只接受三段版本号，也以
/// Winc 的版本为准，因此与插件有关的地方都用本常量。
pub const WINC: &str = base(VERSION);

/// 返回 `version` 的前三段；不足四段时原样返回。
const fn base(version: &str) -> &str {
    let bytes = version.as_bytes();
    let (mut at, mut dots) = (0, 0);
    while at < bytes.len() {
        if bytes[at] == b'.' {
            dots += 1;
            if dots == 3 {
                return version.split_at(at).0;
            }
        }
        at += 1;
    }
    version
}

#[cfg(test)]
mod tests {
    use super::base;

    #[test]
    fn the_winc_version_is_the_first_three_parts() {
        assert_eq!(base("0.3.1030.1"), "0.3.1030");
        assert_eq!(base("0.3.1030.12"), "0.3.1030");
        assert_eq!(base("0.3.1030"), "0.3.1030");
    }
}
