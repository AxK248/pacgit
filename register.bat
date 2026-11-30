@echo off
set "NEW_PATH=%USERPROFILE%\.pacgit\repos\windows"
set "USER_PATH="

for /f "tokens=2*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul ^| find /i "Path"') do set "USER_PATH=%%B"

echo ";%USER_PATH%;" | find /i ";%NEW_PATH%;" >nul
if errorlevel 1 (
    if defined USER_PATH (
        setx PATH "%USER_PATH%;%NEW_PATH%"
    ) else (
        setx PATH "%NEW_PATH%"
    )
    echo PATH Added
) else (
    echo PATH added before.
)
