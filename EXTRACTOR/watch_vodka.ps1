# Uploads the logs to GitHub every time the game (vodka.exe) has closed: vise.log, and the last session of the launcher's log.
# Start it with Start_Vodka_Watcher.bat in the same folder; that also stops a watcher that is still running. $RepoDir = your clone of the repo.
# --- CONFIGURATION ---
$LogFilePath      = "C:\GAMES\Grand Theft Auto VI\VODKA\vise.log"
$LauncherLogPath  = "$env:APPDATA\app.skuza.vodka\logs\launcher.log"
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
    $Text = [string]::Join("`n", $Lines) + "`n"
    foreach ($Name in @($env:USERNAME, $env:COMPUTERNAME)) {
        if ($Name -and $Name.Length -ge 3) {
            $Text = [regex]::Replace($Text, '(?<![A-Za-z0-9])' + [regex]::Escape($Name) + '(?![A-Za-z0-9])', 'USER', 'IgnoreCase')
        }
    }
    [System.IO.File]::WriteAllText($To, $Text, $Utf8)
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

        # 3. Commit and push only if something differs from what is on GitHub
        git diff --cached --quiet
        if ($LASTEXITCODE -eq 0) { return }
        $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        git commit -m "Update vise.log and launcher.log ($Timestamp)"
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
