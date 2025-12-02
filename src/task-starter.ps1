# TASK STARTER - src/task-starter.ps1
# Minimal CLI for starting tasks (PowerShell 5+)

# Simple parameter surface so the script can be exercised non-interactively during tests.
param(
    [switch]$RunOnce,
    [string]$TaskName,
    [string]$Type,
    [string]$Action,
    [int]$SleepSeconds = 720,
    [switch]$ShowCountdown,
    [switch]$PrintCountdownState,
    [int]$TotalSecondsForPrint = 0,
    [int]$ElapsedSecondsForPrint = 0
)

# Resolve script and project paths (works when running file from PS)
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
if (-not $scriptDir) { $scriptDir = Get-Location }
$repoRoot = Split-Path -Parent $scriptDir
$dataDir = Join-Path $repoRoot 'data'
$logFile = Join-Path $dataDir 'log.txt'

# Ensure data directory and log file exist
if (-not (Test-Path -Path $dataDir)) { New-Item -Path $dataDir -ItemType Directory -Force | Out-Null }
if (-not (Test-Path -Path $logFile)) { New-Item -Path $logFile -ItemType File -Force | Out-Null }

function Write-Log {
    param(
        [string]$TaskName,
        [string]$Type,
        [string]$Action
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "$timestamp | $TaskName | $Type | $Action"
    Add-Content -Path $logFile -Value $line
}

# Returns a hashtable with Remaining (MM:SS), Percent and SecondsRemaining
function Get-CountdownState {
    param(
        [int]$TotalSeconds,
        [int]$ElapsedSeconds
    )
    if ($TotalSeconds -le 0) {
        return @{ Remaining = '00:00'; Percent = 100; SecondsRemaining = 0 }
    }
    $remaining = [int]([math]::Max(0, $TotalSeconds - $ElapsedSeconds))
    $percent = [int]((($TotalSeconds - $remaining) / $TotalSeconds) * 100)
    $mm = '{0:D2}' -f [int]($remaining / 60)
    $ss = '{0:D2}' -f ($remaining % 60)
    return @{ Remaining = "$($mm):$($ss)"; Percent = $percent; SecondsRemaining = $remaining }
}

# Show an interactive countdown using Write-Progress (one update per second)
function Start-Countdown {
    param(
        [int]$Seconds
    )
    if ($Seconds -le 0) { return }
    $start = Get-Date
    for ($i = 0; $i -lt $Seconds; $i++) {
        $elapsed = (Get-Date) - $start
        $elapsedSeconds = [int]($elapsed.TotalSeconds)
        $state = Get-CountdownState -TotalSeconds $Seconds -ElapsedSeconds $elapsedSeconds
        # Write-Progress will only show in interactive console hosts
        $percentVal = $state.Percent
        if ($null -eq $percentVal) { $percentVal = 0 }
        Write-Progress -Activity 'Temporizador' -Status "$($state.Remaining) restantes" -PercentComplete $percentVal
        Start-Sleep -Seconds 1
    }
    Write-Progress -Activity 'Temporizador' -Completed
}

function Read-Type {
    while ($true) {
        $t = Read-Host -Prompt 'Tipo de tarea - Nueva (N) / Retomada (R)'
        if (-not $t) { continue }
        $t = $t.Trim().ToUpper()
        if ($t -eq 'N' -or $t -eq 'R') { return $t }
        Write-Host "Entrada inválida. Introduce 'N' o 'R'." -ForegroundColor Yellow
    }
}

# Clear console and show header
if ($PrintCountdownState) {
    $out = Get-CountdownState -TotalSeconds $TotalSecondsForPrint -ElapsedSeconds $ElapsedSecondsForPrint
    # Output JSON for easy parsing in tests
    $out | ConvertTo-Json -Depth 3
    exit 0
}

Clear-Host
Write-Host '=========================' -ForegroundColor Cyan
Write-Host '      TASK STARTER       ' -ForegroundColor Cyan
Write-Host 'Minimal power-user task starter (12 minute blocks)' -ForegroundColor DarkCyan
Write-Host '=========================' -ForegroundColor Cyan

$sessionRunning = $true

# If called with -RunOnce then perform a single non-interactive write and exit (useful for tests)
if ($RunOnce) {
    if (-not $TaskName -or -not $Type -or -not $Action) {
        Write-Host "RunOnce requires -TaskName, -Type and -Action" -ForegroundColor Red
        exit 2
    }

    # Use the test sleep value (can be set to 0 to skip wait during tests)
    Write-Log -TaskName $TaskName -Type $Type -Action $Action
    Write-Host "RunOnce: registro escrito en: $logFile" -ForegroundColor DarkGreen
    exit 0
}

while ($sessionRunning) {
    $task = Read-Host -Prompt 'Tarea (nombre breve)'
    if (-not $task) { Write-Host "La tarea no puede estar vacía." -ForegroundColor Yellow; continue }

    $type = Read-Type

    $action = Read-Host -Prompt 'Acción mínima inmediata (qué vas a hacer ahora)'

    Write-Host "`nResumen:`n Tarea : $task`n Tipo  : $type`n Acción: $action`n" -ForegroundColor Green

    # Save to log
    Write-Log -TaskName $task -Type $type -Action $action
    Write-Host "Registro guardado en: $logFile" -ForegroundColor DarkGreen

    # Timer: configurable in seconds (default 720)
     # Asegurar valor válido para SleepSeconds (fallback 720)
    if ($null -eq $SleepSeconds) { $SleepSeconds = 720 }
    try { $SleepSeconds = [int]$SleepSeconds } catch { $SleepSeconds = 720 }
    if ($SleepSeconds -lt 0) { $SleepSeconds = 720 }
    
    Write-Host "`nTemporizador: ($SleepSeconds segundos). Presiona Ctrl+C para abortar si necesitas interrumpir.`n" -ForegroundColor Cyan

    # Decide whether we should show the interactive countdown or just sleep.
    $showCountdown = $false
    if ($ShowCountdown) { $showCountdown = $true }
    else {
        try { if ($Host -and $Host.Name -match 'ConsoleHost') { $showCountdown = $true } } catch {}
    }

    if ($showCountdown -and $SleepSeconds -gt 0) {
        Start-Countdown -Seconds $SleepSeconds
    } else {
        Start-Sleep -Seconds $SleepSeconds
    }

    Write-Host "`n⏰ .-.-.-.- Tiempo finalizado - bloque de 12 minutos completado.-.-.-.-`n" -ForegroundColor Magenta

    # Ask to continue or stop
    while ($true) {
        $choice = Read-Host -Prompt 'C = continuar otra sesión    P = parar (salir)'
        if (-not $choice) { continue }
        $choice = $choice.Trim().ToUpper()
        if ($choice -eq 'C') { Clear-Host; break }    # break out to next session loop (continue)
        if ($choice -eq 'P') { $sessionRunning = $false; break }
        Write-Host "Entrada inválida. Introduce 'C' o 'P'." -ForegroundColor Yellow
    }
}

Clear-Host
Write-Host '=========================' -ForegroundColor Cyan
Write-Host '         FIN - ¡Buen trabajo!' -ForegroundColor Cyan
Write-Host '=========================' -ForegroundColor Cyan

# End of script
