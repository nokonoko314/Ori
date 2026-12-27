## Task names.

format-task-format = 整形
format-task-fix = 修正
format-cancelled = キャンセルしました

## Formatter rows in Settings.

format-tool-custom = カスタム
format-tool-from-project = プロジェクトの設定（.winc/config.json）で指定
format-tool-auto = 自動
format-tool-auto-reason = 自動 · { $reason } による
format-tool-auto-installed = 自動 · インストール済み
format-tool-auto-with-reason = { $name }（{ $reason }）
format-tool-unset = 未設定
format-tool-off = 無効
format-tool-off-project = プロジェクトの設定で無効
format-tool-off-detail = { $task ->
        [fix] この言語では修正ツールを実行しません。もう一度有効にするには、ツールを選んでください
       *[other] この言語では整形ツールを実行しません。もう一度有効にするには、ツールを選んでください
    }
format-tool-fix-unset = プロジェクトに修正ツールが設定されていません。使うツールを選んでください
format-tool-no-auto = 自動では選ばれません。使うツールを選んでください
format-tool-no-preset = あらかじめ用意されたツールはありません。「カスタムコマンド…」を選んでください
format-tool-searching = 使えるツールを探しています…
format-tool-status-unknown = インストール状況は不明
format-tool-not-installed = 未インストール
format-tool-not-installed-names = { $names } は未インストール
format-tool-list-comma = { "、" }
format-tool-list-separator = { "または" }
format-tool-reads-disk = このコマンドはディスク上のファイルを読むため、保存していない変更は含まれません
format-tool-not-found = 「{ $tool }」が見つかりません
format-install-link = インストール方法…
format-tool-custom-command = カスタムコマンド…
format-tool-remove = 削除
format-tool-disable = 無効にする

## Confirmation before running.

format-approval-on-save-what = プロジェクトの「保存時に{ $task ->
        [fix] 修正
       *[other] 整形
    }」の設定
format-approval-on-save-detail = このプロジェクトの .winc/config.json は、保存のたびに{ $task ->
        [fix] 問題を修正する
       *[other] ファイルを整形する
    }よう求めています。{ $task ->
        [fix] 修正ツール
       *[other] 整形ツール
    }はプロジェクトの設定を読み込んで実行するため、このプロジェクトを信頼できる場合だけ許可してください。
format-approval-project-command = プロジェクトの設定にある{ $task ->
        [fix] 修正
       *[other] 整形
    }コマンド
format-approval-project-command-detail = .winc/config.json のコマンド: { $command }
format-approval-project-tool = プロジェクト内の「{ $tool }」
format-approval-project-tool-detail = { $path } はこのプロジェクトに含まれています。このプロジェクトを信頼できる場合だけ実行してください。
format-approval-allow-question = { $what }を許可しますか？
format-approval-run-question = { $what }の実行を許可しますか？
format-approval-allow = 許可
format-approval-run = 実行
format-approval-use-system = インストール済みのものを使う
format-approval-deny = 許可しない
format-approval-declined = { $what }は実行しないと選択されています
format-approval-needed = 先に、{ $what }を実行してよいか確認してください

## Formatting results.

format-unsaved-no-language = ファイルが保存されていないため、言語がわかりません。ステータスバーで言語を選んでください
format-unsaved-reads-disk = ファイルが保存されていません。{ $language } の{ $task ->
        [fix] 修正
       *[other] 整形
    }コマンドは、ディスク上のファイルを読む必要があります
format-save-note = { $tool } で { $count } 行を{ $task ->
        [fix] 修正
       *[other] 整形
    }しました
format-save-step-failed = { $task ->
        [fix] 修正
       *[other] 整形
    }できませんでした: { $error }
format-organize-note = { $tool } で import を整理しました（{ $count } 行）
format-organize-failed = import を整理できませんでした: { $error }
format-saved-with-notes = { $name } を保存しました。{ $notes }
format-note-separator = { "。" }
format-clean = すでに整形されています。変更はありません
format-clean-selection = 選択範囲はすでに整形されています。変更はありません
format-clean-named = 「{ $name }」はすでに整形されています。変更はありません
format-fix-clean = 修正する問題はありません
format-fix-clean-named = 「{ $name }」に修正する問題はありません
format-modified-during = { $task ->
        [fix] 修正
       *[other] 整形
    }中にファイルが変わったため、結果を反映しませんでした
format-modified-during-named = { $task ->
        [fix] 修正
       *[other] 整形
    }中に「{ $name }」が変わったため、結果を反映しませんでした
format-applied = { $tool } で{ $task ->
        [fix] 修正
       *[other] 整形
    }しました（{ $count } 行を変更）
format-applied-selection = { $tool } で選択範囲を{ $task ->
        [fix] 修正
       *[other] 整形
    }しました（{ $count } 行を変更）
format-applied-named = { $tool } で「{ $name }」を{ $task ->
        [fix] 修正
       *[other] 整形
    }しました（{ $count } 行を変更）
format-failed = { $task ->
        [fix] 修正
       *[other] 整形
    }できませんでした: { $error }
format-failed-named = 「{ $name }」を{ $task ->
        [fix] 修正
       *[other] 整形
    }できませんでした: { $error }

## Errors while running tools.

format-unknown-language = ファイルの言語を判別できませんでした
format-no-fixer-configured = プロジェクトに { $language } の修正ツール（{ $names }）が設定されていません。設定で指定できます
format-no-auto-tool = { $language } には、自動で使える{ $task ->
        [fix] 修正ツール
       *[other] 整形ツール
    }がありません。設定でコマンドを指定してください
format-tool-turned-off = { $language } の{ $task ->
        [fix] 修正
       *[other] 整形
    }は、設定で無効になっています
format-command-empty = コマンドが空です
format-command-winc-dir-remote = { "{winc-dir}" } を使えるのは、このコンピューターで動くツールだけです
format-command-winc-dir-failed = Ori があるフォルダーが見つかりませんでした
format-command-unclosed-single-quote = コマンドの単一引用符が閉じられていません
format-command-unclosed-double-quote = コマンドの二重引用符が閉じられていません
format-no-formatter-installed = { $language } の整形ツール（{ $names }）がインストールされていません
format-no-range = 「{ $tool }」は選択範囲だけを整形できません
format-range-reads-file = 「{ $tool }」はファイル全体を対象とするため、選択範囲だけを整形できません
format-preset-tool-not-found = プロジェクトは { $preset } を使いますが（{ $reason }）、「{ $tool }」が見つかりませんでした
format-no-permission = 「{ $tool }」に実行権限がありません
format-spawn-failed = 「{ $tool }」を起動できませんでした（{ $error }）
format-plugin-not-ready = 「{ $name }」は、文書を整形する前に停止しました
format-plugin-no-access = 「{ $name }」はこのファイルの読み取りを許可されていないため、整形できません
format-timeout = 「{ $tool }」が { $count } 秒以内に終わりませんでした。インストール直後は時間がかかることがあります。もう一度試してください
format-output-too-large = 「{ $tool }」の出力が { $size } MB を超えています
format-exit-code = 終了コード { $code }
format-killed-by-signal = シグナルで終了しました
format-transcript-note = （作業フォルダー: ファイルがあるフォルダー、{ $status }）
format-tool-error = 「{ $tool }」が失敗しました（終了コード { $code }）
format-tool-exited = 「{ $tool }」が予期せず終了しました
format-no-output = 「{ $tool }」の出力がありませんでした
format-tool-edited-file = 「{ $tool }」がディスク上のファイルを変更しました。コマンドでは { "{file}" } の代わりに { "{temp-file}" } を使ってください
format-temp-file-local-only = 「{ $tool }」のコマンドは { "{temp-file}" } を使っています。これはローカルのファイルでしか使えません
format-temp-file-failed = 一時ファイルを使えませんでした: { $error }
format-output-not-utf8 = 「{ $tool }」の出力が UTF-8 のテキストではありません
format-eslint-unreadable = 「{ $tool }」の結果を読み取れませんでした
format-eslint-parse-error = 構文エラー
format-eslint-fatal = { $message }（{ $line }:{ $column }）
format-error-position = （{ $line }:{ $column }）
format-file-too-large = ファイルが大きすぎます
format-json-syntax-error = JSON の { $line } 行 { $column } 列が正しくありません
format-json-depth-limit = JSON の入れ子が深すぎます
format-json-builtin = 内蔵の JSON 整形

## Installation guide.

format-install-title = 整形ツールをインストール
format-install-not-found-one = 「{ $tool }」が見つかりませんでした。
format-install-not-found-many = 整形ツールが見つかりませんでした。次のどれかをインストールしてください。Ori は、インストールされている最初のものを使います: { $tools }。
format-install-quoted = 「{ $name }」
format-install-list-separator = { "、" }
format-install-intro =
    Ori は整形ツールや修正ツールを内蔵していません。システムやプロジェクトに
    インストールされたツールを使います。インストールした後は、もう一度
    試すだけで使えます。Ori を再起動する必要はありません。
format-install-run-any = 次のどれかをターミナルで実行してください（先にパッケージマネージャーのインストールが必要です）:
format-install-run-here = ターミナルで実行してください（このコンピューターで使えます）:
format-install-other = ほかの方法:
format-install-docs = ドキュメント: { $url }
format-install-project-declared = プロジェクトの package.json に、この依存パッケージがすでに書かれています。プロジェクトの依存パッケージをインストールしてください:
format-install-add-to-project = プロジェクトの開発用の依存パッケージとして追加します（チームで同じ版を使えます）:
format-install-note-rustfmt = rustfmt は Rust ツールチェーンに含まれています。ない場合は rustup でインストールしてください。
format-install-note-gofmt = gofmt は Go に含まれています。
format-install-note-eslint = ESLint は通常、プロジェクトにインストールします。このコマンドは ESLint をインストールし、設定ファイルを作成します。
format-install-note-clang-format = clang-format は、macOS の Xcode と Command Line Developer Tools に含まれています。
format-install-note-swift-format = swift-format は、Xcode 16 以降と Command Line Developer Tools に含まれています。
format-install-note-xmllint = xmllint は macOS に最初から入っています。
