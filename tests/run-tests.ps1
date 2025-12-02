# Test runner: runs all test-*.ps1 files under this folder
$ErrorActionPreference = 'Stop'

$tests = Get-ChildItem -Path $PSScriptRoot -Filter 'test-*.ps1' | Sort-Object Name
if (-not $tests) { Write-Host 'No tests found.'; exit 0 }

$failures = @()
foreach ($t in $tests) {
    Write-Host "Running test: $($t.Name)..."
    $proc = Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',$t.FullName) -Wait -PassThru
    if ($proc.ExitCode -ne 0) {
        Write-Host " -> FAILED (exit code $($proc.ExitCode))" -ForegroundColor Red
        $failures += $t.Name
    } else {
        Write-Host " -> OK" -ForegroundColor Green
    }
}

if ($failures.Count -gt 0) {
    Write-Host "\nSome tests failed: $($failures -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host "\nAll tests passed." -ForegroundColor Green
exit 0
