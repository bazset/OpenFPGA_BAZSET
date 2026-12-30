# build.ps1 <project dir> : full compile, log beside it
param([string]$prj)
Set-Location (Join-Path $PSScriptRoot $prj)
& 'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe' --flow compile ap_core *> build.log
"done $LASTEXITCODE" | Out-File -Encoding ascii done.txt
