# build.ps1 : regenerate and compile from clean (Quartus 17.0.2). Log in fpga\build.log
$q = 'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe'
Set-Location $PSScriptRoot
python setup.py
Set-Location "$PSScriptRoot\fpga"
foreach ($d in 'db','incremental_db','output_files') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
cmd /c "`"$q`" --flow compile ap_core > build.log 2>&1"
"exit $LASTEXITCODE $(Get-Date -Format s)" | Set-Content "$PSScriptRoot\build_status.txt"
