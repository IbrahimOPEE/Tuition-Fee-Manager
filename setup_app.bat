@echo off
echo ========================================
echo Tuition Manager - App Setup Script
echo ========================================
echo.

echo Step 1: Getting Flutter packages...
call flutter pub get
if %errorlevel% neq 0 (
    echo Error: Failed to get packages
    pause
    exit /b 1
)
echo.

echo Step 2: Generating app icons from icon.png...
call flutter pub run flutter_launcher_icons
if %errorlevel% neq 0 (
    echo Error: Failed to generate icons
    pause
    exit /b 1
)
echo.

echo Step 3: Cleaning build...
call flutter clean
echo.

echo Step 4: Getting packages again...
call flutter pub get
echo.

echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Next steps:
echo 1. Run: flutter run
echo 2. The app will now show as "Tuition Manager"
echo 3. The new icon will appear on your device
echo 4. Check Settings to see the credit text
echo.
pause
