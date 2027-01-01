$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$tailwindScript = Join-Path $PSScriptRoot 'tailwind.ps1'
$watcher = Start-Process `
    -FilePath 'powershell.exe' `
    -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$tailwindScript`" --watch" `
    -NoNewWindow `
    -PassThru

$exitCode = 0
try {
    & go run .
    $exitCode = $LASTEXITCODE
}
finally {
    if (-not $watcher.HasExited) {
        & taskkill.exe /T /F /PID $watcher.Id | Out-Null
        if ($LASTEXITCODE -ne 0 -and -not $watcher.HasExited) {
            throw 'Could not stop the Tailwind watcher process tree.'
        }
        $watcher.WaitForExit()
    }
}

exit $exitCode
