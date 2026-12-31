$q = 'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe'
Set-Location $PSScriptRoot
python setup.py
if ($LASTEXITCODE) { 'SETUP FAILED' | Set-Content build_status.txt; exit 1 }
Set-Location fpga
foreach ($d in 'db','incremental_db','output_files') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
cmd /c "`"$q`" --flow compile ap_core > build.log 2>&1"
"exit $LASTEXITCODE $(Get-Date -Format s)" | Set-Content ..\build_status.txt
