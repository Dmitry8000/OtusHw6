# PowerShell script for running Postman tests
param(
    [string]$BaseUrl = "http://arch.homework"
)

Write-Host "Running Postman tests for Homework API" -ForegroundColor Cyan
Write-Host "BaseUrl: $BaseUrl" -ForegroundColor Yellow
Write-Host ""

# Check if newman is available
if (-not (Get-Command newman -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: newman not found. Install it with: npm install -g newman" -ForegroundColor Red
    exit 1
}

Write-Host "SUCCESS: newman found" -ForegroundColor Green

# Check if files exist
$collectionFile = "postman\Homework-API-Tests.postman_collection.json"
$environmentFile = "postman\Homework-API-Environment.postman_environment.json"

if (-not (Test-Path $collectionFile)) {
    Write-Host "ERROR: Collection file not found: $collectionFile" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $environmentFile)) {
    Write-Host "ERROR: Environment file not found: $environmentFile" -ForegroundColor Red
    exit 1
}

Write-Host "SUCCESS: Test files found" -ForegroundColor Green

# Update baseUrl in environment file
try {
    $envContent = Get-Content $environmentFile -Raw | ConvertFrom-Json
    $baseUrlVar = $envContent.values | Where-Object { $_.key -eq "baseUrl" }
    if ($baseUrlVar) {
        $baseUrlVar.value = $BaseUrl
        $envContent | ConvertTo-Json -Depth 10 | Set-Content $environmentFile
        Write-Host "SUCCESS: BaseUrl updated to: $BaseUrl" -ForegroundColor Green
    }
}
catch {
    Write-Host "WARNING: Could not update environment file: $_" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Starting tests..." -ForegroundColor Cyan
Write-Host ""

# Run newman
try {
    $newmanArgs = @(
        "run", $collectionFile,
        "-e", $environmentFile,
        "--reporters", "cli",
        "--reporter-json-export", "test-results.json"
    )
    
    & newman @newmanArgs
    
    $exitCode = $LASTEXITCODE
    
    Write-Host ""
    Write-Host "Test Results:" -ForegroundColor Cyan
    
    if ($exitCode -eq 0) {
        Write-Host "SUCCESS: All tests passed!" -ForegroundColor Green
    } else {
        Write-Host "FAILED: Some tests failed (exit code: $exitCode)" -ForegroundColor Red
    }
    
    if (Test-Path "test-results.json") {
        Write-Host "Results saved to: test-results.json" -ForegroundColor Green
        
        # Show statistics
        try {
            $results = Get-Content "test-results.json" -Raw | ConvertFrom-Json
            $stats = $results.run.stats
            Write-Host ""
            Write-Host "Statistics:" -ForegroundColor Cyan
            Write-Host "  Total requests: $($stats.requests.total)"
            Write-Host "  Successful: $($stats.requests.total - $stats.requests.failed)"
            Write-Host "  Failed: $($stats.requests.failed)"
            Write-Host "  Total tests: $($stats.tests.total)"
            Write-Host "  Successful tests: $($stats.tests.total - $stats.tests.failed)"
            Write-Host "  Failed tests: $($stats.tests.failed)"
        }
        catch {
            Write-Host "WARNING: Could not read statistics" -ForegroundColor Yellow
        }
    }
    
    exit $exitCode
}
catch {
    Write-Host "ERROR: Failed to run newman: $_" -ForegroundColor Red
    exit 1
}