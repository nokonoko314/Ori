<p align="center"><img src="./crates/winc-app/assets/icon.svg" alt="Oriのアイコン" width="128"></p>

# Ori

PDF、画像、Excel、HTML などの見た目を、1つのアプリで確認できる Windows 用の軽いエディターです。[Winc](https://github.com/DEEIX-AI/Winc) 0.3.1030 に変更を加えた派生版で、DEEIX AI の公式配布物ではありません。派生版の制作：[Forma Nova](https://nokonoko314.github.io/forma-nova/)

**[紹介ページと28秒の動画を見る](https://nokonoko314.github.io/Ori/)**

![HTMLファイルを開いたOriの画面](./brand/screenshot.png)

## Winc に足したもの

- **HTML のプレビュー**：コードを編集すると、表示もすぐ変わります。表示には Windows に入っている WebView2 を使い、別のファイルに移って約20秒たつと終了します。
- **HTML を早く開く工夫**：サイドバーの HTML ファイルにマウスを乗せると、クリックする前に表示の準備を始めます。
- **動画と音声の再生**：`.mp4`、`.mp3`、`.wav` をアプリの中で再生できます。再生には Windows に入っている機能を使うので、Windows が対応していない形式は再生できません。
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

1. [Releases](https://github.com/nokonoko314/Ori/releases/latest) から `Ori-（版）-windows-x64.zip` をダウンロードします。
2. 好きなフォルダーに展開して、`ori.exe` を開きます。`Program Files` のような、書き込みに管理者の権限が要る場所は避けてください。

右クリックメニューに「Oriで開く」を追加するときは、展開したフォルダーの `register.ps1` を PowerShell で実行します。

`ori.exe` には発行元の証明書を付けていないので、初めて開くときに Windows の警告が出ることがあります。

### 自動更新

起動したときと、そのあと1日に1回、新しい版があるかを GitHub に確認します。見つかると画面下の帯に更新ボタンが出ます。ボタンを押すとダウンロードし、再起動すると新しい版に替わります。設定が入っている `data` フォルダーは変わりません。確認は設定画面でオフにできます。

### 自分でビルドする

Rust と Visual Studio Build Tools を入れてから、PowerShell で実行します。

```powershell
.\build.ps1 -Out "$env:USERPROFILE\Apps\Ori"
& "$env:USERPROFILE\Apps\Ori\register.ps1"   # 右クリックメニューに「Oriで開く」を追加する
```

ビルドの詳しい手順とアイコンの変え方は [ORI.md](ORI.md) にあります。

## 知っておいてほしいこと

- 動作を確認したのは Windows 11 だけです。
- 画面は日本語、英語、中国語に対応しています。Windows が日本語なら、最初から日本語で開きます。
- Winc の新しい版は、そのままでは届きません。Ori に取り込んで公開したときに、Ori の更新として届きます。
- 不具合を見つけたら、[Issues](https://github.com/nokonoko314/Ori/issues) で知らせてください。個人で使うために作ったものなので、対応できないことがあります。

## ライセンス

Winc と同じ [GPL-3.0-or-later](LICENSE) です。元の著作権表示は [NOTICE](NOTICE) にあります。
