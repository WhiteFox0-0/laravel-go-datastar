$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    throw "Unsupported Tailwind CLI architecture: $env:PROCESSOR_ARCHITECTURE"
}

$version = 'v4.3.5'
$asset = 'tailwindcss-windows-x64.exe'
$checksum = '2803583268c53f4713e89943e211081fddb186c0a4a7d07b5c342c6ae853ec95'
$cache = Join-Path $root 'storage/framework/tailwindcss'
$binary = Join-Path $cache $asset

if (-not (Test-Path -LiteralPath $binary -PathType Leaf)) {
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    $download = "$binary.tmp.$PID"

    try {
        Invoke-WebRequest `
            -UseBasicParsing `
            -Uri "https://github.com/tailwindlabs/tailwindcss/releases/download/$version/$asset" `
            -OutFile $download

        $actual = (Get-FileHash -LiteralPath $download -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $checksum) {
            throw "Tailwind CLI checksum mismatch for $asset"
        }

        Move-Item -LiteralPath $download -Destination $binary -Force
    }
    finally {
        Remove-Item -LiteralPath $download -Force -ErrorAction SilentlyContinue
    }
}

& $binary --input resources/css/app.css --output public/app.css @args
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
