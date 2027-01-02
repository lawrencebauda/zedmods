# Uploads the logs to GitHub every time the game (vodka.exe) has closed: vise.log, the last session of the launcher's log, and which ZED MOD is installed.
# Start it with Start_Vodka_Watcher.bat in the same folder; that also stops a watcher that is still running. $RepoDir = your clone of the repo.
# --- CONFIGURATION ---
$LogFilePath      = "C:\GAMES\Grand Theft Auto VI\VODKA\vise.log"
$LauncherLogPath  = "$env:APPDATA\app.skuza.vodka\logs\launcher.log"
$CrashDir         = "$env:APPDATA\app.skuza.vodka\data\7952987A"
$ScriptsDir       = "C:\GAMES\Grand Theft Auto VI\VODKA\scripts"
$RepoDir          = "C:\VodkaLogs"
# The launcher's log holds every start of the game and grows without end. Only the last start is uploaded, at most this many lines of it.
$LauncherMaxLines = 6000
# ---------------------

# Prevent duplicate watcher instances from running simultaneously
$MutexName = "Global\VodkaLogWatcherMutex"
$CreatedNew = $false
$Mutex = New-Object System.Threading.Mutex($true, $MutexName, [ref]$CreatedNew)
if (-not $CreatedNew) {
    exit
}

# The last session of launcher.log. Read while the launcher still has the file open. The repo is public: the Windows user name and the PC's name are taken out.
function Copy-LauncherLog([string]$From, [string]$To) {
    $Utf8 = New-Object System.Text.UTF8Encoding($false)
    $Lines = New-Object System.Collections.Generic.List[string]
    $Stream = New-Object System.IO.FileStream($From, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]"ReadWrite, Delete")
    try {
        $Reader = New-Object System.IO.StreamReader($Stream, $Utf8)
        while ($null -ne ($Line = $Reader.ReadLine())) {
            # "[launcher] Play <sign> C:\...\vodka.exe" = the game was started: forget what was before
            if ($Line -match '^\[launcher\] Play \S+ [A-Za-z]:\\') { $Lines.Clear() }
            $Lines.Add($Line)
        }
    }
    finally {
        $Stream.Dispose()
    }
    if ($Lines.Count -gt $LauncherMaxLines) {
        # the start and the end matter most
        $Cut = $Lines.Count - $LauncherMaxLines
        $Lines.RemoveRange(300, $Cut)
        $Lines.Insert(300, "... $Cut lines left out by watch_vodka.ps1 ...")
    }
    Write-Clean $To ([string]::Join("`n", $Lines) + "`n")
}

# Writes a text file without the Windows user name and the PC's name in it
function Write-Clean([string]$To, [string]$Text) {
    $Utf8 = New-Object System.Text.UTF8Encoding($false)
    foreach ($Name in @($env:USERNAME, $env:COMPUTERNAME)) {
        if ($Name -and $Name.Length -ge 3) {
            $Text = [regex]::Replace($Text, '(?<![A-Za-z0-9])' + [regex]::Escape($Name) + '(?![A-Za-z0-9])', 'USER', 'IgnoreCase')
        }
    }
    [System.IO.File]::WriteAllText($To, $Text, $Utf8)
}

# What the game itself wrote about its last crash: the end of crashes.log and the newest *.crash.log, both text. The big memory dumps (.dmp) are never uploaded.
function Copy-CrashLogs([string]$From, [string]$ToDir) {
    if (-not (Test-Path $From)) { return }
    $All = Join-Path $From "crashes.log"
    if (Test-Path $All) {
        Write-Clean (Join-Path $ToDir "crashes.log") ([string]::Join("`n", @(Get-Content -Path $All -Tail 400 -ErrorAction Stop)) + "`n")
    }
    $One = Get-ChildItem -Path $From -Filter "*.crash.log" -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Length -lt 2MB } | Sort-Object LastWriteTime | Select-Object -Last 1
    if ($One) {
        Write-Clean (Join-Path $ToDir "last_crash.log") ([string]::Join("`n", @(Get-Content -Path $One.FullName -ErrorAction Stop)) + "`n")
    }
}

# installed.txt: which ZED MOD is in the game, so that nobody has to guess it from the log (the player version writes none).
# The testing version has ZED_Logs.luau or ZED_Debug.luau and says its build in ZED_DLC.luau; a BUILD.txt beside it is a leftover of a player version.
function Write-Installed([string]$Scripts, [string]$To) {
    $Out = New-Object System.Collections.Generic.List[string]
    $Core = Join-Path $Scripts "lib\ZED_Core"
    $Main = Join-Path $Scripts "ZED_DLC.luau"
    $Txt  = Join-Path $Scripts "ZED_Licenses\BUILD.txt"
    $Build = "unknown"
    if (-not (Test-Path $Main)) { $Out.Add("version: none, ZED MOD is not installed") }
    else {
        $Testing = (Test-Path (Join-Path $Core "ZED_Logs.luau")) -or (Test-Path (Join-Path $Core "ZED_Debug.luau"))
        if ($Testing) {
            $Found = [regex]::Match([System.IO.File]::ReadAllText($Main), "BUILD (\d[\d.\-]*):")
            if ($Found.Success) { $Build = $Found.Groups[1].Value }
            $Out.Add("version: DEVELOPMENT (testing)")
        }
        else {
            if (Test-Path $Txt) { $Found = [regex]::Match([System.IO.File]::ReadAllText($Txt), "build (\S+)"); if ($Found.Success) { $Build = $Found.Groups[1].Value } }
            $Out.Add("version: INSTALL_RELEASES (player)")
        }
        $Out.Add("build: $Build")
        if (Test-Path $Txt) { $Out.Add("BUILD.txt says: " + [System.IO.File]::ReadAllText($Txt).Trim()) } else { $Out.Add("BUILD.txt: not there") }
        $Out.Add("put there with the installer: " + $(if (Test-Path (Join-Path (Split-Path -Parent $Scripts) "ZED_Uninstall.exe")) { "yes" } else { "no" }))
        $Out.Add("")
        $Out.Add("files, with the start of their SHA-256:")
        $Files = @(Get-Item $Main) + @(Get-ChildItem -Path $Core -Filter "*.luau" -File -ErrorAction SilentlyContinue | Sort-Object Name)
        foreach ($File in $Files) { $Out.Add((Get-FileHash -Path $File.FullName -Algorithm SHA256).Hash.Substring(0, 12).ToLower() + "  " + $File.Name) }
    }
    Write-Clean $To ([string]::Join("`n", $Out) + "`n")
}

function Send-Logs {
    Set-Location $RepoDir
    # up to three times: somebody else may push in the same moment
    for ($Try = 1; $Try -le 3; $Try++) {
        # 1. Sync cleanly with GitHub BEFORE copying the new logs (prevents merge conflicts)
        git fetch origin
        git reset --hard origin/main

        # 2. Copy the latest logs into the synced repo; if one of them fails the other one still goes
        if (Test-Path $LogFilePath) {
            try { Copy-Item -Path $LogFilePath -Destination (Join-Path $RepoDir "vise.log") -Force -ErrorAction Stop; git add vise.log } catch { Write-Host "vise.log: $_" }
        }
        if (Test-Path $LauncherLogPath) {
            try { Copy-LauncherLog $LauncherLogPath (Join-Path $RepoDir "launcher.log"); git add launcher.log } catch { Write-Host "launcher.log: $_" }
        }
        try { Write-Installed $ScriptsDir (Join-Path $RepoDir "installed.txt"); git add installed.txt } catch { Write-Host "installed.txt: $_" }
        try {
            Copy-CrashLogs $CrashDir $RepoDir
            foreach ($File in @("crashes.log", "last_crash.log")) { if (Test-Path (Join-Path $RepoDir $File)) { git add $File } }
        } catch { Write-Host "crash logs: $_" }

        # 3. Commit and push only if something differs from what is on GitHub
        git diff --cached --quiet
        if ($LASTEXITCODE -eq 0) { return }
        $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        git commit -m "Update logs ($Timestamp)"
        git push origin HEAD:main
        if ($LASTEXITCODE -eq 0) { return }
        Start-Sleep -Seconds 5
    }
}

$WasRunning = $false

while ($true) {
    $IsRunning = [bool](Get-Process -Name "vodka" -ErrorAction SilentlyContinue)

    if ($IsRunning -and -not $WasRunning) {
        # vodka.exe just started
        $WasRunning = $true
    }
    elseif (-not $IsRunning -and $WasRunning) {
        # vodka.exe just closed (regardless of vodka-launcher state)
        $WasRunning = $false

        # Pause: vise.log must be free, and after a crash the launcher still writes its report
        Start-Sleep -Seconds 6

        try { Send-Logs } catch { Write-Host "upload: $_" }
    }

    Start-Sleep -Seconds 2
}
