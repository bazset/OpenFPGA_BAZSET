# build.ps1 <seed> : clean compile in fpga<seed>; result appended to build_status.txt
param([int]$seed = 1)
Set-Location $PSScriptRoot
python setup.py $seed
Set-Location "$PSScriptRoot\fpga$seed"
foreach ($d in 'db','incremental_db','output_files') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
cmd /c "C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe --flow compile ap_core > build.log 2>&1"
"exit $LASTEXITCODE seed $seed $(Get-Date -Format s)" | Add-Content "$PSScriptRoot\build_status.txt"
