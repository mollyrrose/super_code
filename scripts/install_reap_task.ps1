# Registers the hourly task that closes never-started orphan processes
# (reap_never_started.py). Runs as the current user, without admin rights.
# Undo: Unregister-ScheduledTask ClaudeReapNeverStarted -Confirm:$false
$ErrorActionPreference = 'Stop'
$script = Join-Path $env:USERPROFILE '.claude\scripts\reap_never_started.py'
$pythonw = 'C:\Python314\pythonw.exe'   # pythonw: no console window every hour
foreach ($f in $script, $pythonw) { if (-not (Test-Path $f)) { throw "missing: $f" } }

$action = New-ScheduledTaskAction -Execute $pythonw -Argument "`"$script`" --yes"
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Hours 1)
# Without the battery switches Windows silently skips the task on a laptop on battery.
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable `
    -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
Register-ScheduledTask -TaskName 'ClaudeReapNeverStarted' -Action $action -Trigger $trigger -Settings $settings `
    -Description 'Hourly: close processes that were created suspended, never ran, and lost their parent. Log: ~/.claude/logs/reap_never_started.jsonl' -Force |
    Select-Object TaskName, State
