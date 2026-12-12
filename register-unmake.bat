@echo off
set "TARGET=%~1"

if "%TARGET%"=="" (
    echo Error: No path provided.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$item = Get-Item -LiteralPath $env:TARGET -ErrorAction SilentlyContinue;" ^
  "$targetPath = if ($item) { if ($item.PSIsContainer) { $item.FullName } else { $item.DirectoryName } } else { $env:TARGET };" ^
  "$targetPath = $targetPath.TrimEnd('\');" ^
  "$current = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
  "$paths = if ($current) { $current -split ';' | Where-Object { $_ -ne '' } } else { @() };" ^
  "$newPaths = $paths | Where-Object { $_.TrimEnd('\') -ne $targetPath };" ^
  "if ($newPaths.Count -lt $paths.Count) {" ^
  "  $updated = $newPaths -join ';';" ^
  "  [Environment]::SetEnvironmentVariable('Path', $updated, 'User');" ^
  "  Write-Host ('PATH Removed: ' + $targetPath)" ^
  "} else {" ^
  "  Write-Host ('PATH not found: ' + $targetPath)" ^
  "}"
