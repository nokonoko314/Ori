# 右クリックメニューとファイル種類別アイコンの登録（現在のユーザーだけ。管理者権限は不要）。
#   .\register.ps1           登録する
#   .\register.ps1 -Remove   登録を消す
# 既定のアプリは変更しない。種類別アイコンは、その種類の既定のアプリを Ori にすると表示される。
param([switch]$Remove)
$ErrorActionPreference = 'Stop'
$name = 'Ori'
$exe = "$PSScriptRoot\ori.exe"
$classes = 'HKCU:\Software\Classes'
$types = [ordered]@{
    pdf = @('PDF 文書', @('pdf')); image = @('画像', @('png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'svg'))
    web = @('HTML 文書', @('html', 'htm')); word = @('Word 文書', @('docx')); sheet = @('表', @('xlsx', 'csv', 'tsv'))
    slide = @('スライド', @('pptx')); markdown = @('Markdown 文書', @('md', 'markdown')); text = @('テキスト', @('txt', 'log'))
}
# 種類の登録名（mado.pdf など）は、改名前の Mado のまま使う。変えると、Windows で選んだ既定のアプリが無効になる。画面には出ない。
$menus = "$classes\*\shell\ori", "$classes\Directory\shell\ori", "$classes\Directory\Background\shell\ori"
$oldMenus = $menus -replace 'ori$', 'mado'
function Set-Default($key, $value) {
    $k = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($key.Substring(6)); $k.SetValue('', $value); $k.Dispose()
}
function Remove-Tree($key) { [Microsoft.Win32.Registry]::CurrentUser.DeleteSubKeyTree($key.Substring(6), $false) }
foreach ($key in $menus + $oldMenus) { Remove-Tree $key }
foreach ($type in $types.Keys) {
    Remove-Tree "$classes\mado.$type"
    foreach ($ext in $types[$type][1]) {
        $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Software\Classes\.$ext\OpenWithProgids", $true)
        if ($k) { $k.DeleteValue("mado.$type", $false); $k.Dispose() }
    }
}
Remove-Tree 'HKCU:\Software\Mado'; Remove-Tree 'HKCU:\Software\Ori'
$apps = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\RegisteredApplications'); $apps.DeleteValue($name, $false); $apps.DeleteValue('Mado', $false)
if (-not $Remove) {
    if (-not (Test-Path $exe)) { throw "見つかりません: $exe" }
    foreach ($key in $menus) {
        $arg = if ($key -like '*Directory*') { '%V' } else { '%1' }
        Set-Default $key "${name}で開く"
        [Microsoft.Win32.Registry]::SetValue($key.Replace('HKCU:', 'HKEY_CURRENT_USER'), 'Icon', "`"$exe`"")
        Set-Default "$key\command" "`"$exe`" `"$arg`""
    }
    $cap = 'HKEY_CURRENT_USER\Software\Ori\Capabilities'
    [Microsoft.Win32.Registry]::SetValue($cap, 'ApplicationName', $name)
    [Microsoft.Win32.Registry]::SetValue($cap, 'ApplicationDescription', '軽いエディター兼ビューア')
    foreach ($type in $types.Keys) {
        $class = "$classes\mado.$type"
        Set-Default $class "$($types[$type][0]) ($name)"
        Set-Default "$class\DefaultIcon" "`"$PSScriptRoot\icons\$type.ico`""
        Set-Default "$class\shell\open\command" "`"$exe`" `"%1`""
        foreach ($ext in $types[$type][1]) {
            [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\Software\Classes\.$ext\OpenWithProgids", "mado.$type", '')
            [Microsoft.Win32.Registry]::SetValue("$cap\FileAssociations", ".$ext", "mado.$type")
        }
    }
    $apps.SetValue($name, 'Software\Ori\Capabilities')
}
$apps.Dispose()
Add-Type -Namespace Win32 -Name Shell -MemberDefinition '[DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, uint f, System.IntPtr a, System.IntPtr b);'
[Win32.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
if ($Remove) { '登録を消しました' } else { "登録しました: $exe" }
