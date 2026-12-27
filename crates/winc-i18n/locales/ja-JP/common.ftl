## Text shared across areas: common buttons and options.

common-button-mnemonic = { $title }（{ $key }）
common-cancel = キャンセル
common-dont-ask = 次回から確認しない
common-open = 開く
common-save = 保存
common-save-as-label = 別名で保存:
common-list-separator = {"、"}
common-open-with-default-app = 既定のアプリで開く
common-reveal-in-finder = Finder で表示
common-reveal-in-folder = { $platform ->
    [windows] エクスプローラーで表示
   *[other] フォルダーで表示
}
common-key-enter = { $platform ->
    [macos] ↩
   *[other] Enter
}
common-close = 閉じる
common-close-dialog-first = 先に、開いているダイアログを閉じてください

## Move to Trash

common-trash = ごみ箱
common-trash-confirm-folder = フォルダー「{ $name }」と中身を{ common-trash }に移動しますか？
common-trash-confirm-item = 「{ $name }」を{ common-trash }に移動しますか？
common-trash-confirm-items = この { $count } 項目を{ common-trash }に移動しますか？
common-trash-confirm-detail = { common-trash }から元に戻せます。
common-trash-move = { common-trash }に移動
common-trash-moved-item = { common-trash }に移動しました: { $name }
common-trash-moved-items = { $count } 項目を{ common-trash }に移動しました
common-delete-confirm-folder = フォルダー「{ $name }」と中身を完全に削除しますか？
common-delete-confirm-item = 「{ $name }」を完全に削除しますか？
common-delete-confirm-items = この { $count } 項目を完全に削除しますか？
common-delete-confirm-detail = { common-trash }には入らず、元に戻せません。
common-delete-button = 完全に削除
common-deleted-item = 削除しました: { $name }
common-deleted-items = { $count } 項目を削除しました
common-trash-delete-failed = 「{ $name }」を削除できませんでした: { $error }
common-trash-delete-failed-many = 「{ $name }」など { $count } 項目を削除できませんでした: { $error }
common-trash-invalid-path = パスが正しくありません
common-trash-no-file-manager = システムのファイルサービスを利用できません
common-trash-failed = { common-trash }に移動できませんでした
common-trash-failed-code = { common-trash }に移動できませんでした（エラー { $code }）
common-trash-cancelled = キャンセルしました。{ common-trash }には何も移動していません
common-trash-unsupported = この環境では、ごみ箱への移動に対応していません

## Opening links (terminal, Markdown preview)

common-link-scheme-not-allowed = 開けるのは http、https、mailto のリンクだけです
common-link-invalid = アドレスが正しくないため、このリンクを開けませんでした

## New Worktree and New Branch dialogs

common-dialog-new-worktree = 新しいワークツリー
common-dialog-new-branch = 新しいブランチ
common-dialog-branch = ブランチ
common-dialog-name = 名前
common-dialog-base = 作成元
common-dialog-location = 場所
common-dialog-worktree-placeholder = 新規または既存のブランチ名
common-dialog-branch-placeholder = 新しいブランチ名
common-dialog-branch-name = ブランチ名
common-dialog-copy-ignored = 無視されているファイルもコピー
common-dialog-open-in-new-window = 新しいウィンドウで開く
common-dialog-checkout-after-create = 作成後にチェックアウト
common-dialog-track-remote = 選択したリモートブランチを追跡
common-dialog-upstream-hint = 上流ブランチ: {$upstream}
common-dialog-no-upstream-hint = 上流ブランチなし
common-dialog-creating = 作成しています…
common-dialog-error-title = エラーの詳細
common-dialog-error-details = 詳細
common-dialog-copy-error = エラーをコピー

## Move to the Applications folder

app-move-title = Ori を「アプリケーション」フォルダーに移動しますか？
app-move-detail = Ori は「{ $folder }」から直接動いているため、自動で更新できません。「アプリケーション」フォルダーに移動すると、元のファイルはゴミ箱に入り、Mac に残る Ori は 1 つだけになります。
app-move-detail-image = Ori はディスクイメージから動いているため、自動で更新できません。「アプリケーション」フォルダーに移動すると、ディスクイメージは取り出され、Mac に残る Ori は 1 つだけになります。
app-move-button = 「アプリケーション」フォルダーに移動
app-move-stay = 移動しない
app-move-failed = 「アプリケーション」フォルダーに移動できませんでした: { $error }
app-move-target-running = 「アプリケーション」フォルダーの Ori が動いています。先に終了してください
app-move-trash-failed = 「{ $path }」をゴミ箱に移動できませんでした
app-move-copy-failed = コピーに失敗しました（{ $status }）
app-move-relaunch-failed = Ori を再び起動できませんでした: { $error }
app-move-unknown-location = Ori の場所を確認できませんでした
close-confirm-quit = 終了しますか？
close-confirm-window = このウィンドウを閉じますか？
net-proxy = プロキシサーバーに接続できませんでした
net-proxy-auth = プロキシサーバーの認証が必要です
net-certificate = サーバーの証明書を確認できませんでした
net-timeout = 接続がタイムアウトしました
net-network = サーバーに接続できませんでした
net-server = サーバーがエラーを返しました
net-rate-limited = リクエストが多すぎます。しばらくしてからやり直してください
net-invalid = 応答の内容が正しくありません
