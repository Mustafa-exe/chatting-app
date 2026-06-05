@echo off
echo ============================================
echo  ChatFlow - Fix Path Issue
echo ============================================
echo.
echo Your project path has spaces which causes build errors.
echo This script will help you move it to a path without spaces.
echo.
echo IMPORTANT: Close VS Code before running this!
echo.
pause
echo.
echo Moving project...
xcopy /E /I /H /Y "c:\Users\2must\Downloads\My chatting app\better_whatsapp" "c:\Users\2must\Downloads\better_whatsapp"
echo.
echo Done! Your project is now at:
echo c:\Users\2must\Downloads\better_whatsapp
echo.
echo Next steps:
echo 1. Open the NEW folder in VS Code
echo 2. Run: flutter clean
echo 3. Run: flutter pub get
echo 4. Run: flutter run
echo.
pause
