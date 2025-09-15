@echo off
REM Script untuk menjalankan aplikasi dengan environment yang berbeda

echo Available environments:
echo 1. Development (10.4.52.201:8000)
echo 2. Production (10.4.52.201:8000 - optimized)
echo 3. Local (localhost:8000)
echo 4. Default (.env)
echo.

set /p choice="Choose environment (1-4): "

if "%choice%"=="1" (
    echo Running with Development environment...
    flutter run --dart-define=ENV=development
) else if "%choice%"=="2" (
    echo Running with Production environment...
    flutter run --dart-define=ENV=production
) else if "%choice%"=="3" (
    echo Running with Local environment...
    flutter run --dart-define=ENV=local
) else if "%choice%"=="4" (
    echo Running with Default environment...
    flutter run
) else (
    echo Invalid choice. Running with default environment...
    flutter run
)

pause