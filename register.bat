@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$newPath = Join-Path $env:USERPROFILE '.local\share\pacgit\repos\windows';" ^
  "$current = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
  "$paths = if ($current) { $current -split ';' | Where-Object { $_ -ne '' } } else { @() };" ^
  "if ($paths -notcontains $newPath) {" ^
  "  $updated = ($paths + $newPath) -join ';';" ^
  "  [Environment]::SetEnvironmentVariable('Path', $updated, 'User');" ^
  "  Write-Host 'PATH Added'" ^
  "} else {" ^
  "  Write-Host 'PATH added before.'" ^
  "}"
