# ============================================
# FRAUD DETECTION SYSTEM - AUTOMATIC SETUP
# ============================================
# This script will set up and run everything automatically
# Just double-click this file or run: .\START_PROJECT.ps1
# ============================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FRAUD DETECTION SYSTEM SETUP" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Function to check if command exists
function Test-Command {
    param($Command)
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

# Step 1: Check Node.js
Write-Host "[1/6] Checking Node.js..." -ForegroundColor Yellow
if (Test-Command "node") {
    $nodeVersion = node --version
    Write-Host "  ✓ Node.js found: $nodeVersion" -ForegroundColor Green
} else {
    Write-Host "  ✗ Node.js not found!" -ForegroundColor Red
    Write-Host "  Please install Node.js from: https://nodejs.org/" -ForegroundColor Yellow
    Write-Host "  Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Step 2: Check npm
Write-Host "[2/6] Checking npm..." -ForegroundColor Yellow
if (Test-Command "npm") {
    $npmVersion = npm --version
    Write-Host "  ✓ npm found: $npmVersion" -ForegroundColor Green
} else {
    Write-Host "  ✗ npm not found!" -ForegroundColor Red
    Write-Host "  npm should come with Node.js. Please reinstall Node.js." -ForegroundColor Yellow
    Write-Host "  Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Step 3: Check Docker
Write-Host "[3/6] Checking Docker..." -ForegroundColor Yellow
if (Test-Command "docker") {
    Write-Host "  ✓ Docker found" -ForegroundColor Green
    
    # Check if Docker is running
    try {
        $null = docker ps 2>&1
        Write-Host "  ✓ Docker is running" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠ Docker is installed but not running" -ForegroundColor Yellow
        Write-Host "  Please start Docker Desktop and try again." -ForegroundColor Yellow
        Write-Host "  Press any key to exit..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        exit 1
    }
} else {
    Write-Host "  ✗ Docker not found!" -ForegroundColor Red
    Write-Host "  Please install Docker Desktop from: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    Write-Host "  After installing, start Docker Desktop and run this script again." -ForegroundColor Yellow
    Write-Host "  Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Step 4: Install npm dependencies
Write-Host "[4/6] Installing npm dependencies..." -ForegroundColor Yellow
$serverPath = Join-Path $PSScriptRoot "server"
if (Test-Path $serverPath) {
    Push-Location $serverPath
    Write-Host "  Installing packages (this may take a minute)..." -ForegroundColor Gray
    npm install 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ Dependencies installed successfully" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Failed to install dependencies" -ForegroundColor Red
        Write-Host "  Press any key to exit..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        Pop-Location
        exit 1
    }
    Pop-Location
} else {
    Write-Host "  ✗ Server folder not found!" -ForegroundColor Red
    Write-Host "  Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Step 5: Start Docker containers (MongoDB, Kafka)
Write-Host "[5/6] Starting MongoDB and Kafka..." -ForegroundColor Yellow
Push-Location $PSScriptRoot
Write-Host "  Starting Docker containers (this may take 30-60 seconds)..." -ForegroundColor Gray
docker-compose up -d 2>&1 | Out-Null
Start-Sleep -Seconds 5

# Check if MongoDB is running
$mongoRunning = $false
for ($i = 0; $i -lt 10; $i++) {
    try {
        $result = Test-NetConnection -ComputerName localhost -Port 27017 -InformationLevel Quiet -WarningAction SilentlyContinue
        if ($result) {
            $mongoRunning = $true
            break
        }
    } catch {}
    Start-Sleep -Seconds 2
}

if ($mongoRunning) {
    Write-Host "  ✓ MongoDB is running" -ForegroundColor Green
} else {
    Write-Host "  ⚠ MongoDB is starting (may take a bit longer)..." -ForegroundColor Yellow
    Write-Host "  The server will retry connecting automatically." -ForegroundColor Gray
}
Pop-Location

# Step 6: Start the server
Write-Host "[6/6] Starting the server..." -ForegroundColor Yellow
Write-Host "  Starting Node.js server..." -ForegroundColor Gray

# Check if server is already running
try {
    $healthCheck = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    Write-Host "  ⚠ Server is already running on port 3000" -ForegroundColor Yellow
    Write-Host "  Using existing server..." -ForegroundColor Gray
} catch {
    # Server not running, start it
    Push-Location $serverPath
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "Write-Host '=== FRAUD DETECTION SERVER ===' -ForegroundColor Cyan; Write-Host ''; node index.js" -WindowStyle Normal
    Start-Sleep -Seconds 3
    Pop-Location
    Write-Host "  ✓ Server started in new window" -ForegroundColor Green
}

# Wait for server to be ready
Write-Host "  Waiting for server to be ready..." -ForegroundColor Gray
$serverReady = $false
for ($i = 0; $i -lt 15; $i++) {
    try {
        $healthCheck = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
        $serverReady = $true
        break
    } catch {
        Start-Sleep -Seconds 1
    }
}

if ($serverReady) {
    $healthData = $healthCheck.Content | ConvertFrom-Json
    Write-Host "  ✓ Server is running!" -ForegroundColor Green
    if ($healthData.database -eq "connected") {
        Write-Host "  ✓ Connected to MongoDB!" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ MongoDB connection pending (will connect automatically)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠ Server is starting (may take a bit longer)..." -ForegroundColor Yellow
}

# Open dashboard
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  SETUP COMPLETE!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Opening dashboard in browser..." -ForegroundColor Cyan
$dashboardPath = Join-Path $PSScriptRoot "frontend\index.html"
if (Test-Path $dashboardPath) {
    Start-Process $dashboardPath
    Write-Host "  ✓ Dashboard opened!" -ForegroundColor Green
} else {
    Write-Host "  ⚠ Dashboard file not found at: $dashboardPath" -ForegroundColor Yellow
    Write-Host "  Please open frontend/index.html manually" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SYSTEM STATUS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Server URL: http://localhost:3000" -ForegroundColor White
Write-Host "Dashboard: frontend/index.html (opened in browser)" -ForegroundColor White
Write-Host ""
Write-Host "To test the system:" -ForegroundColor Yellow
Write-Host "  1. Open Postman or use PowerShell" -ForegroundColor White
Write-Host "  2. Send POST request to: http://localhost:3000/transaction" -ForegroundColor White
Write-Host "  3. Body (JSON): {`"account`":`"12345`", `"amount`":15000, `"location`":`"Mumbai`"}" -ForegroundColor Gray
Write-Host "  4. Refresh the dashboard to see alerts" -ForegroundColor White
Write-Host ""
Write-Host "For detailed instructions, see:" -ForegroundColor Yellow
Write-Host "  - HOW_TO_USE_POSTMAN.md" -ForegroundColor White
Write-Host "  - HOW_TO_SEND_TRANSACTIONS.md" -ForegroundColor White
Write-Host "  - QUICK_START.md" -ForegroundColor White
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Press any key to exit this window..." -ForegroundColor Yellow
Write-Host "  (The server will keep running)" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Green
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

