@echo off

where bash >nul 2>&1
if %errorlevel% equ 0 (
	bash "%~dp0pacgit" %*
	goto end
)

where sh >nul 2>&1
if %errorlevel% equ 0 (
	sh "%~dp0pacgit" %*
	goto end
)

where msys2_shell.cmd >nul 2>&1
if %errorlevel% equ 0 (
	msys2_shell.cmd -defterm -here -no-start --full-path -ucrt64 "%~dp0pacgit" %*
	goto end
)

echo "WARNING: not found a msys2 or bash/sh terminals"

:end
exit /b %errorlevel%
