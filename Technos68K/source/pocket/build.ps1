# build.ps1 [tk] [wwf] : regenerate and compile bitstreams from clean (Quartus 17.0.2). Logs in fpga_*\build.log
param([string[]]$which = @('tk','wwf'))
$ErrorActionPreference = 'Stop'
$q = 'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_sh.exe'
Set-Location $PSScriptRoot
foreach ($w in $which) {
    python setup.py $w
    if ($LASTEXITCODE) { throw "setup.py $w failed" }
    Set-Location "$PSScriptRoot\fpga_$w"
    foreach ($d in 'db','incremental_db','output_files') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
    cmd /c "`"$q`" --flow compile ap_core > build.log 2>&1"
    "$w exit $LASTEXITCODE $(Get-Date -Format s)" | Add-Content "$PSScriptRoot\build_status.txt"
    Set-Location $PSScriptRoot
}
'ALL DONE' | Add-Content "$PSScriptRoot\build_status.txt"
