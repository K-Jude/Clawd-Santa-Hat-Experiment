# Patch claude.exe to add Santa hat to Clawd character
$path = 'C:\Users\lcj02\.local\bin\claude.exe'
$backup = 'C:\Users\lcj02\.local\bin\claude.exe.santa_backup'

Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

# Find the exact render block for the main character (Mt$ function)
# We look for the H[1] sentinel block that builds row A (top row)
$searchStr = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"}," \u2590"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u259B\u2588\u2588\u2588\u259C"),Xq.createElement(G,{color:"clawd_body"},"\u258C")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

$idx = $str.IndexOf($searchStr)
Write-Host "Target block found at: $idx"
Write-Host "Original length: $($searchStr.Length)"

if ($idx -lt 0) {
    Write-Host "ERROR: Target block not found!"
    exit 1
}

# Verify exact match
$found = $str.Substring($idx, $searchStr.Length)
if ($found -ne $searchStr) {
    Write-Host "ERROR: Content mismatch!"
    exit 1
}
Write-Host "Exact match confirmed!"

# Build replacement - SAME length as original
# Santa hat design:
# Row A (top):    hat tip   - "\u2581\u2584\u2584\u2584\u2581" shape in lightcoral color
# Row 2 (middle): hat brim  - white/gray brim
# Row 3 (bottom): head+eyes - original head row

# Strategy: keep byte count identical by using same-length color names
# "clawd_body"       = 10 chars -> "lightcoral" = 10 chars (reddish)
# "clawd_background" = 16 chars -> "clawd_background" stays same
# Unicode escapes: each \uXXXX = 6 chars, swappable 1:1

# Row A: Change to hat tip (red/pointed)
# Original: " \u2590" + "\u259B\u2588\u2588\u2588\u259C" + "\u258C"
# New:      "\u2581\u2581" + "\u2581\u25B2\u2588\u25B2\u2581" + "\u2581\u2581"  <- hat shape, but need same element structure

# Let's think in terms of SAME structure, just different unicode chars and colors:
# Element 1: {color:"clawd_body"} " \u2590"          -> {color:"lightcoral"} "\u2581\u2584"    (2 chars, 2 unicode escapes)
# Element 2: {color:"clawd_body",bg:"clawd_background"} "\u259B\u2588\u2588\u2588\u259C"  -> same len
# Element 3: {color:"clawd_body"} "\u258C"           -> same

# color:"clawd_body" = 18 chars   -> color:"lightcoral" = 18 chars ✓
# " \u2590" (8 chars) -> "\u2581\u2584" (12 chars) ✗  -- different lengths!

# Wait - " \u2590" is 8 chars: space + \u2590
# "\u2581\u2584" is 12 chars: two 6-char escapes
# Different lengths! Need same.

# " \u2590" = 8 chars (space + backslash + u + 2 + 5 + 9 + 0)
# Let's keep as 8 chars: "\u2580 " (6+1+1 = 8) - upper half block + space
# "\u2580 " = 8 chars ✓

# Now the full replacement - same length as original:
$replaceStr = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"lightcoral"}," \u2584"),Xq.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2584\u2588\u25CF\u2588\u2584"),Xq.createElement(G,{color:"lightcoral"},"\u2584")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

Write-Host "Replacement length: $($replaceStr.Length)"

if ($searchStr.Length -ne $replaceStr.Length) {
    Write-Host "LENGTH MISMATCH: original=$($searchStr.Length), replacement=$($replaceStr.Length)"
    Write-Host "Difference: $($replaceStr.Length - $searchStr.Length)"
    Write-Host ""
    Write-Host "Need to adjust replacement to match original length..."
    exit 1
}

Write-Host "Lengths match! Proceeding with patch..."

# Backup first
Write-Host "Creating backup at $backup"
Copy-Item $path $backup

# Apply patch
$repBytes = [System.Text.Encoding]::Latin1.GetBytes($replaceStr)
for ($i = 0; $i -lt $repBytes.Length; $i++) {
    $bytes[$idx + $i] = $repBytes[$i]
}

Write-Host "Writing patched binary..."
[System.IO.File]::WriteAllBytes($path, $bytes)
Write-Host "DONE! Santa hat applied to Clawd!"
