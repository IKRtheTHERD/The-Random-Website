# God's Eye View - one-shot installer for Windows (PowerShell).
#
#   powershell -ExecutionPolicy Bypass -File setup.ps1
#   powershell -ExecutionPolicy Bypass -File setup.ps1 -ParentDir C:\projects
#
# Installs Node 24 via winget if your Node is too old, clones the repo,
# installs dependencies, and creates .env. Safe to re-run.

param(
    [string]$ParentDir = $PWD.Path
)

$ErrorActionPreference = 'Stop'

$RepoUrl   = 'https://github.com/bilawalsidhu/gods-eye-view.git'
$TargetDir = Join-Path $ParentDir 'gods-eye-view'

function Write-Info { param($m) Write-Host "==> $m" -ForegroundColor Cyan }
function Write-Ok   { param($m) Write-Host " ok $m"   -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  ! $m"   -ForegroundColor Yellow }
function Write-Bold { param($m) Write-Host $m -ForegroundColor White }

Write-Bold "God's Eye View - setup"
Write-Host ''

# ---------------------------------------------------------------- prereqs ---
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Warn 'git is not installed. Installing via winget...'
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    Write-Warn 'git installed. Close and reopen PowerShell, then re-run this script.'
    exit 1
}

# ------------------------------------------------------------------- node ---
# The project requires Node >=24.14.0 <25, or >=26 <27.
function Test-NodeOk {
    $node = Get-Command node -ErrorAction SilentlyContinue
    if (-not $node) { return $false }
    $v = (& node -v) -replace '^v', ''
    $parts = $v.Split('.')
    $major = [int]$parts[0]
    $minor = [int]$parts[1]
    return (($major -eq 24 -and $minor -ge 14) -or $major -eq 26)
}

if (Test-NodeOk) {
    Write-Ok "Node $(node -v) meets the requirement."
} else {
    if (Get-Command node -ErrorAction SilentlyContinue) {
        Write-Warn "Node $(node -v) is not supported (need 24.14+ or 26.x)."
    } else {
        Write-Warn 'Node is not installed.'
    }

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "winget is unavailable. Install Node 24 LTS manually from https://nodejs.org/ then re-run."
    }

    Write-Info 'Installing Node 24 via winget...'
    winget install --id OpenJS.NodeJS -e --version 24 --source winget `
        --accept-package-agreements --accept-source-agreements

    # winget updates PATH for new shells only.
    $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path','User')

    if (-not (Test-NodeOk)) {
        Write-Warn 'Node installed, but this shell still sees the old version.'
        Write-Warn 'Close and reopen PowerShell, then re-run this script.'
        exit 1
    }
    Write-Ok "Node $(node -v) installed."
}

# ------------------------------------------------------------------ clone ---
if (Test-Path (Join-Path $TargetDir '.git')) {
    Write-Info "Repo already present at $TargetDir - pulling latest..."
    try { git -C $TargetDir pull --ff-only } catch { Write-Warn 'Pull skipped (local changes?). Continuing.' }
} else {
    Write-Info "Cloning into $TargetDir..."
    New-Item -ItemType Directory -Force -Path $ParentDir | Out-Null
    git clone $RepoUrl $TargetDir
}
Set-Location $TargetDir

# --------------------------------------------------------------- install ---
Write-Info 'Installing dependencies (this takes a minute)...'
npm install
if ($LASTEXITCODE -ne 0) { throw 'npm install failed.' }
Write-Ok 'Dependencies installed.'

# ------------------------------------------------------------------- env ---
if (Test-Path '.env') {
    Write-Ok '.env already exists - leaving it alone.'
} else {
    Copy-Item '.env.example' '.env'
    Write-Ok 'Created .env from .env.example'
}

if (Select-String -Path '.env' -Pattern '^GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here' -Quiet) {
    Write-Host ''
    Write-Bold 'Google Maps API key'
    Write-Host 'This is the one key the app needs - it buys the photorealistic 3D globe.'
    Write-Host "Get one at https://console.cloud.google.com/  (enable 'Map Tiles API')."
    Write-Host 'Press Enter to skip and paste it into .env yourself later.'
    $key = Read-Host 'Paste your key'
    if ($key) {
        (Get-Content '.env') -replace '^GOOGLE_MAPS_API_KEY=.*', "GOOGLE_MAPS_API_KEY=$key" |
            Set-Content '.env'
        Write-Ok 'Key written to .env'
    } else {
        Write-Warn 'Skipped. Edit .env and set GOOGLE_MAPS_API_KEY before the globe will load.'
    }
}

# ----------------------------------------------------------------- finish ---
Write-Host ''
Write-Bold 'Done. Start it with:'
Write-Host ''
Write-Host "  cd `"$TargetDir`""
Write-Host '  npm run dev -- --host localhost --port 4173'
Write-Host ''
Write-Host 'Then open http://localhost:4173'
Write-Host ''
Write-Host 'Optional keys (all in .env, all free unless noted):'
Write-Host '  OPENAI_API_KEY    voice control + AI HUD summary (metered)'
Write-Host '  CESIUM_ION_TOKEN  extra imagery + world terrain'
Write-Host '  FIRMS_MAP_KEY     live wildfire detections (NASA, free)'
Write-Host '  TOMTOM_API_KEY    real traffic instead of the simulation (free tier)'
Write-Host '  AISSTREAM_API_KEY live ship positions (free)'
