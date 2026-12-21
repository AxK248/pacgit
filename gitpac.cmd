@echo off

where bash >nul 2>&1
if %errorlevel% equ 0 (
	bash "gitpac" %*
	goto end
)

where sh >nul 2>&1
if %errorlevel% equ 0 (
	sh "gitpac" %*
	goto end
)

where msys2_shell.cmd >nul 2>&1
if %errorlevel% equ 0 (
	msys2_shell.cmd -defterm -here -no-start --full-path -ucrt64 "gitpac" %*
	goto end
)

echo "WARNING: not found a msys2 or bash/sh terminals"

:end
exit /b %errorlevel%
