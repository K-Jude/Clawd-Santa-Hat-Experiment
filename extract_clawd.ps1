$path = 'C:\Users\lcj02\.local\bin\claude.exe'
Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

# Find the rendering code at ~129090885
$idx = $str.IndexOf('createElement(G,{color:"clawd_body"}," \u2590")')
Write-Host "Render code at: $idx"

# Get a big chunk - 8000 chars
$start = [Math]::Max(0, $idx - 2000)
$len = 12000
$raw = $bytes[$start..($start+$len)]
$c = -join ($raw | ForEach-Object { if ($_ -ge 32 -and $_ -lt 127) { [char]$_ } else { '.' } })
Write-Host "=== RENDERING CODE ==="
Write-Host $c
