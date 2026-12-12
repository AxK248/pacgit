@echo off
set "TARGET=%~1"

if "%TARGET%"=="" (
    echo Error: No path provided.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$item = Get-Item -LiteralPath $env:TARGET -ErrorAction SilentlyContinue;" ^
  "if (-not $item) { Write-Host 'Path not found'; exit 1 };" ^
  "$newPath = if ($item.PSIsContainer) { $item.FullName } else { $item.DirectoryName };" ^
  "$newPath = $newPath.TrimEnd('\');" ^
  "$current = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
  "$paths = if ($current) { $current -split ';' | Where-Object { $_ -ne '' } } else { @() };" ^
  "$normalized = $paths | ForEach-Object { $_.TrimEnd('\') };" ^
  "if ($normalized -notcontains $newPath) {" ^
  "  $updated = ($paths + $newPath) -join ';';" ^
  "  [Environment]::SetEnvironmentVariable('Path', $updated, 'User');" ^
  "  Write-Host ('PATH Added: ' + $newPath)" ^
  "} else {" ^
  "  Write-Host ('PATH added before: ' + $newPath)" ^
  "}"