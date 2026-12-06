
$repo = $PSScriptRoot
$git = (Get-Command git).Source

$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $repo
$watcher.IncludeSubdirectories = $true
$watcher.NotifyFilter = [System.IO.NotifyFilters]'LastWrite, FileName'
$watcher.EnableRaisingEvents = $true

Write-Host "BaKo7lib Auto-Git is running..." -ForegroundColor Green
Write-Host "Watching for saved changes..." -ForegroundColor Cyan

$action = {
    Start-Sleep -Milliseconds 1500

    Set-Location $using:repo

    & git add -A
    & git diff --cached --quiet

    if ($LASTEXITCODE -ne 0) {
        & git commit -m "Automatic update"
        if ($LASTEXITCODE -eq 0) {
            & git push
        }
    }
}

Register-ObjectEvent $watcher Changed -Action $action | Out-Null
Register-ObjectEvent $watcher Created -Action $action | Out-Null
Register-ObjectEvent $watcher Deleted -Action $action | Out-Null
Register-ObjectEvent $watcher Renamed -Action $action | Out-Null

while ($true) {
    Wait-Event -Timeout 1 | Out-Null
}
