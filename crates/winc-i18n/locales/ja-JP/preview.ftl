## Previews: image, SVG and Markdown previews.

## Preview mode

preview-mode-unsupported = プレビューできるのは SVG、Markdown、CSV、TSV のファイルだけです
preview-mode-source = ソース
preview-mode-split = 分割
preview-mode-preview = プレビュー

## Reasons an image can’t be opened or decoded

preview-image-format-unsupported = 対応していない画像形式です
preview-image-not-regular-file = 通常のファイルではありません
preview-image-too-large = 画像が大きすぎます
preview-image-decode-failed = 画像を読み取れません（{ $error }）
preview-image-format-unknown = 画像の形式を判別できません
preview-image-empty = 画像が空です
preview-image-dimensions-too-large = { $width } × { $height } は大きすぎます
preview-image-size-mismatch = 読み取ったサイズが、ファイルに書かれたサイズと一致しません
preview-image-palette-unexpanded = パレットが展開されていません
preview-image-truncated = ファイルが途中で切れています
preview-image-size-unreadable = 画像のサイズを読み取れません
preview-image-no-frames = 画像にフレームがありません
preview-image-bitmap-header-unknown = ビットマップのヘッダーを判別できません
preview-image-width-invalid = 幅が正しくありません
preview-image-bmp-compressed = 圧縮された BMP には対応していません
preview-image-palette-incomplete = パレットが不完全です
preview-image-bmp-depth-unsupported = { $bits } ビットの BMP には対応していません
preview-image-icon-empty = アイコンに画像が入っていません

## Reasons an SVG can’t be opened

preview-svg-nesting-too-deep = 要素の入れ子が { $max } 段を超えています
preview-svg-entities-too-large = エンティティを展開すると大きくなりすぎます
preview-svg-xml-error = XML の書式が正しくありません（{ $error }）
preview-svg-not-svg = SVG ファイルではありません

## SVG content that couldn’t be drawn (listed in the status bar)

preview-svg-missing-selectors = 一部の CSS セレクター
preview-svg-missing-too-many-effects = 多すぎるクリップ、マスク、パターン、フィルター
preview-svg-missing-animation = アニメーション
preview-svg-missing-foreign-object = 埋め込まれた Web コンテンツ
preview-svg-missing-markers = マーカー
preview-svg-missing-remote-images = リモートの画像
preview-svg-missing-image-not-found = 見つからない画像
preview-svg-missing-nested-svg = 埋め込まれた SVG 画像
preview-svg-missing-image-undecodable = 読み取れない画像
preview-svg-missing-images-too-large = 多すぎる埋め込み画像
preview-svg-missing-filter-effects = 一部のフィルター効果
preview-svg-missing-clip-text = クリップパスの中の文字
preview-svg-missing-text = 文字
preview-svg-missing-text-path = パスに沿った文字

## Markdown preview

preview-markdown-image-alt = 画像
preview-markdown-diagram-expand = すべて表示
preview-markdown-diagram-collapse = 一部だけ表示
preview-markdown-copied = コピーしました
preview-markdown-code-wrap-on = 右端で折り返す
preview-markdown-code-wrap-off = 折り返しをやめる
preview-markdown-link-hint = { $key } を押しながらクリックで開く
preview-markdown-heading-not-found = この見出しは文書にありません
preview-markdown-toc-pin = 見出しの一覧を固定
preview-markdown-toc-unpin = 見出しの一覧の固定を解除
preview-markdown-link-file-not-found = リンク先のファイルが見つかりません
preview-markdown-link-open-failed = リンクを開けませんでした: { $error }
preview-markdown-cache-folder-invalid = キャッシュのフォルダーが正しくありません
preview-markdown-download-failed = ダウンロードに失敗しました
preview-markdown-drop-restructures = ここには移動できません。文書の構造が変わってしまいます
preview-markdown-insert-above = 上にブロックを挿入
preview-markdown-insert-below = 下にブロックを挿入

## Markdown table toolbar

preview-table-insert-row = 行を挿入
preview-table-insert-column = 列を挿入
preview-table-delete-row = 行を削除
preview-table-delete-column = 列を削除
preview-table-delete = 表を削除

## Table preview

preview-table-invalid = 正しい xlsx ファイルではありません
preview-sqlite-invalid = 正しい SQLite 3 データベースではありません
preview-sqlite-no-tables = データベースに、表示できるテーブルがありません
preview-table-unsupported = 暗号化された xlsx と zip64 の xlsx には対応していません
preview-office-damaged = ファイルが壊れています（{ $part }）
preview-table-too-large = ファイルが大きすぎます
preview-table-no-sheets = ブックに、表示できるシートがありません
preview-table-empty = このシートは空です
preview-table-truncated = 表が大きすぎるため、最初の部分だけを表示しています
preview-table-sheet = シート { $number }
preview-table-sort-asc = 昇順に並べ替え（A → Z）
preview-table-sort-desc = 降順に並べ替え（Z → A）
preview-table-filter-placeholder = 値を絞り込む…
preview-table-filter-select-all = すべて選択
preview-table-filter-reset = リセット
preview-table-filter-blanks = （空白）
preview-table-filter-empty = 一致する値はありません
preview-table-filter-truncated = 値を最初の { $limit } 種類まで表示しています
preview-table-filter-summary = { $shown } / { $total } 行
preview-table-filter-clear-all = 絞り込みを解除

## Open in browser

preview-browser-unsaved = ブラウザーで開きました。表示されるのは最後に保存した内容です。保存していない変更があります。
preview-browser-failed = ブラウザーを開けませんでした: { $error }
preview-browser-none = 既定のブラウザーが設定されていません

## Word document preview

preview-docx-invalid = 正しい docx ファイルではありません
preview-docx-unsupported = 暗号化された docx と zip64 の docx には対応していません
preview-docx-too-large = ファイルが大きすぎます
preview-docx-comment = コメント（{ $author }）:
preview-docx-chart = グラフ
preview-docx-chart-titled = グラフ: { $title }
preview-docx-chart-series = { $count } 系列: { $names }
preview-docx-chart-category = 項目
preview-docx-image-unsupported = 画像「{ $name }」は { $format } 形式のため、プレビューできません

## PowerPoint presentation preview

preview-pptx-invalid = 正しい pptx ファイルではありません
preview-pptx-unsupported = 暗号化された pptx と zip64 の pptx には対応していません
preview-pptx-too-large = ファイルが大きすぎます
preview-pptx-no-slides = 表示できるスライドがありません
preview-pptx-slide = スライド { $number }
preview-pptx-slide-titled = スライド { $number }: { $title }

## EPUB book preview

preview-epub-invalid = 正しい EPUB ファイルではありません
preview-epub-unsupported = 暗号化された EPUB と zip64 の EPUB には対応していません
preview-epub-drm = DRM で保護された書籍はプレビューできません
preview-epub-too-large = ファイルが大きすぎます
preview-epub-chapter-damaged = 「{ $name }」を読み取れません。ファイルが壊れています

## PDF preview

preview-pdf-needs-poppler = PDF をプレビューするには poppler-utils をインストールしてください
preview-pdf-invalid = 正しい PDF ファイルではありません
preview-pdf-zoom = PDF の表示倍率 { $zoom }%
preview-pdf-page = { $page } / { $total } ページ
preview-picture-zoom = 画像の表示倍率 { $zoom }%
preview-gif-play = GIF を再生
preview-gif-pause = GIF を一時停止
preview-media-play = 再生
preview-media-pause = 一時停止
preview-media-mute = 消音
preview-media-unmute = 消音を解除
preview-media-failed = このファイルを再生できませんでした
preview-pdf-encrypted = 暗号化された PDF はプレビューできません
preview-pdf-empty = PDF にページがありません
preview-pdf-too-large = ファイルが大きすぎます
preview-pdf-not-regular-file = 通常のファイルではありません
preview-pdf-render-failed = ページを表示できませんでした
preview-pdf-render-failed-code = ページを表示できませんでした（エラー { $code }）
latex-compiling = コンパイルしています…
latex-progress-download = コンパイル中 · { $name } をダウンロードしています
latex-progress-pass = コンパイル中 · { $pass } 回目
latex-progress-page = コンパイル中 · { $page } ページ
latex-failed = コンパイルに失敗しました
latex-problems = エラー { $count } 件
latex-problems-tip = クリックするとエラーの一覧を表示します
latex-rc-confirm = プロジェクトの latexmkrc を実行しますか？
latex-rc-confirm-detail = 「{ $path }」の latexmkrc は、latexmk がコンパイル時に実行するプログラムです。実行しなくても文書はコンパイルできますが、その設定は反映されません。
latex-rc-confirm-button = 実行
latex-rc-skipped = latexmkrc は未実行
latex-rc-skipped-tip = プロジェクトの latexmkrc を実行していないため、その設定は反映されていません。クリックすると、実行するかどうかを選べます
latex-rc-run = プロジェクトの latexmkrc を実行…

## Writing commands opened with /

preview-slash-heading-1 = 見出し 1
preview-slash-heading-2 = 見出し 2
preview-slash-heading-3 = 見出し 3
preview-slash-heading-4 = 見出し 4
preview-slash-heading-5 = 見出し 5
preview-slash-heading-6 = 見出し 6
preview-slash-bullet = 箇条書き
preview-slash-ordered = 番号付きリスト
preview-slash-task = タスクリスト
preview-slash-quote = 引用
preview-slash-details = 開閉できるブロック
preview-slash-code = コードブロック
preview-slash-math = 数式ブロック
preview-slash-table = 表
preview-slash-divider = 区切り線
preview-slash-image = 画像
preview-slash-link = リンク
preview-slash-callout-note = コールアウト: メモ
preview-slash-callout-tip = コールアウト: ヒント
preview-slash-callout-important = コールアウト: 重要
preview-slash-callout-warning = コールアウト: 警告
preview-slash-callout-caution = コールアウト: 注意
preview-slash-inline-math = 文中の数式
preview-slash-flowchart = フローチャート
preview-slash-sequence = シーケンス図
preview-slash-gantt = ガントチャート
preview-slash-contents = 目次
preview-slash-date = 今日の日付

## Selection toolbar

preview-tool-bold = 太字
preview-tool-italic = 斜体
preview-tool-strike = 取り消し線
preview-tool-code = 文中のコード
preview-tool-highlight = 蛍光ペン
preview-tool-link = リンク
