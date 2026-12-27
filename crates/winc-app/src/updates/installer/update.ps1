# Runs outside the application so Windows can replace both native executables.
# Passed with -Command; the parameters come from WINC_UPDATE_* environment variables.
$ErrorActionPreference = 'Stop'
$ParentId = [int]$env:WINC_UPDATE_PARENT
$Setup = $env:WINC_UPDATE_SETUP
$Executable = $env:WINC_UPDATE_EXE
$Installer = $env:WINC_UPDATE_KIND
$Relaunch = $env:WINC_UPDATE_RELAUNCH
$Expected = $env:WINC_UPDATE_SHA256
$held = $null
function Get-Sha256([IO.Stream]$stream) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { -join ($sha.ComputeHash($stream) | ForEach-Object { $_.ToString('x2') }) }
    finally { $sha.Dispose() }
}
function Wait-Unlocked([string]$directory, [string[]]$paths, [int]$timeoutSeconds = 10) {
    $deadline = [DateTime]::UtcNow.AddSeconds($timeoutSeconds)
    $prefix = [IO.Path]::GetFullPath($directory).TrimEnd([char]92) + [char]92
    # Wait for sibling processes (winc-pty.exe, OpenConsole.exe) in the install folder, works even un-elevated for MSI.
    while ([DateTime]::UtcNow -lt $deadline) {
        $alive = @(Get-Process -Name ori,winc,winc-pty,OpenConsole -ErrorAction SilentlyContinue | Where-Object {
            $_.Path -and $_.Path.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
        })
        if ($alive.Count -eq 0) { break }
        Start-Sleep -Milliseconds 200
    }
    # Then wait for file handles (e.g. AV scanner) to release; skip when un-elevated under Program Files.
    while ([DateTime]::UtcNow -lt $deadline) {
        $locked = $false
        foreach ($path in $paths) {
            if (-not $path -or -not (Test-Path -LiteralPath $path)) { continue }
            try {
                $probe = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
                $probe.Dispose()
            } catch [UnauthorizedAccessException] {
                return
            } catch {
                $locked = $true
                break
            }
        }
        if (-not $locked) { return }
        Start-Sleep -Milliseconds 200
    }
}
# Replaces the files of a zip installation. The user's settings in `data` are never touched, and
# the previous files are put back when any step fails.
function Install-Zip([IO.Stream]$package, [string]$directory, [string]$work, [string]$program) {
    Add-Type -AssemblyName System.IO.Compression
    $new = Join-Path $work 'new'
    $old = Join-Path $work 'old'
    foreach ($path in $new, $old) {
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
        [void][IO.Directory]::CreateDirectory($path)
    }
    $prefix = [IO.Path]::GetFullPath($new).TrimEnd([char]92) + [char]92
    $names = @()
    $package.Position = 0
    $zip = New-Object IO.Compression.ZipArchive($package, [IO.Compression.ZipArchiveMode]::Read, $true)
    try {
        foreach ($entry in $zip.Entries) {
            if (-not $entry.Name) { continue }
            $target = [IO.Path]::GetFullPath((Join-Path $new $entry.FullName))
            if (-not $target.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
                throw 'the update package contains an unsafe path'
            }
            $name = $target.Substring($prefix.Length)
            if ($name.Split([char]92)[0] -eq 'data') { continue }
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
            $from = $entry.Open()
            try {
                $to = [IO.File]::Create($target)
                try { $from.CopyTo($to) } finally { $to.Dispose() }
            } finally { $from.Dispose() }
            $names += $name
        }
    } finally { $zip.Dispose() }
    if ($names -notcontains $program) { throw 'the update package does not contain the application' }
    foreach ($name in $names) {
        $current = Join-Path $directory $name
        if (Test-Path -LiteralPath $current) {
            $saved = Join-Path $old $name
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $saved))
            [IO.File]::Copy($current, $saved, $true)
        }
    }
    $done = @()
    try {
        foreach ($name in $names) {
            $current = Join-Path $directory $name
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $current))
            $done += $name
            [IO.File]::Copy((Join-Path $new $name), $current, $true)
        }
    } catch {
        $reason = $_
        foreach ($name in $done) {
            $current = Join-Path $directory $name
            $saved = Join-Path $old $name
            try {
                if (Test-Path -LiteralPath $saved) { [IO.File]::Copy($saved, $current, $true) }
                elseif (Test-Path -LiteralPath $current) { [IO.File]::Delete($current) }
            } catch { Write-Error "could not restore $name" -ErrorAction Continue }
        }
        throw $reason
    }
    foreach ($path in $new, $old) { Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction SilentlyContinue }
}
# Kept for the catch block: the environment variables are removed before the installer runs.
$Log = if ($Setup) { Join-Path (Split-Path -Parent $Setup) 'install-error.log' }
try {
    # The installer and the relaunched application inherit this environment.
    Remove-Item -Path Env:WINC_UPDATE_*
    $parent = Get-Process -Id $ParentId -ErrorAction SilentlyContinue
    if ($parent) { $parent.WaitForExit() }
    $directory = Split-Path -Parent $Executable
    $watched = @(
        $Executable,
        (Join-Path $directory 'winc-pty.exe'),
        (Join-Path $directory 'OpenConsole.exe'),
        (Join-Path $directory 'conpty.dll')
    )
    Wait-Unlocked $directory $watched 10
    # The package was verified when it was downloaded and has sat in the temporary directory
    # since. Open it without write or delete sharing, check it is still those bytes, and keep
    # it open until the installer has finished: nothing can replace it after this check.
    $held = [IO.File]::Open($Setup, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
    if (-not $Expected -or (Get-Sha256 $held) -ne $Expected) {
        throw 'the update package changed after it was verified'
    }
    $before = (Get-FileHash -LiteralPath $Executable -Algorithm SHA256).Hash
    if ($Installer -eq 'msi') {
        $parameters = @{
            FilePath = "$env:SystemRoot/System32/msiexec.exe"
            ArgumentList = "/i `"$Setup`" /qn /norestart INSTALLFOLDER=`"$directory`""
            Wait = $true
            PassThru = $true
        }
        $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { $parameters.Verb = 'RunAs' }
        $process = Start-Process @parameters
    } elseif ($Installer -eq 'zip') {
        Install-Zip $held $directory (Split-Path -Parent $Setup) (Split-Path -Leaf $Executable)
        $process = [pscustomobject]@{ ExitCode = 0 }
    } else {
        # NSIS requires /D to be last and unquoted; it consumes the remaining command line.
        $process = Start-Process -FilePath $Setup -ArgumentList "/S /D=$directory" -Wait -PassThru
    }
    if ($process.ExitCode -notin @(0, 1641, 3010)) { throw "installer failed with $($process.ExitCode)" }
    # Silent NSIS installers can report success without replacing a locked winc.exe, and either
    # installer can exit 1641/3010 when replacement is deferred until reboot. A same-version MSI
    # maintenance run exits 0 without touching files, so only fail exit-0 unchanged for NSIS.
    $after = (Get-FileHash -LiteralPath $Executable -Algorithm SHA256).Hash
    if ($after -eq $before) {
        if ($process.ExitCode -in @(1641, 3010)) {
            throw "installer requires a Windows restart (exit $($process.ExitCode))"
        }
        if ($Installer -ne 'msi') {
            throw 'the installer left the application unchanged'
        }
    }
    $held.Dispose()
    $held = $null
    if ($Log -and (Test-Path -LiteralPath $Log)) { Remove-Item -LiteralPath $Log -Force -ErrorAction SilentlyContinue }
    if ($Setup -and (Test-Path -LiteralPath $Setup)) { Remove-Item -LiteralPath $Setup -Force -ErrorAction SilentlyContinue }
    if ($Relaunch -eq '1') { Start-Process -FilePath $Executable -WorkingDirectory $directory }
    exit 0
} catch {
    if ($held) { $held.Dispose(); $held = $null }
    if ($Setup -and (Test-Path -LiteralPath $Setup)) { Remove-Item -LiteralPath $Setup -Force -ErrorAction SilentlyContinue }
    # Writing the log must not replace the error being reported: `$Setup` is empty when the
    # caller passed no environment variables, and `Split-Path -Parent $null` would throw here.
    if ($Log) {
        try {
            $summary = if ($_.Exception -and $_.Exception.Message) { $_.Exception.Message.Trim() } else { ($_ | Out-String).Trim() }
            $detail = $_ | Out-String
            "$summary`r`n$detail" | Set-Content -Path $Log -Encoding UTF8 -ErrorAction Stop
        }
        catch { Write-Error "could not write $Log" -ErrorAction Continue }
    }
    # The user asked for the application to come back: start the copy that is still installed.
    if ($Relaunch -eq '1' -and $Executable -and (Test-Path -LiteralPath $Executable)) {
        try { Start-Process -FilePath $Executable -WorkingDirectory (Split-Path -Parent $Executable) }
        catch { Write-Error 'could not restart the application' -ErrorAction Continue }
    }
    exit 1
}
