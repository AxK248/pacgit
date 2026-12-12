@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$target = (Join-Path $env:USERPROFILE '.local\share\pacgit\repos\windows').TrimEnd('\');" ^
  "$current = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
  "if ($current) {" ^
  "  $paths = $current -split ';' | Where-Object { $_ -ne '' };" ^
  "  $filtered = $paths | Where-Object { $_.TrimEnd('\') -ine $target };" ^
  "  if ($filtered.Count -lt $paths.Count) {" ^
  "    [Environment]::SetEnvironmentVariable('Path', ($filtered -join ';'), 'User');" ^
  "    Write-Host 'PATH Removed'" ^
  "  } else {" ^
  "    Write-Host 'PATH not found.'" ^
  "  }" ^
  "} else {" ^
  "  Write-Host 'User PATH is empty.'" ^
  "}"
