# Ran Online EP11 - START SERVER in the correct order
# Order by NAME: Session -> Login -> Field -> Agent
# This script opens one server window at a time.
# You press the "Start" button inside that window, then this script
# waits and checks that the port is really LISTENING before continuing.

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $Root

Write-Host "================================================================"
Write-Host " Ran Online EP11 - Server starter"
Write-Host " Folder: $Root"
Write-Host " Order : Session(3000) -> Login(8123) -> Field(3004) -> Agent(3003)"
Write-Host "================================================================"
Write-Host ""

function Test-PortFast {
    param([int]$Port)
    $c = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    return ($null -ne $c)
}

function Wait-Port {
    param([int]$Port, [int]$Seconds, [string]$Name)
    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-PortFast -Port $Port) { return $true }
        Start-Sleep -Seconds 2
    }
    return $false
}

function Open-Server {
    param([string]$ExeName, [string]$DisplayName, [int]$Port)
    $exe = Join-Path $Root $ExeName
    Write-Host "----------------------------------------------------------------"
    if (-not (Test-Path -LiteralPath $exe)) {
        Write-Host "[FAIL] File not found: $ExeName"
        Write-Host "       Copy the exe files into this same folder ($Root) first."
        return $false
    }
    if (Test-PortFast -Port $Port) {
        Write-Host "[OK] Port $Port is already LISTENING - $DisplayName may already be running."
        Write-Host "     Skipping opening a second copy."
        return $true
    }
    Write-Host ">>> Opening $DisplayName  ($ExeName)"
    Start-Process -FilePath $exe -WorkingDirectory $Root
    Write-Host ""
    Write-Host "  NOW: go to the $DisplayName window and press its 'Start' button."
    Write-Host "  Wait until the button changes / log lines appear in that window."
    Read-Host "  After pressing Start, come back here and press ENTER"
    Write-Host -NoNewline "  Checking port $Port ..."
    if (Wait-Port -Port $Port -Seconds 60 -Name $DisplayName) {
        Write-Host " OK - port $Port is LISTENING."
        Write-Host ""
        return $true
    }
    Write-Host ""
    Write-Host "[FAIL] $DisplayName started but port $Port is NOT listening after 60 seconds."
    Write-Host "       Possible causes: old IP still in cfg, Session not running, firewall,"
    Write-Host "       SQL/ODBC problem, or the window shows a red error line."
    Write-Host "       Screenshot that window and run CHECK-BEFORE-START.bat, then send both."
    Write-Host ""
    return $false
}

# ---- Pre-checks ------------------------------------------------------------
Write-Host "[Check] Server exe files:"
foreach ($e in '[1]SvrSession.exe', '[4]SvrLogin.exe', '[2]SvrField.exe', '[3]SvrAgent.exe') {
    $p = Join-Path $Root $e
    if (Test-Path -LiteralPath $p) { Write-Host "  OK   $e" } else { Write-Host "  MISS $e" }
}
Write-Host ""
Write-Host "[Check] Old public IP (43.254.132.103) inside cfg folder:"
$cfgFolder = Join-Path $Root 'cfg'
if (Test-Path -LiteralPath $cfgFolder) {
    $hits = Get-ChildItem -LiteralPath $cfgFolder -Filter *.ini -File -ErrorAction SilentlyContinue |
        Select-String -Pattern '43\.254\.132\.103' -ErrorAction SilentlyContinue
    if ($hits) {
        Write-Host "  [WARNING] Old IP still found in:"
        $hits | ForEach-Object { Write-Host "    $($_.Path)" }
        Write-Host "  This pack's cfg folder must replace the folder at $Root\cfg first."
    } else {
        Write-Host "  OK - no old IP in cfg."
    }
} else {
    Write-Host "  [WARNING] cfg folder not found at $cfgFolder"
}
Write-Host ""
Write-Host "[Check] Ports already listening right now:"
foreach ($p in 3000, 8123, 3004, 3003) {
    if (Test-PortFast -Port $p) { Write-Host "  Port $p : LISTENING (already running)" } else { Write-Host "  Port $p : free" }
}
Write-Host ""
Read-Host "Press ENTER to start the sequence (Session first). Press Ctrl+C to cancel"

# ---- Open in order ---------------------------------------------------------
$ok = Open-Server -ExeName '[1]SvrSession.exe' -DisplayName 'SessionServer' -Port 3000
if (-not $ok) { Write-Host "Stopped at SessionServer. Fix Session first - do not continue."; Read-Host "Press ENTER to exit"; exit 1 }

$ok = Open-Server -ExeName '[4]SvrLogin.exe' -DisplayName 'LoginServer' -Port 8123
if (-not $ok) { Write-Host "Stopped at LoginServer. Fix Login first - do not continue."; Read-Host "Press ENTER to exit"; exit 1 }

$ok = Open-Server -ExeName '[2]SvrField.exe' -DisplayName 'FieldServer' -Port 3004
if (-not $ok) {
    Write-Host "Stopped at FieldServer."
    Write-Host "If the Field window says 'Session Server Connection Failed (10061)',"
    Write-Host "the SessionServer window/port 3000 was NOT really listening at that moment."
    Write-Host "Keep Session and Login open, close ONLY the frozen Field window with its X button,"
    Write-Host "then run CHECK-BEFORE-START.bat and screenshot the result."
    Read-Host "Press ENTER to exit"; exit 1
}

$ok = Open-Server -ExeName '[3]SvrAgent.exe' -DisplayName 'AgentServer' -Port 3003
if (-not $ok) { Write-Host "Stopped at AgentServer. Field is up, but Agent is not. Screenshot the Agent window."; Read-Host "Press ENTER to exit"; exit 1 }

Write-Host "================================================================"
Write-Host "[DONE] All 4 servers opened and all ports are LISTENING:"
foreach ($p in 3000, 8123, 3004, 3003) {
    if (Test-PortFast -Port $p) { Write-Host "  OK  port $p LISTENING" } else { Write-Host "  ??  port $p not detected" }
}
Write-Host ""
Write-Host "Next: test the game client. If the client cannot connect/login,"
Write-Host "run FIX-CLIENT-IP.bat inside the game client folder."
Write-Host "================================================================"
Read-Host "Press ENTER to exit (server windows stay open)"
