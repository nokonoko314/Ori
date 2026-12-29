## Editor placeholders and welcome page.

editor-preview-failed = プレビューを表示できませんでした: { $reason }
editor-show-source = ソースを表示
editor-no-comment = { $language } にはコメントの書き方がありません
editor-reading = 「{ $name }」を読み込んでいます…
editor-reading-progress = 「{ $name }」を読み込んでいます… { $percent }%
editor-reading-failed = 「{ $name }」を読み込めませんでした
editor-open-in-browser = ブラウザーで見る
editor-open-anyway = テキストとして開く
editor-retry = 再試行
editor-page-starting = { $name } を起動しています…
editor-page-control-play = 再生
editor-page-control-pause = 一時停止
editor-page-control-repeat = 繰り返し
editor-page-play = アニメーションを再生
editor-page-pause = アニメーションを一時停止
editor-page-previous-frame = 前のフレーム
editor-page-next-frame = 次のフレーム
editor-page-restart = 最初から再生
editor-page-show-log = 出力を表示
editor-page-gone = このページのプラグインは利用できなくなりました。
editor-welcome-open = ファイルまたはフォルダーを開く
editor-welcome-open-file = ファイルを開く
editor-welcome-open-folder = フォルダーを開く
editor-welcome-new-file = 新しいファイル
editor-welcome-go-to-file = ファイルに移動
editor-welcome-find-in-files = フォルダー内を検索
editor-welcome-toggle-sidebar = サイドバーの表示を切り替え
editor-welcome-settings = 設定
editor-line-truncated = … 行が長すぎるため、最初の { $count } 文字だけを表示しています
editor-line-show-whole = 行全体を表示
editor-blame-uncommitted = 未コミット

## Find, replace, and multiple cursors.

editor-no-other-match = ほかに一致するものはありません
editor-no-match = 一致するものはありません
editor-too-many-matches = 一致が多すぎるため、最初の { $count } 件だけを選択しました
editor-too-many-cursors = カーソルが多すぎるため、{ $count } 個だけを残しました
editor-replace-none = 置換する一致がありません
editor-replaced = { $count } か所を置換しました
editor-find-large-multiline = 大きなファイルでは、複数行にわたる正規表現の検索はできません
editor-replace-all-pending = 検索がまだ終わっていません。少し待ってから、もう一度すべて置換してください
editor-replace-all-too-many = 一致が 1,000,000 件を超えたため、すべて置換できません
editor-replace-all-gave-up = 正規表現の処理が重すぎる行があり、検索結果がそろっていないため、すべて置換できません
editor-replace-too-long = 一致した文字列が長すぎて置換できません
editor-large-no-multi-cursor = ファイルが大きすぎるため、複数カーソルの検索はできません

## Word wrap and folding.

editor-word-wrap-on-large = ファイルが大きすぎて折り返せません
editor-word-wrap-on-pending = 右端で折り返します（大きなファイルのモード）
editor-word-wrap-on-table = 列をそろえた表は折り返せません。折り返すには「CSV と TSV の列をそろえる」をオフにしてください
editor-word-wrap-on = 右端で折り返します
editor-word-wrap-off = 折り返しをやめました
editor-fold-large = ファイルが大きすぎて折りたためません
editor-bracket-guides-large = ファイルが大きすぎるため、括弧の対応を示す線を表示できません
editor-large-whole-file = ファイルが大きすぎるため、ファイル全体へのこの操作はできません

## Bookmarks, symbols, definitions, and usages.

editor-bookmark-added = ブックマークを追加しました
editor-bookmark-removed = ブックマークを外しました
editor-bookmark-none = このファイルにブックマークはありません
editor-bookmark-none-workspace = このワークスペースにブックマークはありません
editor-bookmark-cleared = ブックマークを { $count } 件消去しました
editor-no-open-file = 開いているファイルがありません
editor-symbol-function = 関数
editor-symbol-method = メソッド
editor-symbol-type = 型
editor-symbol-module = モジュール
editor-symbol-variable = 変数
editor-symbol-heading = 見出し
editor-symbol-section = セクション
editor-definition-no-name = カーソルの位置に、調べられる名前がありません
editor-no-link = カーソルの位置にリンクがありません
editor-usages-not-found = 「{ $name }」を使っている場所は、ほかに見つかりませんでした
editor-header-source-not-found = 対応するヘッダーファイルやソースファイルが見つかりません
editor-related-file-not-found = このフォルダーに関連ファイルはありません
editor-definition-at-caret = カーソルはすでに「{ $name }」の定義にあります
editor-definition-not-found = 「{ $name }」の定義が見つかりません
editor-implementation-not-found = 「{ $name }」の実装が見つかりません
editor-supertypes-not-found = 「{ $name }」のスーパータイプが見つかりません
editor-declaration-not-found = 「{ $name }」の宣言が見つかりません
editor-type-definition-not-found = 「{ $name }」の型の定義が見つかりません
editor-implementation-unavailable = この言語サーバーは実装を検索できません
editor-supertypes-unavailable = この言語サーバーはスーパータイプを検索できません
editor-declaration-unavailable = この言語サーバーは宣言を検索できません
editor-type-definition-unavailable = この言語サーバーは型の定義を検索できません
editor-open-folder-first = 先にフォルダーを開いてください
editor-places-definitions-count = 定義 { $count } 件
editor-places-usages-count = 使用箇所 { $count } 件
editor-places-implementations-count = 実装 { $count } 件
editor-places-supertypes-count = スーパータイプ { $count } 件
editor-places-declarations-count = 宣言 { $count } 件
editor-places-type-definitions-count = 型の定義 { $count } 件
editor-places-bookmarks-count = ブックマーク { $count } 件
editor-places-jump-history-count = { $count } か所
editor-places-search-count = 結果 { $count } 件
editor-places-no-match = 一致する場所はありません
editor-places-usages-suffix = { " " }の使用箇所
editor-places-definitions-suffix = { " " }の定義
editor-places-implementations-suffix = { " " }の実装
editor-places-supertypes-suffix = { " " }のスーパータイプ
editor-places-declarations-suffix = { " " }の宣言
editor-places-type-definitions-suffix = { " " }の型の定義
editor-places-definitions = 定義
editor-places-implementations = 実装
editor-places-supertypes = スーパータイプ
editor-places-declarations = 宣言
editor-places-type-definitions = 型の定義
editor-places-usages = 使用箇所
editor-places-bookmarks = ブックマーク
editor-places-jump-history = 移動の履歴
editor-jump-history-none = 移動の履歴はありません

## Diff view.

editor-diff-identical = 差分なし
editor-diff-unchanged-lines = 変更のない { $count } 行
editor-diff-empty-file = 空のファイル

## Encodings.

editor-encoding-gb18030 = 簡体字中国語 (GB18030)
editor-encoding-gbk = 簡体字中国語 (GBK)
editor-encoding-big5 = 繁体字中国語 (Big5)
editor-encoding-shift-jis = 日本語 (Shift JIS)
editor-encoding-euc-jp = 日本語 (EUC-JP)
editor-encoding-euc-kr = 韓国語 (EUC-KR)
editor-encoding-windows-1252 = 西ヨーロッパ (Windows 1252)
editor-encoding-mac-roman = 西ヨーロッパ (Mac Roman)
editor-encoding-windows-1250 = 中央ヨーロッパ (Windows 1250)
editor-encoding-windows-1251 = キリル文字 (Windows 1251)
editor-encoding-koi8-r = キリル文字 (KOI8-R)
editor-encoding-windows-1253 = ギリシャ語 (Windows 1253)
editor-encoding-windows-1254 = トルコ語 (Windows 1254)
editor-encoding-windows-1255 = ヘブライ語 (Windows 1255)
editor-encoding-windows-1256 = アラビア語 (Windows 1256)
editor-encoding-windows-1257 = バルト語派 (Windows 1257)
editor-encoding-windows-1258 = ベトナム語 (Windows 1258)
editor-encoding-windows-874 = タイ語 (Windows 874)
editor-encoding-lossy = UTF-8 以外
editor-encoding-binary = バイナリ
editor-encoding-unicode-escapes = Unicode エスケープ (\uXXXX)
editor-encoding-unicode-escapes-short = Unicode エスケープ
editor-encoding-unencodable = 「{ $char }」は { $encoding } では保存できません。「文字コードを指定して保存」で UTF-8 を選んでください

## Reading and writing files.

editor-file-no-path = ファイルのパスがまだありません
editor-original-changed = 開いた後に、ディスク上のファイルがほかのプログラムで変更されました
editor-large-identity = このファイルには複数のハードリンクがあるか、所有者が別のユーザーです。大きなファイルを保存すると元のファイルが置き換わり、リンクが切れるか所有者が変わってしまいます
editor-large-handed-save = 大きなファイルは管理者として保存できません
editor-remote-path-unavailable = リモートホストで $PATH を展開できませんでした
editor-moved-while-saving = 保存中にファイルが移動されました
editor-large-cannot-compare = ファイルが大きすぎて比較できません
editor-compare-no-text = このタブに、比較できるテキストがありません
editor-compare-clipboard-empty = クリップボードにテキストがありません
editor-compare-changed = 比較した後にファイルが変わったため、比較し直しました。
editor-compare-copy-edited = コピーした後にファイルが編集されました。元に戻すには、そのファイルのタブで操作してください。
editor-compare-clipboard-too-large = クリップボードのテキストが大きすぎて比較できません
editor-compare-clipboard-identical = 「{ $name }」はクリップボードと同じ内容です
editor-compare-clipboard-identical-selection = 選択範囲はクリップボードと同じ内容です
editor-compare-clipboard-title = クリップボード ↔ { $name }
editor-compare-saved-untitled = 「{ $name }」はまだ保存されていません
editor-compare-saved-failed = 「{ $name }」を読み取れませんでした: { $error }
editor-compare-saved-identical = 「{ $name }」は保存済みの内容と同じです
editor-compare-saved-title = 保存済みの内容 ↔ { $name }
editor-compare-side-clipboard = クリップボード
editor-compare-side-saved = 保存済みの内容
editor-compare-side-line = { $name } の { $line } 行目
editor-compare-side-lines = { $name } の { $first }～{ $last } 行目
editor-large-no-unicode-escapes = ファイルが大きすぎるため、Unicode エスケープを扱えません
editor-remote-copy-no-cache = ローカルのキャッシュフォルダーが見つかりません。リモートの大きなファイルは、そこにコピーしてから開きます
editor-file-read-only = ファイルは読み取り専用です
editor-temp-file-failed = 一時ファイルを作成できませんでした
editor-large-original-truncated = 元のファイルを読み取れなかったか、途中で切れています。内容は一部だけです
editor-paste-cannot-copy = この項目はコピーできません
editor-paste-into-itself = 項目をその中にコピーすることはできません
editor-download-skipped-special = 通常のファイルではありません
editor-download-skipped-link-missing = シンボリックリンクの参照先が見つかりません
editor-download-skipped-link-folder = フォルダーへのシンボリックリンク
editor-download-skipped-link-loop = シンボリックリンクが循環しています
editor-open-binary = バイナリファイルのため開けません
editor-open-too-large = ファイルが大きすぎます（{ $size } MB）。上限は { $limit } GB です
editor-unreadable-not-found = ファイルがありません
editor-new-file = 新しいファイルです。保存するとディスクに書き込まれます
editor-unreadable-permission = ファイルを読み取る権限がありません
editor-unreadable-failed = 読み取りに失敗しました（{ $error }）
editor-unsupported-image = 画像
editor-unsupported-workbook = ブック
editor-unsupported-sqlite = SQLite データベース
editor-unsupported-docx = Word 文書
editor-unsupported-pptx = PowerPoint プレゼンテーション
editor-unsupported-epub = EPUB 書籍
editor-unsupported-pdf = PDF 文書
editor-unsupported-media = 動画または音声
editor-unsupported-binary = バイナリファイルか、対応していない文字コードのため、プレビューできません（{ $size }）
editor-unsupported-too-large = ファイルが大きすぎてプレビューできません（{ $size } GB、上限 { $limit } GB）
editor-unsupported-unreadable = プレビューできません: { $reason }
editor-size-bytes = { $count } バイト

## External programs.

editor-process-timeout = 時間切れです
editor-latex-stalled = { $minutes } 分間、コンパイルの出力がなかったため停止しました
editor-process-too-large = 出力が多すぎます
editor-process-cancelled = キャンセルしました
editor-process-no-stdout = 標準出力を取得できませんでした

## Why a document is read-only or can’t be edited.

editor-readonly-pending = ファイルをまだ読み込んでいません
editor-readonly-unsupported = このファイルはプレビューも編集もできません
editor-readonly-previewing = プレビュー中です。編集するにはソースに切り替えてください
editor-readonly-tab = このタブは読み取り専用です
editor-readonly-all = すべてのファイルが読み取り専用に設定されています
editor-readonly-locked = ファイルが読み取り専用に設定されています
editor-readonly-binary = バイナリファイルのため、読み取り専用で開きました
editor-readonly-long-lines = 16 MB を超える行があるため、読み取り専用で開きました
editor-readonly-not-utf8 = 文字コードが UTF-8 ではないため、読み取り専用で開きました
editor-selection-too-large-to-edit = 選択範囲が 16 MB を超えているため編集できません
editor-vim-unsupported = このコマンドは、Vim モードではまだ使えません
editor-vim-too-large = 対象のテキストが大きすぎるため、何もしませんでした
editor-vim-register-empty = レジスター { $name } は空です
editor-vim-register-read-only = レジスター { $name } には書き込めません
editor-vim-not-found = パターンが見つかりません
editor-vim-bad-pattern = パターンの { $column } 文字目に、対応していない書き方があります
editor-vim-no-search = 前回の検索がありません
editor-vim-no-mark = マーク { $name } は設定されていません
editor-vim-bad-command = エディターのコマンドではありません
editor-vim-bad-argument = 引数が正しくありません
editor-vim-bad-range = 範囲が正しくありません
editor-vim-no-substitute = 前回の置換がありません
editor-vim-no-command = 前回のコマンドラインがありません
editor-vim-interrupted = 手順か時間が多すぎるため、停止しました
editor-vim-unknown-option = { $name } というオプションはありません
editor-vim-substituted = { $count } か所を置換
editor-vim-substituted-lines = { $lines } 行で { $count } か所を置換
editor-vim-matched = { $lines } 行で { $count } 件一致
editor-vim-more-lines = { $count } 行増えました
editor-vim-fewer-lines = { $count } 行減りました
editor-vim-no-buffer = その文書はありません
editor-vim-no-file = カーソル位置のパスにファイルがありません
editor-vim-file-exists = ファイルがすでにあります。上書きするには ! を付けてください
editor-vim-file-unknown = リモートにファイルがあるか確認できません。書き込むには ! を付けてください
editor-vim-written = { $name } に書き込みました
editor-vim-diff-read-only = 差分のこちら側は読み取り専用です
editor-vim-help-title = Vim モード: コマンド
editor-vim-help-modes = モード: N ノーマル、V ビジュアル、O オペレーター待機、I 挿入
editor-vim-help-keys = キー
editor-vim-help-mode = モード
editor-vim-help-kind = 種類
editor-vim-help-status = 状態
editor-vim-help-motion = 移動
editor-vim-help-operator = オペレーター
editor-vim-help-object = テキストオブジェクト
editor-vim-help-command = コマンド
editor-vim-help-prefix = 前置キー
editor-vim-help-supported = 対応
editor-vim-help-unsupported = 未対応
editor-vim-help-ex = コマンドラインのコマンド（角括弧の部分は省略できます）
editor-vim-help-options = :set のオプション（括弧内は省略形）
editor-vim-help-lists = リストと読み取り専用の画面（ファイルツリー、検索結果、アウトライン、コミット一覧、Git ログ、読み取り専用のプレビュー）
editor-vim-help-list-move = 上下に移動
editor-vim-help-list-ends = 最初または最後の行に移動
editor-vim-help-list-page = 1 ページ下または上に移動
editor-vim-help-list-fold = 折りたたむ／展開（リストのみ）
editor-vim-help-list-open = 開く（リストのみ）
editor-vim-help-list-focus = サイドバー、エディター、ターミナルの間を移動
editor-vim-help-tree = ファイルツリー
editor-vim-key-notice = { $key } は Vim が処理したため、「{ $action }」は実行されませんでした

## Copy and paste.

editor-selection-copied = 選択範囲をコピーしました
editor-selection-too-large-to-copy = 選択範囲が { $size } MB を超えているためコピーできません
editor-paste-copied-item = 「{ $name }」をコピーしました
editor-paste-copied-items = { $count } 項目をコピーしました
editor-paste-cut-copied-across-hosts = ホストの間では移動できないため、コピーしました
editor-paste-cut-item = 「{ $name }」を切り取りました
editor-paste-cut-items = { $count } 項目を切り取りました
editor-paste-copy-failed = 「{ $name }」をコピーできませんでした: { $error }
editor-paste-failed = 「{ $name }」を貼り付けられませんでした: { $error }
editor-paste-image-save-first = 先にこのファイルを保存してください。画像は同じフォルダーに保存されます
editor-paste-image-markdown-only = 画像を貼り付けられるのは、Markdown ファイルとファイルツリーだけです
editor-paste-image-save-failed = 画像を「{ $folder }」に保存できませんでした: { $error }
editor-paste-image-no-project-root = { "${ProjectRoot}" } の場所がわかりません。現在のファイルが、開いているプロジェクトのフォルダーの中にありません
editor-paste-link-skipped = 貼り付けが終わる前に文書が変わりました。ファイルは保存しましたが、リンクは挿入していません
editor-paste-clipboard-empty = クリップボードは空です
editor-paste-clipboard-unavailable = システムのクリップボードに書き込めませんでした
editor-copied-image = 画像をコピーしました
editor-copy-image-failed = 画像をコピーできませんでした: { $error }
editor-paste-copy-name = { $stem } のコピー{ $ext }
editor-paste-copy-name-numbered = { $stem } のコピー { $number }{ $ext }
editor-show-hex = 16 進で開く
editor-search-marketplace = プラグインを検索
editor-encoding-hex = 16 進
hex-offset = オフセット
hex-status-offset = オフセット { $offset }
hex-status-selected = オフセット { $offset } · { $count } バイト選択中
hex-copy-too-large = 選択範囲が { $limit } を超えているため、コピーしませんでした
hex-copy-failed = 選択したバイトを読み取れませんでした: { $error }
hex-goto-title = オフセットに移動
hex-goto-placeholder = 0x4E、78、0x10+8 など
hex-goto-total = 合計 { $size }
editor-readonly-hex = 16 進表示は読み取り専用です
editor-definition-in-dependencies = 「{ $name }」の定義がプロジェクトにないため、依存パッケージを検索しています…

## HTTP request files.

editor-http-sending = リクエストを送信しています…
editor-http-cancel = リクエストをキャンセル
editor-http-cancelled = リクエストをキャンセルしました
editor-http-received = { $millis } ミリ秒で { $status } を受信しました
editor-http-failed = リクエストを送信できませんでした: { $error }
editor-http-no-request = カーソルの位置にリクエストがありません
editor-http-undefined-variable = 変数「{ $name }」が定義されていないため、リクエストを送信できませんでした
editor-http-response-title = 応答: { $request }
editor-http-binary-body = （バイナリの内容、{ $size } バイト）
editor-http-body-truncated = （{ $size } バイトのうち最初の { $shown } を表示）
editor-http-curl-missing = curl が見つかりません
editor-http-too-large = 応答が大きすぎます

## Pretty-printing and minifying JSON.

editor-json-not-found = JSON が見つかりません
editor-json-invalid = JSON を{ $action ->
        [compact] 圧縮
       *[pretty] 整形
    }できませんでした。{ $line } 行 { $column } 列の書式が正しくありません
editor-json-incomplete = JSON を{ $action ->
        [compact] 圧縮
       *[pretty] 整形
    }できませんでした。JSON が途中で終わっています
editor-json-too-deep = JSON を{ $action ->
        [compact] 圧縮
       *[pretty] 整形
    }できませんでした。入れ子が { $depth } 段を超えています
editor-readonly-preview-locked = プレビューでの編集はロックされています
editor-lock-preview = 編集をロック
editor-unlock-preview = 編集できるようにする
