$path = 'C:\Users\lcj02\.local\bin\claude.exe'
Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

# Find clawd context - get more surrounding code
$idx = $str.IndexOf('clawd_body')
Write-Host "clawd_body at: $idx"

# Show 2000 chars around it
$start = [Math]::Max(0, $idx - 500)
$raw = $bytes[$start..($idx+2000)]
$clean = -join ($raw | ForEach-Object { if ($_ -ge 32 -and $_ -lt 127) { [char]$_ } else { '.' } })
Write-Host $clean

Write-Host ""
Write-Host "=== Searching for more clawd references ==="
$search = $idx + 10
for ($i = 0; $i -lt 5; $i++) {
    $next = $str.IndexOf('clawd', $search)
    if ($next -lt 0) { break }
    Write-Host "clawd at $next"
    $raw2 = $bytes[[Math]::Max(0,$next-10)..($next+150)]
    $c = -join ($raw2 | ForEach-Object { if ($_ -ge 32 -and $_ -lt 127) { [char]$_ } else { '.' } })
    Write-Host "  $c"
    $search = $next + 5
}
