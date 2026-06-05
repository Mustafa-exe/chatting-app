# ChatFlow - Move Project Script
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " ChatFlow - Fix Path Issue" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

$sourcePath = "c:\Users\2must\Downloads\My chatting app\better_whatsapp"
$destPath = "c:\Users\2must\better_whatsapp"

Write-Host "This script will move your project to a path without spaces:" -ForegroundColor Yellow
Write-Host "FROM: $sourcePath" -ForegroundColor Red
Write-Host "TO:   $destPath" -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: Close VS Code before continuing!" -ForegroundColor Yellow
Write-Host ""
$continue = Read-Host "Continue? (y/n)"

if ($continue -ne "y") {
    Write-Host "Cancelled." -ForegroundColor Red
    exit
}

Write-Host ""
Write-Host "Moving project..." -ForegroundColor Cyan

try {
    # Create parent directory if it doesn't exist
    $destParent = Split-Path $destPath -Parent
    if (!(Test-Path $destParent)) {
        New-Item -ItemType Directory -Path $destParent -Force | Out-Null
    }

    # Copy the project
    Copy-Item -Path $sourcePath -Destination $destPath -Recurse -Force
    
    Write-Host ""
    Write-Host "✓ Project moved successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your project is now at:" -ForegroundColor Cyan
    Write-Host $destPath -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Open the NEW folder in VS Code:" -ForegroundColor White
    Write-Host "   code $destPath" -ForegroundColor Gray
    Write-Host "2. In VS Code terminal, run:" -ForegroundColor White
    Write-Host "   flutter clean" -ForegroundColor Gray
    Write-Host "   flutter pub get" -ForegroundColor Gray
    Write-Host "   flutter run" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Press any key to open VS Code in the new location..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    
    # Open VS Code
    code $destPath
}
catch {
    Write-Host ""
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Manual alternative:" -ForegroundColor Yellow
    Write-Host "1. Close VS Code" -ForegroundColor White
    Write-Host "2. Manually copy the folder to: $destPath" -ForegroundColor White
    Write-Host "3. Open the new folder in VS Code" -ForegroundColor White
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
