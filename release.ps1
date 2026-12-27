# 新しい版を GitHub に公開する。公開すると、使用中の Ori に更新が届く。
# 手順: VERSION の番号を上げ、release\ori\notes.md の先頭に変更点を書いてコミットし、main に送ってから実行する。
# -PackOnly は zip と更新情報を作るだけで、公開しない。-BaseUrl は試すときに zip の置き場所を変える。
param([switch]$PackOnly, [string]$BaseUrl, [int]$Jobs = 2)
$ErrorActionPreference = 'Stop'
$repo = 'nokonoko314/Ori'
$version = (Get-Content "$PSScriptRoot\VERSION" -Raw).Trim()
$tag = "v$version"
if (-not $BaseUrl) { $BaseUrl = "https://github.com/$repo/releases/download/$tag" }
$notes = Get-Content "$PSScriptRoot\release\ori\notes.md" -Raw -Encoding UTF8
$section = [regex]::Match($notes, "(?ms)^## $([regex]::Escape($version)) .*?\r?\n(.*?)(?=^## |\z)").Groups[1].Value.Trim()
if (-not $section) { throw "release\ori\notes.md に $version の説明がありません" }
if (-not $PackOnly) {
    if (git -C $PSScriptRoot status --porcelain) { throw 'コミットしていない変更があります' }
    $head = git -C $PSScriptRoot rev-parse HEAD
    $remote = (git -C $PSScriptRoot ls-remote origin refs/heads/main) -split '\s' | Select-Object -First 1
    if ($head -ne $remote) { throw '手元のコミットが GitHub の main と違います。先に git push origin mado:main を実行してください' }
    if (git -C $PSScriptRoot ls-remote origin "refs/tags/$tag") { throw "$tag は公開済みです。VERSION を上げてください" }
}
$work = "$PSScriptRoot\dist\release"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
& "$PSScriptRoot\build.ps1" -Out "$work\Ori" -Jobs $Jobs
foreach ($file in "$work\Ori\ori.exe", "$work\Ori\winc-pty.exe") {
    $text = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($file))
    if ($text.IndexOf("\Users\$env:USERNAME", [StringComparison]::OrdinalIgnoreCase) -ge 0) { throw "PC のユーザー名が含まれています: $file" }
}
$zip = "$work\Ori-$version-windows-x64.zip"
# .NET Framework の圧縮は区切りに \ を使うことがあるので、名前を / にそろえて入れる。
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::Open($zip, 'Create')
try {
    foreach ($file in Get-ChildItem "$work\Ori" -Recurse -File) {
        $name = $file.FullName.Substring("$work\Ori\".Length).Replace('\', '/')
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $file.FullName, $name, 'Optimal')
    }
} finally { $archive.Dispose() }
# 秘密鍵は、このPCの自分のアカウントでだけ読める形で保存してある。
$secret = Get-Content "$env:USERPROFILE\.ori\update-key.dpapi" -Raw | ForEach-Object { ConvertTo-SecureString $_.Trim() }
$env:WINC_UPDATE_PRIVATE_KEY = (New-Object Net.NetworkCredential('', $secret)).Password
try { node "$PSScriptRoot\release\ori\sign.mjs" $version $zip "$BaseUrl/$(Split-Path $zip -Leaf)" "$work\appcast-windows.xml" }
finally { Remove-Item Env:WINC_UPDATE_PRIVATE_KEY }
if ($LASTEXITCODE -ne 0) { throw '署名に失敗しました' }
if ($PackOnly) { "作成: $work"; return }
[IO.File]::WriteAllText("$work\notes.md", $section)
gh release create $tag $zip "$work\appcast-windows.xml" --repo $repo --target $head --title "Ori $version" --notes-file "$work\notes.md"
if ($LASTEXITCODE -ne 0) { throw '公開に失敗しました' }
