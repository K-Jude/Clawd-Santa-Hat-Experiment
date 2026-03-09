$path = 'C:\Users\lcj02\.local\bin\claude.exe'
Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

# Search for pixel art rendering patterns
$searches = @(
    'ClaWD',
    'CLAWD',
    'clawdPixels',
    'clawd_pixels',
    'clawdBody',
    'ClawdBody',
    'drawClawd',
    'renderClawd',
    'pixelArt',
    'PixelArt',
    'halfBlock',
    'pixel_art',
    'santaHat',
    'PIXEL',
    'doodle',
    'Doodle',
    '#d77757',
    'd77757',
    'rgb(215',
    '215,119,87'
)

foreach ($s in $searches) {
    $idx = $str.IndexOf($s)
    if ($idx -gt 0) {
        Write-Host "FOUND '$s' at $idx"
        $raw = $bytes[[Math]::Max(0,$idx-30)..($idx+200)]
        $c = -join ($raw | ForEach-Object { if ($_ -ge 32 -and $_ -lt 127) { [char]$_ } else { '.' } })
        Write-Host "  $c"
    }
}

# Also search for PNG header (89 50 4E 47)
Write-Host "`nSearching for PNG headers near clawd area..."
$clawd_idx = $str.IndexOf('clawd_body')
$search_start = [Math]::Max(0, $clawd_idx - 500000)
$search_end = [Math]::Min($bytes.Length - 4, $clawd_idx + 500000)
$png_found = 0
for ($i = $search_start; $i -lt $search_end; $i++) {
    if ($bytes[$i] -eq 0x89 -and $bytes[$i+1] -eq 0x50 -and $bytes[$i+2] -eq 0x4E -and $bytes[$i+3] -eq 0x47) {
        Write-Host "PNG header at: $i (delta from clawd_body: $($i - $clawd_idx))"
        $png_found++
        if ($png_found -ge 5) { break }
    }
}
if ($png_found -eq 0) { Write-Host "No PNG headers found near clawd area" }
