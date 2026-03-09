# Patch the backup file, then swap
$path = 'C:\Users\lcj02\.local\bin\claude.exe'
$backup = 'C:\Users\lcj02\.local\bin\claude.exe.santa_backup'
$patched = 'C:\Users\lcj02\.local\bin\claude.exe.santa_patched'

Write-Host "Reading backup..."
$bytes = [System.IO.File]::ReadAllBytes($backup)
$str = [System.Text.Encoding]::Latin1.GetString($bytes)

$searchStr = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"}," \u2590"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u259B\u2588\u2588\u2588\u259C"),Xq.createElement(G,{color:"clawd_body"},"\u258C")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

# Also patch the second copy in O7M function
$searchStr2 = 'if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=WL.createElement(G,null,WL.createElement(G,{color:"clawd_body"}," \u2590"),WL.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u259B\u2588\u2588\u2588\u259C"),WL.createElement(G,{color:"clawd_body"},"\u258C")),H[2]=$;else $=H[2];let f;if(H[3]===Symbol.for("react.memo_cache_sentinel"))f=WL.createElement(p,{flexDirection:"column"},$,WL.createElement(G,null,WL.createElement(G,{color:"clawd_body"},"\u259D\u259C"),WL.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),WL.createElement(G,{color:"clawd_body"},"\u259B\u2598")),WL.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

# Santa hat replacement - same length (735)
# Row 1 (A): hat rows using lightcoral (same length as clawd_body)
# \u2584 = lower half block (hat brim effect)
# \u25CF = filled circle (pompom!)
$replaceStr = 'if(H[1]===Symbol.for("react.memo_cache_sentinel"))A=Xq.createElement(G,null,Xq.createElement(G,{color:"lightcoral"}," \u2584"),Xq.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2584\u2588\u25CF\u2588\u2584"),Xq.createElement(G,{color:"lightcoral"},"\u2584")),H[1]=A;else A=H[1];let $;if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=Xq.createElement(p,{flexDirection:"column"},A,Xq.createElement(G,null,Xq.createElement(G,{color:"clawd_body"},"\u259D\u259C"),Xq.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),Xq.createElement(G,{color:"clawd_body"},"\u259B\u2598")),Xq.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

# Second copy replacement (WL instead of Xq)
$replaceStr2 = 'if(H[2]===Symbol.for("react.memo_cache_sentinel"))$=WL.createElement(G,null,WL.createElement(G,{color:"lightcoral"}," \u2584"),WL.createElement(G,{color:"lightcoral",backgroundColor:"clawd_background"},"\u2584\u2588\u25CF\u2588\u2584"),WL.createElement(G,{color:"lightcoral"},"\u2584")),H[2]=$;else $=H[2];let f;if(H[3]===Symbol.for("react.memo_cache_sentinel"))f=WL.createElement(p,{flexDirection:"column"},$,WL.createElement(G,null,WL.createElement(G,{color:"clawd_body"},"\u259D\u259C"),WL.createElement(G,{color:"clawd_body",backgroundColor:"clawd_background"},"\u2588\u2588\u2588\u2588\u2588"),WL.createElement(G,{color:"clawd_body"},"\u259B\u2598")),WL.createElement(G,{color:"clawd_body"},"  ","\u2598\u2598 \u259D\u259D","  "))'

Write-Host "Len check 1: $($searchStr.Length) vs $($replaceStr.Length)"
Write-Host "Len check 2: $($searchStr2.Length) vs $($replaceStr2.Length)"

if ($searchStr.Length -ne $replaceStr.Length) {
    Write-Host "MISMATCH 1! diff=$($replaceStr.Length - $searchStr.Length)"
    exit 1
}

# Patch first occurrence
$idx1 = $str.IndexOf($searchStr)
Write-Host "Block 1 at: $idx1"
if ($idx1 -lt 0) { Write-Host "Block 1 not found!"; exit 1 }

$repBytes1 = [System.Text.Encoding]::Latin1.GetBytes($replaceStr)
for ($i = 0; $i -lt $repBytes1.Length; $i++) {
    $bytes[$idx1 + $i] = $repBytes1[$i]
}
Write-Host "Block 1 patched OK"

# Search and patch second occurrence (WL version)
$str2 = [System.Text.Encoding]::Latin1.GetString($bytes)
$idx2 = $str2.IndexOf($searchStr2)
Write-Host "Block 2 at: $idx2"
if ($idx2 -gt 0) {
    if ($searchStr2.Length -ne $replaceStr2.Length) {
        Write-Host "MISMATCH 2! diff=$($replaceStr2.Length - $searchStr2.Length) - skipping"
    } else {
        $repBytes2 = [System.Text.Encoding]::Latin1.GetBytes($replaceStr2)
        for ($i = 0; $i -lt $repBytes2.Length; $i++) {
            $bytes[$idx2 + $i] = $repBytes2[$i]
        }
        Write-Host "Block 2 patched OK"
    }
}

# Write patched binary
Write-Host "Writing patched binary to $patched ..."
[System.IO.File]::WriteAllBytes($patched, $bytes)
Write-Host "SUCCESS! Patched binary saved."
Write-Host ""
Write-Host "Next: close Claude Code, then run apply_santa.ps1 to swap files."
