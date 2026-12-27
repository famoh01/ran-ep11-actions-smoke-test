# Ran Online EP11 - CHECK-BEFORE-START
# Writes everything to CHECK-RESULT.txt and opens it in Notepad.
# Send that file (or a screenshot of it) back when a server fails to start.

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $Root
$OutFile = Join-Path $Root 'CHECK-RESULT.txt'
Start-Transcript -Path $OutFile -Force | Out-Null

Write-Host "================ Ran EP11 CHECK-BEFORE-START ================"
Write-Host "Date/Folder: $(Get-Date) / $Root"
Write-Host ""

Write-Host "----- 1) Server exe + dll files -----"
foreach ($e in '[1]SvrSession.exe', '[2]SvrField.exe', '[3]SvrAgent.exe', '[4]SvrLogin.exe', 'BugTrap.dll') {
    $p = Join-Path $Root $e
    if (Test-Path -LiteralPath $p) {
        $len = (Get-Item -LiteralPath $p).Length
        Write-Host "[OK]   $e  ($len bytes)"
    } else {
        Write-Host "[MISS] $e  <-- missing in this folder"
    }
}
Write-Host ""

Write-Host "----- 2) Game data folder -----"
$rcc = Join-Path $Root 'data\glogicalserver\glogicalserver.rcc'
if (Test-Path -LiteralPath $rcc) { Write-Host "[OK]   data\glogicalserver\glogicalserver.rcc found" }
else { Write-Host "[MISS] data\glogicalserver\glogicalserver.rcc NOT found (Field server needs the data folder)" }
Write-Host ""

Write-Host "----- 3) CFG files: old IP + key lines -----"
$cfgFolder = Join-Path $Root 'cfg'
if (Test-Path -LiteralPath $cfgFolder) {
    foreach ($ini in '[1]SvrSession.ini', '[2]SvrField.ini', '[3]SvrAgent.ini', '[4]SvrLogin.ini') {
        $p = Join-Path $cfgFolder $ini
        Write-Host ""
        Write-Host "--- cfg\$ini ---"
        if (Test-Path -LiteralPath $p) {
            $content = Get-Content -LiteralPath $p -Raw -ErrorAction SilentlyContinue
            if ($content -match '43\.254\.132\.103') {
                Write-Host "[FAIL] Old public IP 43.254.132.103 still in this file!"
            } else {
                Write-Host "[OK] No old public IP."
            }
            Get-Content -LiteralPath $p -ErrorAction SilentlyContinue |
                Select-String -Pattern 'server_name|server_ip|server_service_port|session_server|agent_server|field_server|_odbc_name|_odbc_database' |
                ForEach-Object { Write-Host ("  " + $_.Line.Trim()) }
        } else {
            Write-Host "[MISS] cfg\$ini not found"
        }
    }
    Write-Host ""
    Write-Host "----- Agent name consistency (Field -> Agent) -----"
    $fieldIni = Join-Path $cfgFolder '[2]SvrField.ini'
    $agentIni = Join-Path $cfgFolder '[3]SvrAgent.ini'
    if ((Test-Path -LiteralPath $fieldIni) -and (Test-Path -LiteralPath $agentIni)) {
        $fieldContent = Get-Content -LiteralPath $fieldIni -Raw
        $agentContent = Get-Content -LiteralPath $agentIni -Raw
        $agentNameInField = $null; $agentOwnName = $null
        if ($fieldContent -match '(?m)^agent_server\s+(\S+)') { $agentNameInField = $Matches[1] }
        if ($agentContent -match '(?m)^server_name\s+(\S+)') { $agentOwnName = $Matches[1] }
        Write-Host "Field ini agent_server name : $agentNameInField"
        Write-Host "Agent ini server_name       : $agentOwnName"
        if ($agentNameInField -and $agentOwnName -and ($agentNameInField -ne $agentOwnName)) {
            Write-Host "[WARNING] Names do NOT match. In this pack v2 they were made equal."
            Write-Host "          On your PC, either re-copy cfg from pack v2, or edit Field ini line to:"
            Write-Host "          agent_server $agentOwnName 127.0.0.1"
        } else {
            Write-Host "[OK] Agent names match."
        }
    }
} else {
    Write-Host "[MISS] cfg folder not found at $cfgFolder"
}
Write-Host ""

Write-Host "----- 4) 32-bit ODBC DSNs (System DSN) -----"
foreach ($dsn in 'RanUser', 'RanGame1', 'RanLog', 'RanShop') {
    $key = "HKLM:\SOFTWARE\WOW6432Node\ODBC\ODBC.INI\$dsn"
    if (Test-Path $key) { Write-Host "[OK]   32-bit DSN exists: $dsn" }
    else { Write-Host "[MISS] 32-bit DSN missing: $dsn   (open C:\Windows\SysWOW64\odbcad32.exe as Administrator)" }
}
Write-Host ""

Write-Host "----- 5) SQL Server service -----"
$svc = Get-Service -Name 'MSSQL$SQLEXPRESS' -ErrorAction SilentlyContinue
if ($svc) { Write-Host "[OK] MSSQL`$SQLEXPRESS status: $($svc.Status)" }
else { Write-Host "[MISS] Service MSSQL`$SQLEXPRESS not found - check the SQL instance name in SSMS." }
Write-Host ""

Write-Host "----- 6) Server ports right now -----"
foreach ($pair in @(@{n='Session';p=3000}, @{n='Login';p=8123}, @{n='Field';p=3004}, @{n='Agent';p=3003})) {
    $c = Get-NetTCPConnection -LocalPort $pair.p -State Listen -ErrorAction SilentlyContinue
    if ($c) { Write-Host "[LISTENING] $($pair.n) port $($pair.p)  PID $($c[0].OwningProcess)" }
    else { Write-Host "[free]      $($pair.n) port $($pair.p)  (not running yet)" }
}
Write-Host ""
Write-Host "----- 7) netstat raw (3000/3003/3004/8123) -----"
(netstat -ano | Select-String -Pattern ':3000\s|:3003\s|:3004\s|:8123\s') | ForEach-Object { Write-Host $_.Line }
Write-Host ""
Write-Host "===== END CHECK - send CHECK-RESULT.txt back if something failed ====="

Stop-Transcript | Out-Null
Start-Process notepad.exe -ArgumentList $OutFile
