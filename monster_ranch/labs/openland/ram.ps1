# powershell -File labs/openland/ram.ps1: private memory of this lab's own Studio in MB
$id = Get-Content "$PSScriptRoot\..\..\build\labs\openland_studio.pid"
$p = Get-Process -Id $id
"{0} MB private, {1} MB in use, {2:N1} s of processor" -f [int]($p.PrivateMemorySize64/1MB), [int]($p.WorkingSet64/1MB), $p.CPU
