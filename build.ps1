# ビルドして、使える状態のフォルダーを作る。使い方: .\build.ps1 [-Out 出力先] [-Quick]
# -Quick は試すとき用。最後の最適化を省くので早く終わるが、本体は大きくなる。配布には使わない。
# 出力先に data フォルダーがある場合（使用中の設定）は残す。
param([string]$Out = "$PSScriptRoot\dist\Ori", [int]$Jobs = 8, [switch]$Quick)
$ErrorActionPreference = 'Stop'
$cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe"
$running = Get-Process ori -ErrorAction Ignore | Where-Object { $_.Path -like "$Out\*" }
if ($running) { throw "Ori が起動中です。閉じてから実行してください: $Out" }
# アプリが新しい版を確認する場所と、署名を確かめる公開鍵。ビルドのときに埋め込む。
if (-not $env:WINC_UPDATE_CHANNELS) { $env:WINC_UPDATE_CHANNELS = 'github=https://github.com/nokonoko314/Ori/releases/latest/download' }
$env:WINC_UPDATE_PUBLIC_KEY = (Get-Content "$PSScriptRoot\release\ori\update-key.pub" -Raw).Trim()
$target = "$PSScriptRoot\target"
if ($Quick) { $target = "$target\quick"; $env:CARGO_PROFILE_RELEASE_LTO = 'off'; $env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = '16' }
# ビルドした PC のユーザー名を含むパスが本体に残らないよう、短い名前に置き換える。
# この変数を使うと .cargo\config.toml の rustflags は無効になるので、同じ crt-static もここで渡す。
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { "$env:USERPROFILE\.cargo" }
$env:CARGO_ENCODED_RUSTFLAGS = @('-C', 'target-feature=+crt-static', "--remap-path-prefix=$cargoHome=cargo", "--remap-path-prefix=$PSScriptRoot=ori") -join [char]0x1f
try {
    & $cargo build --release --locked --manifest-path "$PSScriptRoot\Cargo.toml" -p winc -p winc-pty -j $Jobs --target-dir $target
} finally { Remove-Item Env:CARGO_ENCODED_RUSTFLAGS, Env:CARGO_PROFILE_RELEASE_LTO, Env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS, Env:WINC_UPDATE_CHANNELS, Env:WINC_UPDATE_PUBLIC_KEY -ErrorAction Ignore }
if ($LASTEXITCODE -ne 0) { throw 'ビルドに失敗しました' }
$release = "$target\release"
New-Item -ItemType Directory -Force "$Out\data", "$Out\icons" | Out-Null
Copy-Item "$release\ori.exe", "$release\winc-pty.exe", "$PSScriptRoot\LICENSE", "$PSScriptRoot\NOTICE" $Out -Force
Copy-Item "$PSScriptRoot\brand\ico\*.ico" "$Out\icons" -Force
Copy-Item "$PSScriptRoot\register.ps1", "$PSScriptRoot\ORI.md", "$PSScriptRoot\COMPARISON.md" $Out -Force
# この目印があると、アプリが自分で新しい版に入れ替える。
[IO.File]::WriteAllText("$Out\winc-installation", 'zip')
# 初回だけ：SVG と HTML を最初から見た目で開く設定にする。画面右上のボタンで切り替えると、以後はその選択を使う。
if (-not (Test-Path "$Out\data\state.json")) {
    [IO.File]::WriteAllText("$Out\data\state.json", '{"version":"' + (Get-Content "$PSScriptRoot\VERSION" -Raw).Trim() + '","setupPending":true,"previewMode":{"svg":"preview","html":"preview"}}')
}
# 端末機能の部品（Microsoft 製、MIT ライセンス）。NuGet から決まった版を取り、vendor に残して次回から使う。
$vendor = "$PSScriptRoot\vendor\conpty"
if (-not (Test-Path "$vendor\conpty.dll") -or -not (Test-Path "$vendor\OpenConsole.exe")) {
    $pin = Get-Content "$PSScriptRoot\release\windows\conpty.ps1" -Raw
    $version = [regex]::Match($pin, "version = '([^']+)'").Groups[1].Value
    $sha256 = [regex]::Match($pin, "sha256 = '([^']+)'").Groups[1].Value
    $id = 'microsoft.windows.console.conpty'
    New-Item -ItemType Directory -Force $vendor | Out-Null
    $package = "$vendor\package.zip"
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest "https://api.nuget.org/v3-flatcontainer/$id/$version/$id.$version.nupkg" -OutFile $package -UseBasicParsing
    if ((Get-FileHash $package).Hash -ne $sha256) { Remove-Item $package; throw '端末の部品の内容が想定と違います' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($package)
    try {
        foreach ($entry in 'runtimes/win-x64/native/conpty.dll', 'build/native/runtimes/x64/OpenConsole.exe') {
            [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry($entry), "$vendor\$(Split-Path $entry -Leaf)", $true)
        }
    } finally { $zip.Dispose() }
    Remove-Item $package
}
Copy-Item "$vendor\conpty.dll", "$vendor\OpenConsole.exe" $Out -Force
"完成: $Out"
