# Revert to original Clawd (no hat)
$path = 'C:\Users\lcj02\.local\bin\claude.exe'
$old  = 'C:\Users\lcj02\.local\bin\claude.exe.original'

$proc = Get-Process -Name "claude" -ErrorAction SilentlyContinue
if ($proc) {
    Write-Host "WARNING: claude.exe is still running! Please close Claude Code first."
    exit 1
}

if (-not (Test-Path $old)) {
    Write-Host "ERROR: Original backup not found at $old"
    exit 1
}

Remove-Item $path -Force
Rename-Item $old $path -Force
Write-Host "Reverted to original Clawd (no Santa hat)."
