# Swap in the Santa hat patched binary
$path    = 'C:\Users\lcj02\.local\bin\claude.exe'
$patched = 'C:\Users\lcj02\.local\bin\claude.exe.santa_patched'
$old     = 'C:\Users\lcj02\.local\bin\claude.exe.original'

if (-not (Test-Path $patched)) {
    Write-Host "ERROR: Patched file not found. Run patch_clawd2.ps1 first."
    exit 1
}

# Make sure Claude Code is not running
$proc = Get-Process -Name "claude" -ErrorAction SilentlyContinue
if ($proc) {
    Write-Host "WARNING: claude.exe is still running! Please close Claude Code first."
    exit 1
}

Write-Host "Renaming original -> claude.exe.original"
Rename-Item $path $old -Force

Write-Host "Placing patched binary as claude.exe"
Rename-Item $patched $path -Force

Write-Host ""
Write-Host "Done! Start Claude Code to see the Santa hat."
Write-Host "To revert: run revert_santa.ps1"
