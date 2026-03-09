$path = 'C:\Users\lcj02\.local\bin\claude.exe'
Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)
Write-Host "Loaded. Size: $($bytes.Length) bytes"

# Search for Clawd-related patterns
$patterns = @(
    'mascot',
    'clawd',
    'Clawd',
    '136 128',
    '136,128',
    'width="136"',
    'e07855',
    'ff5722',
    'E07855',
    'FF5722',
    'animateTransform'
)

foreach ($p in $patterns) {
    $idx = $str.IndexOf($p)
    if ($idx -gt 0) {
        Write-Host "FOUND '$p' at $idx"
        $raw = $bytes[[Math]::Max(0,$idx-20)..($idx+100)]
        $clean = -join ($raw | ForEach-Object { if ($_ -ge 32 -and $_ -lt 127) { [char]$_ } else { '.' } })
        Write-Host "  Context: $clean"
    } else {
        Write-Host "  NOT found: '$p'"
    }
}
