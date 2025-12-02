# Simple test: Run the script in RunOnce mode to write a single log line
$ErrorActionPreference = 'Stop'

$temp = Join-Path -Path $env:TEMP -ChildPath ([guid]::NewGuid().ToString())
New-Item -Path $temp -ItemType Directory -Force | Out-Null
New-Item -Path (Join-Path $temp 'src') -ItemType Directory -Force | Out-Null

$sourceScript = Join-Path -Path $PSScriptRoot -ChildPath '..\src\task-starter.ps1' -Resolve
$destScript = Join-Path -Path $temp -ChildPath 'src\task-starter.ps1'
Copy-Item -Path $sourceScript -Destination $destScript -Force

$taskName = 'TEST-01'
$type = 'N'
$action = 'Make unit test'

# Run the script in a new process to simulate normal execution
$psArgs = @(
	'-NoProfile',
	'-ExecutionPolicy',
	'Bypass',
	'-File', $destScript,
	'-RunOnce',
	'-TaskName', $taskName,
	'-Type', $type,
	'-Action', ('"{0}"' -f $action),
	'-SleepSeconds', '0'
)
$proc = Start-Process -FilePath 'powershell.exe' -ArgumentList $psArgs -Wait -PassThru -WindowStyle Hidden
if ($proc.ExitCode -ne 0) {
	Write-Host "[FAIL] script exited with code $($proc.ExitCode)"
	exit 1
}

$logFile = Join-Path -Path $temp -ChildPath 'data\log.txt'
if (-not (Test-Path $logFile)) {
	Write-Host "[FAIL] log file not found: $logFile"
	exit 2
}

$logContent = Get-Content -Path $logFile -Raw
if ($logContent -match [regex]::Escape($taskName) -and $logContent -match "\|\s*$type\s*\|" -and $logContent -match [regex]::Escape($action)) {
	Write-Host "[PASS] test-01: RunOnce wrote expected line to log"
	exit 0
} else {
	Write-Host "[FAIL] log content did not match expected.\n--- log ---\n$logContent\n--- end ---"
	exit 3
}

# Cleanup (best-effort)
# Remove-Item -Path $temp -Recurse -Force