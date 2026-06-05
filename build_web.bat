@echo off
echo ========================================
echo   ChatFlow - Building Web Version
echo ========================================
echo.
echo Building optimized web version...
echo This may take a few minutes.
echo.

flutter build web --release --web-renderer auto

echo.
echo ========================================
echo   Build Complete!
echo ========================================
echo.
echo Files are in: build\web\
echo.
echo Next steps:
echo 1. Deploy to Firebase: firebase deploy --only hosting
echo 2. Or copy build\web to your web server
echo.
pause
