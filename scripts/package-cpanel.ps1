# Builds the Next.js app and packages it for GoDaddy cPanel "Setup Node.js App".
# Usage (from the project root):  npm run package:cpanel
# Output: deploy\eezyhealth-cpanel.zip  -> upload & extract into the cPanel app root, startup file: server.js
#
# NOTE: NEXT_PUBLIC_* values are baked in at build time, so .env must hold PRODUCTION values before running this.
# .env is NOT included in the zip; set FIREBASE_CLIENT_EMAIL / FIREBASE_PRIVATE_KEY etc. in cPanel's Environment variables.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$standalone = Join-Path $root '.next\standalone'
$deployDir  = Join-Path $root 'deploy'
$zipPath    = Join-Path $deployDir 'eezyhealth-cpanel.zip'

if (-not $env:SKIP_BUILD) {
    Write-Host '==> Building (npm run build)...'
    npm run build
    if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
}

if (-not (Test-Path (Join-Path $standalone 'server.js'))) {
    throw ".next\standalone\server.js not found. Is output: 'standalone' set in next.config.ts?"
}

Write-Host '==> Copying static assets and public/ into the standalone bundle...'
$staticDest = Join-Path $standalone '.next\static'
if (Test-Path $staticDest) { Remove-Item -Recurse -Force $staticDest }
Copy-Item -Recurse (Join-Path $root '.next\static') $staticDest

$publicDest = Join-Path $standalone 'public'
if (Test-Path $publicDest) { Remove-Item -Recurse -Force $publicDest }
Copy-Item -Recurse (Join-Path $root 'public') $publicDest

Write-Host '==> Creating zip (excluding .env files)...'
New-Item -ItemType Directory -Force $deployDir | Out-Null
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }

# Use tar (bsdtar, built into Windows 10+) so dot-folders like .next are kept and .env can be excluded.
tar -a -c -f $zipPath -C $standalone --exclude '.env' --exclude '.env.*' .
if ($LASTEXITCODE -ne 0) { throw 'Zipping failed.' }

$sizeMb = [math]::Round((Get-Item $zipPath).Length / 1MB, 1)
Write-Host ""
Write-Host "Done: $zipPath ($sizeMb MB)"
Write-Host 'Next: cPanel > File Manager > upload & extract into your app folder, then Setup Node.js App > Restart.'
