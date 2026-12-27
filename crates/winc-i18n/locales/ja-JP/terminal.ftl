## Panel

terminal-dock-bottom = 下に配置
terminal-dock-right = 右に配置
terminal-maximize-panel = パネルを最大化
terminal-restore-panel = パネルを元の大きさに戻す
terminal-move-to-editor = ターミナルをエディター領域に移動
terminal-move-to-panel = ターミナルをパネルに移動
terminal-tab-default-name = ターミナル
terminal-tab-remote = { $name }（{ $host }）
terminal-new = 新しいターミナル
terminal-module-disabled = ターミナルモジュールが有効になっていません

## Terminal helper

terminal-helper-missing = ターミナルの補助プログラムが見つかりません。Ori を入れ直してください
terminal-helper-start-failed = ターミナルの補助プログラムを起動できませんでした: { $error }
terminal-start-not-found = プログラム「{ $program }」が見つかりません
terminal-start-failed = 「{ $program }」を起動できませんでした: { $error }
terminal-needs-conpty = ターミナルには Windows 10 バージョン 1809 以降が必要です
terminal-helper-exited = ターミナルの補助プログラムが終了しました
terminal-helper-version-mismatch = ターミナルの補助プログラムと Ori の版が合っていません。Ori を入れ直してください
terminal-process-exited = プロセスが終了しました（終了コード { $code }）
terminal-disconnected = ターミナルの接続が切れました
terminal-preparing = { $host } のターミナルを準備しています…
terminal-restart = 再起動
terminal-restart-confirm = このターミナルを再起動しますか？
terminal-restart-confirm-detail = このターミナルとの接続が切れています。再起動すると、その中でまだ動いているプログラムは終了します。
terminal-restart-confirm-action = 再起動

## Commands and output

terminal-command-fallback = コマンド
terminal-quoted-command = 「{ $command }」
terminal-command-failed = { $name } が終了コード { $code } で失敗しました（{ $duration }）
terminal-command-finished = { $name } が終わりました（{ $duration }）
terminal-command-copied = コマンドをコピーしました
terminal-output-restored = 前回の出力
terminal-no-failed-commands = 失敗したコマンドはありません
terminal-run-failed-diagnostic = コマンドが失敗しました: { $command }
terminal-no-error-location = 最後に失敗したコマンドの出力に、ファイルの場所はありません
terminal-error-position = エラー { $index }/{ $total }: { common-key-enter } で開く
terminal-folded-lines-unit = { $count ->
       *[other] 行
    }
terminal-selection-copied = 選択範囲をコピーしました
terminal-link-open-failed = リンクを開けませんでした: { $error }
terminal-port-forwarded = { $host } のポート { $remote } を、ローカルのポート { $local } に転送しています
terminal-port-forward-failed = { $host } のポート { $remote } を転送できませんでした: { $error }
terminal-port-not-listening = { $host } のポート { $remote } で待ち受けているプログラムはありません
terminal-notification = { $title }: { $body }
terminal-status-permission = 承認が必要です
terminal-status-question = 回答が必要です
terminal-status-auth = サインインが必要です
terminal-status-blocked = 確認が必要です
terminal-status-error = 失敗しました

## Find

terminal-find-placeholder = ターミナル内を検索
terminal-find-searching = 検索しています…
terminal-find-no-results = 見つかりません

## Close confirmation

terminal-quit-confirm-one = 「{ $name }」を終了させて、Ori を閉じますか？
terminal-quit-confirm-many = 実行中のプログラム { $count } 個を終了させて、Ori を閉じますか？
terminal-quit-confirm-detail = ターミナルでプログラムが動いています。Ori を終了すると、それらも終了します。
terminal-close-window-confirm-one = 「{ $name }」を終了させて、ウィンドウを閉じますか？
terminal-close-window-confirm-many = 実行中のプログラム { $count } 個を終了させて、ウィンドウを閉じますか？
terminal-close-window-confirm-detail = このウィンドウのターミナルでプログラムが動いています。ウィンドウを閉じると、それらも終了します。
terminal-switch-folder-confirm-one = 「{ $name }」を終了させて、別のフォルダーを開きますか？
terminal-switch-folder-confirm-many = 実行中のプログラム { $count } 個を終了させて、別のフォルダーを開きますか？
terminal-switch-folder-confirm-detail = ターミナルでプログラムが動いています。このウィンドウで別のフォルダーを開くと、現在のフォルダーのターミナルが閉じ、プログラムも終了します。
terminal-switch-folder-confirm-button = 開く
terminal-close-folder-confirm-one = 「{ $name }」を終了させて、フォルダーを閉じますか？
terminal-close-folder-confirm-many = 実行中のプログラム { $count } 個を終了させて、フォルダーを閉じますか？
terminal-close-folder-confirm-detail = ターミナルでプログラムが動いています。フォルダーを閉じると、それらも終了します。
terminal-close-confirm = 「{ $name }」を終了しますか？
terminal-close-confirm-detail = このターミナルのタブを閉じると、中で動いているプログラムも終了します。
terminal-paste-confirm = ターミナルに { $count } 行を貼り付けますか？
terminal-paste-confirm-detail = ターミナルのプログラムがブラケットペーストを有効にしていないため、貼り付けた各行がすぐに別々のコマンドとして実行されます。
terminal-upload-started = クリップボードの内容を { $host } に送っています…
terminal-upload-failed = クリップボードの内容をリモートホストに送れませんでした: { $error }
terminal-upload-folder = リモートのターミナルにフォルダーは貼り付けられません: { $name }
terminal-upload-too-large = { $size } は大きすぎて、リモートホストに送れません（上限 { $limit }）
terminal-upload-no-image = クリップボードの画像を読み取れませんでした
terminal-upload-no-folder = リモートホストに、保存用のフォルダーを作成できませんでした
terminal-upload-elsewhere = リモートホストに送りました: { $path }
terminal-image-paste-failed = クリップボードの画像を貼り付けられませんでした: { $error }
terminal-image-saved-elsewhere = クリップボードの画像を { $path } に保存しました

## 运行配置。

terminal-shell-select = シェルを選択
terminal-run-select = 実行構成を選択
terminal-run-again = もう一度実行
terminal-run-confirm = 「{ $name }」を実行しますか？
terminal-run-confirm-detail = このコマンドはプロジェクトの .winc/run.json にあり、あなたのユーザー権限で実行されます。このプロジェクトを信頼できる場合だけ実行してください。
terminal-run-confirm-detected = このコマンドは、Ori がプロジェクトのファイルから作ったもので、プロジェクトのコードを実行します。このプロジェクトを信頼できる場合だけ実行してください。
terminal-run-confirm-command = コマンド: { $command }
terminal-run-confirm-cwd = 作業フォルダー: { $cwd }
terminal-run-confirm-env = 環境変数: { $variable }
terminal-run-confirm-action = 実行
terminal-python-confirm = このプロジェクトの Python 環境をターミナルで読み込みますか？
terminal-python-confirm-detail = 環境は { $path } にあります。読み込むと、同じ名前のシステムコマンドより、この環境のプログラムが優先されます。このプロジェクトを信頼できる場合だけ読み込んでください。
terminal-python-confirm-action = 読み込む
terminal-python-confirm-decline = 読み込まない
terminal-python-placeholder = Python インタープリターを選ぶか、パスを入力…
terminal-python-count = インタープリター { $count } 個
terminal-python-none = 一致するインタープリターはありません
terminal-python-auto = 自動
terminal-python-auto-detail = プロジェクトの仮想環境、uv、Poetry を使います。なければシステムのインタープリターを使います
terminal-python-chosen = Python インタープリター: { $name }
terminal-run-plugin-dropped = プラグインが変更されたため、「{ $name }」は起動しませんでした。
terminal-run-create-failed = 実行構成を作成できませんでした: { $error }
terminal-run-add = 実行構成を追加
terminal-run-stopped = 停止しました
terminal-run-finished = 完了しました
terminal-run-failed = 「{ $name }」が失敗しました（終了コード { $code }）
terminal-run-file-unsupported = 「{ $name }」はターミナルで実行できません。この種類のファイルには対応していません
terminal-run-menu-running = 実行中 · { $command }
terminal-split-group = ターミナル { $count } 個
terminal-git-editor-new-only = すでに開いているターミナルでは、前の Git エディターがそのまま使われます
