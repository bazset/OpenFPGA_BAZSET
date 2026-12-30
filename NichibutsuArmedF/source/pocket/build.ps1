# build.ps1 [seed] : regenerate and compile from clean (Quartus 17.0). Log in fpga\build.log
param([int]$seed = 1)
$ErrorActionPreference = 'Stop'
$q = 'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe'
Set-Location $PSScriptRoot
python setup.py $seed
if ($LASTEXITCODE) { throw "setup.py failed" }
Set-Location "$PSScriptRoot\fpga"
foreach ($d in 'db','incremental_db','output_files') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
cmd /c "`"$q`" --flow compile ap_core > build.log 2>&1"
"exit $LASTEXITCODE seed $seed $(Get-Date -Format s)" | Add-Content "$PSScriptRoot\build_status.txt"
