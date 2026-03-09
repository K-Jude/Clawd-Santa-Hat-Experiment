# Fix Santa hat patch - v2
# Problem: \u25CF (filled circle) is double-width in some terminals
# Fix: Use \u2580 (upper half block) throughout for a clean hat stripe

$path = 'C:\Users\lcj02\.local\bin\claude.exe'
Write-Host "Reading binary..."
$bytes = [System.IO.File]::ReadAllBytes($path)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

# Current (broken) patched string - has \u25CF double-width issue
$old1 = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"lightcoral"}," \u2584"),Xq.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2584\u2588\u25CF\u2588\u2584"),Xq.createElement(G,{color:"lightcoral"},"\u2584")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

# New: Row A = all upper-half-blocks (\u2580 = ▀) in lightcoral
# This creates a clean RED STRIPE across the top = hat brim/top
# Same total length: 735 chars
$new1 = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"lightcoral"}," \u2580"),Xq.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2580\u2580\u2580\u2580\u2580"),Xq.createElement(G,{color:"lightcoral"},"\u2580")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

# Second occurrence (WL version)
$old2 = 'if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=WL.createElement(G,null,WL.createElement(G,{color:"lightcoral"}," \u2584"),WL.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2584\u2588\u25CF\u2588\u2584"),WL.createElement(G,{color:"lightcoral"},"\u2584")),H[2]=$;else $=H[2];let f;if(H[3]===Symbol.for("react.memo_cache_sentinel"))f=WL.createElement(p,{flexDirection:"column"},$,WL.createElement(G,null,WL.createElement(G,{color:"clawd_body"},"\u259D\u259C"),WL.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),WL.createElement(G,{color:"clawd_body"},"\u259B\u2598")),WL.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

$new2 = 'if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=WL.createElement(G,null,WL.createElement(G,{color:"lightcoral"}," \u2580"),WL.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2580\u2580\u2580\u2580\u2580"),WL.createElement(G,{color:"lightcoral"},"\u2580")),H[2]=$;else $=H[2];let f;if(H[3]===Symbol.for("react.memo_cache_sentinel"))f=WL.createElement(p,{flexDirection:"column"},$,WL.createElement(G,null,WL.createElement(G,{color:"clawd_body"},"\u259D\u259C"),WL.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),WL.createElement(G,{color:"clawd_body"},"\u259B\u2598")),WL.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

Write-Host "Len check 1: $($old1.Length) vs $($new1.Length)"
Write-Host "Len check 2: $($old2.Length) vs $($new2.Length)"

if ($old1.Length -ne $new1.Length) { Write-Host "MISMATCH 1! diff=$($new1.Length - $old1.Length)"; exit 1 }
if ($old2.Length -ne $new2.Length) { Write-Host "MISMATCH 2! diff=$($new2.Length - $old2.Length)"; exit 1 }

# Patch block 1
$idx1 = $str.IndexOf($old1)
Write-Host "Block 1 at: $idx1"
if ($idx1 -lt 0) { Write-Host "Block 1 not found!"; exit 1 }
$rep1 = [System.Text.Encoding]::Latin1.GetBytes($new1)
for ($i = 0; $i -lt $rep1.Length; $i++) { $bytes[$idx1 + $i] = $rep1[$i] }
Write-Host "Block 1 patched"

# Reload string for second search
$str = [System.Text.Encoding]::Latin1.GetString($bytes)
$idx2 = $str.IndexOf($old2)
Write-Host "Block 2 at: $idx2"
if ($idx2 -gt 0) {
    $rep2 = [System.Text.Encoding]::Latin1.GetBytes($new2)
    for ($i = 0; $i -lt $rep2.Length; $i++) { $bytes[$idx2 + $i] = $rep2[$i] }
    Write-Host "Block 2 patched"
}

# Write directly to claude.exe (it's not running now)
Write-Host "Writing patched binary..."
[System.IO.File]::WriteAllBytes($path, $bytes)
Write-Host ""
Write-Host "Done! v2 patch applied."
Write-Host "Hat visual: ▀▀▀▀▀▀▀ (lightcoral stripe) on top of orange Clawd"
Write-Host "Restart Claude Code to see the hat!"
