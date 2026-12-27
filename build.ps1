# ビルドして、使える状態のフォルダーを作る。使い方: .\build.ps1 [-Out 出力先]
# 出力先に data フォルダーがある場合（使用中の設定）は残す。
param([string]$Out = "$PSScriptRoot\dist\Ori", [int]$Jobs = 8)
$ErrorActionPreference = 'Stop'
$cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe"
$running = Get-Process ori -ErrorAction Ignore | Where-Object { $_.Path -like "$Out\*" }
if ($running) { throw "Ori が起動中です。閉じてから実行してください: $Out" }
& $cargo build --release --locked --manifest-path "$PSScriptRoot\Cargo.toml" -p winc -p winc-pty -j $Jobs
if ($LASTEXITCODE -ne 0) { throw 'ビルドに失敗しました' }
$release = "$PSScriptRoot\target\release"
New-Item -ItemType Directory -Force "$Out\data", "$Out\icons" | Out-Null
Copy-Item "$release\ori.exe", "$release\winc-pty.exe", "$PSScriptRoot\LICENSE", "$PSScriptRoot\NOTICE" $Out -Force
Copy-Item "$PSScriptRoot\brand\ico\*.ico" "$Out\icons" -Force
Copy-Item "$PSScriptRoot\register.ps1" $Out -Force
# 初回だけ：SVG と HTML を最初から見た目で開く設定にする。画面右上のボタンで切り替えると、以後はその選択を使う。
if (-not (Test-Path "$Out\data\state.json")) {
    [IO.File]::WriteAllText("$Out\data\state.json", '{"version":"0.3.1030","setupPending":true,"previewMode":{"svg":"preview","html":"preview"}}')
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
