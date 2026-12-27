# Ran Online EP11 - FIX CLIENT IP in text config files only
# Put/run this script INSIDE the game client folder.
# It searches only .ini / .txt / .xml / .cfg text files for the old public IP
# 43.254.132.103 and replaces it with 127.0.0.1.
# It NEVER edits .exe / .dll / .rcc / .pak binary files.
# Originals are backed up into _ipfix_backup_<date-time> first.

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $Root
$OldIp = '43.254.132.103'
$NewIp = '127.0.0.1'
$Exts = '.ini', '.txt', '.xml', '.cfg'

Write-Host "================================================================"
Write-Host " Ran EP11 - fix client IP (text config files only)"
Write-Host " Folder : $Root"
Write-Host " Change : $OldIp  ->  $NewIp"
Write-Host "================================================================"
Write-Host ""

$files = Get-ChildItem -LiteralPath $Root -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object {
        ($Exts -contains $_.Extension.ToLower()) -and
        ($_.FullName -notmatch '_ipfix_backup_')
    }

$hits = @()
foreach ($f in $files) {
    $m = Select-String -LiteralPath $f.FullName -Pattern ([regex]::Escape($OldIp)) -Quiet -ErrorAction SilentlyContinue
    if ($m) { $hits += $f }
}

if ($hits.Count -eq 0) {
    Write-Host "[OK] No old IP found in any $Exts text files under this folder."
    Write-Host "     If the client still cannot connect, its IP may be inside the launcher"
    Write-Host "     or a binary file - do NOT random-edit .exe/.rcc/.pak. Send a folder"
    Write-Host "     listing screenshot instead."
    Read-Host "Press ENTER to exit"
    exit 0
}

Write-Host "Found old IP in $($hits.Count) file(s):"
foreach ($f in $hits) {
    Write-Host "  $($f.FullName.Substring($Root.Length + 1))"
}
Write-Host ""
$ans = Read-Host "Type Y and press ENTER to backup + fix these files (anything else = cancel)"
if ($ans -ne 'Y') {
    Write-Host "Cancelled. Nothing changed."
    Read-Host "Press ENTER to exit"
    exit 0
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupRoot = Join-Path $Root "_ipfix_backup_$stamp"
$fixed = 0
foreach ($f in $hits) {
    $rel = $f.FullName.Substring($Root.Length + 1)
    $bak = Join-Path $backupRoot $rel
    $bakDir = Split-Path -Parent $bak
    if (-not (Test-Path -LiteralPath $bakDir)) { New-Item -ItemType Directory -Path $bakDir -Force | Out-Null }
    Copy-Item -LiteralPath $f.FullName -Destination $bak -Force
    $text = Get-Content -LiteralPath $f.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -ne $text) {
        $newText = $text.Replace($OldIp, $NewIp)
        Set-Content -LiteralPath $f.FullName -Value $newText -NoNewline -Encoding Default
        Write-Host "[FIXED] $rel  (backup: _ipfix_backup_$stamp\$rel)"
        $fixed++
    }
}
Write-Host ""
Write-Host "[DONE] Fixed $fixed file(s). Now try launching the game client again."
Read-Host "Press ENTER to exit"
