<p align="center"><img src="./crates/winc-app/assets/icon.svg" alt="Oriのアイコン" width="128"></p>

# Ori

Ori は、HTML の見た目をアプリの中で確認できる、Windows 用の軽いエディターです。[Winc](https://github.com/DEEIX-AI/Winc) 0.3.1030 を改造して作りました。DEEIX AI の公式配布物ではありません。

![HTMLファイルを開いたOriの画面](./brand/screenshot.png)

## Winc に足したもの

- **HTML のプレビュー**：コードを編集すると、表示もすぐ変わります。表示には Windows に入っている WebView2 を使い、別のファイルに移って約20秒たつと終了します。
- **HTML を早く開く工夫**：サイドバーの HTML ファイルにマウスを乗せると、クリックする前に表示の準備を始めます。
- **種類別のアイコンと色の帯**：PDF、画像、HTML などを、アイコンと画面上部の色で見分けられます。

PDF、Word、Excel、画像、Markdown の表示や、Git、端末などの機能は Winc のものです。

## 軽さ

同じ PC（Windows 11、メモリ 16 GB）で、Winc の配布版と交互に5回ずつ起動して測った中央値です。

| | Winc | Ori |
| --- | --- | --- |
| 起動して画面が出るまで | 76 ms | 79 ms |
| メモリ（何も開かない） | 35 MB | 36 MB |
| メモリ（PDF） | 174 MB | 175 MB |
| メモリ（100 MB のログ） | 48 MB | 50 MB |

HTML を表示している間は、WebView2 の分を含めて約 400 MB を使います。機能の違いや詳しい数値は [Winc と Ori の比較](COMPARISON.md) にまとめました。

## 使い方

ビルド済みのファイルは配布していません。Rust と Visual Studio Build Tools を入れてから、PowerShell で実行します。

```powershell
.\build.ps1 -Out "$env:USERPROFILE\Apps\Ori"
& "$env:USERPROFILE\Apps\Ori\register.ps1"   # 右クリックメニューに「Oriで開く」を追加する
```

ビルドの詳しい手順とアイコンの変え方は [ORI.md](ORI.md) にあります。

## 知っておいてほしいこと

- 動作を確認したのは Windows 11 だけです。
- メニューは英語と中国語だけで、日本語にはなっていません。
- Winc の自動更新は届きません。
- 個人で使うために作ったものなので、質問や不具合の報告に対応できないことがあります。

## ライセンス

Winc と同じ [GPL-3.0-or-later](LICENSE) です。元の著作権表示は [NOTICE](NOTICE) にあります。
