@echo off
set "NEW_PATH=%USERPROFILE%\.pacgit\repos\windows"

echo %PATH% | find /i "%NEW_PATH%" >nul
if errorlevel 1 (
    setx PATH "%PATH%;%NEW_PATH%"
    echo PATH Added
) else (
    echo PATH added before.
)
