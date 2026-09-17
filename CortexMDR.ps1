

$scriptVer = "1.0"
$cortexForlders = @(
        'Program Files\Palo Alto Networks',
        'Program Files (x86)\Palo Alto Networks',
        'ProgramData\Cyvera'
)

$esc = [char]27
$processName = "cyserver"

function Show-Header {
    Clear-Host
    Write-Host "============================================================"
    Write-Host ""
    Write-Host "    Cortex MDR $scriptVer"
    Write-Host "      A script to remove Cortex XDR without pass or token"
    Write-Host "        by STY1001"
    Write-Host ""
    Write-Host "============================================================"
    Write-Host ""
}

Show-Header

$currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal($currentIdentity)
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host ("{0}[5;33mThis script must be run as Administrator !{0}[0m" -f $esc)
    return
}

if ((Get-Process -Name $processName -ErrorAction SilentlyContinue)) {
    Write-Host ("{0}[5;31mCortex XDR is running. Run this script with an offline install or SafeMode.{0}[0m" -f $esc)
    return
}

Write-Host ("{0}[5;32mCortex XDR is not running. Nice !{0}[0m" -f $esc)
$ready = Read-Host ("Are you ready to scan and continue? Type {0}[3;5;90mY{0}[0m to proceed" -f $esc)
if ($ready -cne 'Y' -and $ready -cne 'y') {
    Write-Host ("{0}[5;31mOperation cancelled by user.{0}[0m" -f $esc)
    return
}

Write-Host ("{0}[5;36mScanning system for available fixed drives...{0}[0m" -f $esc)

$drives = @(Get-PSDrive -PSProvider FileSystem | Where-Object {
    $_.Root -match '^[A-Za-z]:\\$' -and (Test-Path $_.Root)
})

if (-not $drives) {
    Write-Host ("{0}[5;31mNo usable drives were found !{0}[0m" -f $esc)
    return
}

Write-Host ("{0}[32mFound $($drives.Count) drive(s): $($drives.Name -join ', '){0}[0m" -f $esc)

$candidates = New-Object System.Collections.Generic.List[string]

$driveIndex = 0
foreach ($drive in $drives) {
    $driveIndex++
    $driveRoot = $drive.Root

    Write-Progress -Activity "Scanning drives" `
        -Status "Drive $driveIndex of $($drives.Count): $driveRoot" `
        -PercentComplete (($driveIndex / $drives.Count) * 100)

    Write-Host ("{0}[36mScanning drive $driveRoot for target folders...{0}[0m" -f $esc)

    foreach ($relativePath in $cortexForlders) {
        $absolutePath = Join-Path -Path $driveRoot -ChildPath $relativePath

        if (Test-Path -LiteralPath $absolutePath -PathType Container) {
            Write-Host ("  {0}[1;32mMATCH FOUND: $absolutePath{0}[0m" -f $esc)
            $candidates.Add($absolutePath)
        }
        else {
            Write-Host ("  {0}[2;37mNot present:  $absolutePath{0}[0m" -f $esc)
        }
    }
}

Write-Progress -Activity "Scanning drives" -Completed

Show-Header
Write-Host ("{0}[5;32mScan complete !{0}[0m" -f $esc)

if ($candidates.Count -eq 0) {
    Write-Host ("{0}[5;33mNothing to delete. Exiting.{0}[0m" -f $esc)
    return
}

Write-Host ("{0}[5;33mThe following folders will be removed:{0}[0m" -f $esc)
$candidates | ForEach-Object { Write-Host ("  {0}[5;31m- $_{0}[0m" -f $esc) }
Write-Host ""

$confirmation = Read-Host ("Type {0}[3;5;90mY{0}[0m to confirm the deletion" -f $esc)
if ($confirmation -cne 'Y' -and $confirmation -cne 'y') {
    Write-Host ("{0}[5;33mDeletion cancelled by user.{0}[0m" -f $esc)
    return
}

$total = $candidates.Count
$done = 0
$success = 0
$failed = 0
$failedItems = New-Object System.Collections.Generic.List[object]

foreach ($path in $candidates) {
    $done++
    Write-Progress -Activity "Deleting folders" `
        -Status "$done of $total : $path" `
        -PercentComplete (($done / $total) * 100)

    try {
        takeown.exe /F $path /R /D Y | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Could not take ownership of the folder."
        }

        $permission = "{0}:(OI)(CI)F" -f $currentIdentity.Name
        icacls.exe $path /grant $permission /T /C | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Could not grant the current administrator full control."
        }

        Remove-Item -LiteralPath $path -Recurse -ErrorAction Stop
        Write-Host ("{0}[32mDeleted: $path{0}[0m" -f $esc)
        $success++
    }
    catch {
        Write-Host ("{0}[31mFailed to delete: $path -- $($_.Exception.Message){0}[0m" -f $esc)
        $failed++
        $failedItems.Add([PSCustomObject]@{
                Path  = $path
                Error = $_.Exception.Message
            })
    }
}

Write-Progress -Activity "Deleting folders" -Completed

Show-Header
if ($failed -eq 0) {
    Write-Host ("{0}[3;5;32m    Cleanup finished successfully. Deleted: $success{0}[0m" -f $esc)
}
else {
    Write-Host ("{0}[3;5;31m    Cleanup finished with $failed failure(s). Deleted: $success{0}[0m" -f $esc)
    Write-Host ""
    Write-Host "Failed paths:"
    foreach ($failedItem in $failedItems) {
        Write-Host ("{0}[31m- $($failedItem.Path){0}[0m" -f $esc)
        Write-Host ("  Error: $($failedItem.Error)")
    }
}
