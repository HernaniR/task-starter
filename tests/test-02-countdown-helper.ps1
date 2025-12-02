# Unit test: validate the Get-CountdownState helper via the script's test-only mode
$ErrorActionPreference = 'Stop'

$script = Join-Path -Path $PSScriptRoot -ChildPath '..\src\task-starter.ps1' -Resolve

# Case 1: total 720, elapsed 0 -> Remaining 12:00, Percent 0
$json = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -PrintCountdownState -TotalSecondsForPrint 720 -ElapsedSecondsForPrint 0 | Out-String
$obj = $json | ConvertFrom-Json
if ($obj.Remaining -ne '12:00' -or $obj.Percent -ne 0 -or $obj.SecondsRemaining -ne 720) {
    Write-Host "[FAIL] case 1 unexpected: $json"
    exit 1
}

# Case 2: total 720, elapsed 60 -> Remaining 11:00, Percent approx 8
$json = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -PrintCountdownState -TotalSecondsForPrint 720 -ElapsedSecondsForPrint 60 | Out-String
$obj = $json | ConvertFrom-Json
if ($obj.Remaining -ne '11:00' -or $obj.Percent -lt 7 -or $obj.Percent -gt 9) {
    Write-Host "[FAIL] case 2 unexpected: $json"
    exit 2
}

# Case 3: total 0 -> Remaining 00:00, Percent 100
$json = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -PrintCountdownState -TotalSecondsForPrint 0 -ElapsedSecondsForPrint 0 | Out-String
$obj = $json | ConvertFrom-Json
if ($obj.Remaining -ne '00:00' -or $obj.Percent -ne 100 -or $obj.SecondsRemaining -ne 0) {
    Write-Host "[FAIL] case 3 unexpected: $json"
    exit 3
}

Write-Host "[PASS] test-02: countdown helper behaves as expected"
exit 0
