param(
    [string]$ToolDirectory = "",
    [switch]$Quick,
    [switch]$Wave,
    [string]$InputFile = "",
    [string]$ExpectedFile = ""
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $projectRoot
try {
    if ($ToolDirectory) {
        $compiler = Join-Path $ToolDirectory 'iverilog.exe'
        $runtime = Join-Path $ToolDirectory 'vvp.exe'
    } else {
        $compiler = (Get-Command iverilog -ErrorAction Stop).Source
        $runtime = (Get-Command vvp -ErrorAction Stop).Source
    }
    if (!(Test-Path -LiteralPath $compiler) -or !(Test-Path -LiteralPath $runtime)) {
        throw 'iverilog/vvp not found. Set -ToolDirectory to the directory containing both executables.'
    }
    if ([bool]$InputFile -ne [bool]$ExpectedFile) { throw 'Provide both -InputFile and -ExpectedFile.' }
    New-Item -ItemType Directory -Force -Path build | Out-Null
    $sources = @(Get-Content RTL/files.f | Where-Object { $_.Trim() })
    foreach ($top in @('tb_viterbi_units','tb_viterbi_top')) {
        $binary = "build/$top.vvp"
        $compileLog = @(& $compiler -g2005 -Wall -I Testbench -s $top -o $binary @sources "Testbench/$top.v" 2>&1)
        $compileLog | Set-Content -Encoding utf8 "build/$top.compile.log"
        $compileLog | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $top" }
        $simArgs = @($binary)
        if ($top -eq 'tb_viterbi_top') {
            if ($Quick) { $simArgs += '+QUICK' }
            if ($Wave) { $simArgs += '+VCD' }
            if ($InputFile) {
                $simArgs += "+INPUT_FILE=$InputFile"
                $simArgs += "+EXPECTED_FILE=$ExpectedFile"
            }
        }
        $simulationLog = @(& $runtime @simArgs 2>&1)
        $exitCode = $LASTEXITCODE
        $simulationLog | Set-Content -Encoding utf8 "build/$top.sim.log"
        $simulationLog | ForEach-Object { Write-Host $_ }
        # Plain Verilog $finish need not return a failing process status.
        $logText = $simulationLog -join "`n"
        if ($exitCode -ne 0 -or $logText -match 'FAIL:' -or $logText -notmatch "PASS: $top") {
            throw "Simulation failed or did not finish: $top"
        }
    }
} finally { Pop-Location }
