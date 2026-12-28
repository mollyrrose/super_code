# chain-forge V - free-model control.
#
# WHY THIS EXISTS
# ---------------
# OpenCode ships an "opencode" (Zen) provider with a set of free models
# (`opencode/*-free`). They need no API key, so they are the zero-cost lane for
# cheap turns, bulk summarising, subagent legwork - and the fallback when a paid
# key runs dry. This script makes that lane a first-class, installable part of
# the kit: one primary/subagent agent (`free`) bound to a free model, an
# idempotent config merge, a revert, and a verifier.
#
# Non-destructive by design:
#   - enable  -> deep-merges forge\free-models.fragment.json (backup first)
#   - set     -> rebinds the free agent's model (validated against `opencode models`)
#   - disable -> removes ONLY the free agent keys it owns
#   - the operator's default model is never touched unless -AsDefault is passed
#
# USAGE
#   lib\free-models.ps1 -Action status
#   lib\free-models.ps1 -Action enable
#   lib\free-models.ps1 -Action list
#   lib\free-models.ps1 -Action set -Model opencode/big-pickle
#   lib\free-models.ps1 -Action set -Model opencode/big-pickle -AsDefault
#   lib\free-models.ps1 -Action verify
#   lib\free-models.ps1 -Action verify -Live      # one real free-tier model call
#   lib\free-models.ps1 -Action disable
#
# EXIT CODES: 0 ok, 1 fail (verify/enable), 2 bad argument.
# KILL SWITCH: -Action disable, or delete the `free` agent keys by hand.

param(
    [string]$OcHome = (Join-Path $env:USERPROFILE '.config\opencode'),
    [ValidateSet('status', 'enable', 'disable', 'list', 'set', 'verify')][string]$Action = 'status',
    [string]$Model = '',
    [switch]$AsDefault,
    [switch]$Live,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

$AgentId = 'free'
$Fragment = Join-Path (Split-Path -Parent $PSScriptRoot) 'forge\free-models.fragment.json'
$JsonPath = Join-Path $OcHome 'opencode.json'
$BackupRoot = Join-Path $OcHome '.persona-kit-backups'
$StampDir = Join-Path $OcHome '.chain-forge'
$StampFile = Join-Path $StampDir 'free-models.json'

# Offline fallback: the free roster as of opencode v2.4.x. Only used when
# `opencode models` cannot be invoked (no PATH entry, first-run machine).
# A live query always wins - this list exists so `enable` never needs the CLI.
$FallbackFreeModels = @(
    'opencode/beam-free'
    'opencode/big-pickle'
    'opencode/deepseek-v4.1-flash-free'
    'opencode/flint-40b-free'
    'opencode/hy4-flash-free'
    'opencode/iceman-free'
    'opencode/mimo-v2.6-flash-free'
    'opencode/nemotron-3.5-lightning-free'
    'opencode/nemotron-3.5-super-vl-free'
    'opencode/tidepool-alpha-free'
)

# Free ids that do not carry the `-free` suffix. Zen's roster is the truth;
# this list only teaches the classifier about the odd naming.
$KnownFreeAliases = @(
    'opencode/big-pickle'
)

function Test-IsFreeId([string]$id) {
    if ([string]::IsNullOrWhiteSpace($id)) { return $false }
    if ($id -match '^opencode/\S*-free$') { return $true }
    return ($KnownFreeAliases -contains $id)
}

function Say([string]$msg) { if (-not $Quiet) { Write-Host $msg } }
function Ok([string]$msg) { Say "[ok] $msg" }
function Fail([string]$msg) { Say "[fail] $msg" }
function Note([string]$msg) { Say "[note] $msg" }

function Get-FreeModelIds {
    $ids = @()
    $exe = Get-Command opencode -ErrorAction SilentlyContinue
    if ($exe) {
        try {
            $out = & $exe.Source models 2>$null
            $ids = @($out | ForEach-Object { ([string]$_).Trim() } | Where-Object { Test-IsFreeId $_ })
        } catch {
            $ids = @()
        }
    }
    if ($ids.Count -eq 0) { $ids = $FallbackFreeModels }
    return @($ids | Select-Object -Unique)
}

function Read-Config {
    if (-not (Test-Path -LiteralPath $JsonPath)) { return $null }
    $raw = [System.IO.File]::ReadAllText($JsonPath)
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    return ($raw | ConvertFrom-Json)
}

function Write-Config($cfg) {
    # No BOM: the JSON loader is not guaranteed to strip one, and merge-config.ps1
    # already writes BOM-less. Keep the two writers identical.
    $out = ($cfg | ConvertTo-Json -Depth 100)
    [System.IO.File]::WriteAllText($JsonPath, $out + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
}

function Backup-Config {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $dir = Join-Path $BackupRoot "freemodels-$stamp"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    if (Test-Path -LiteralPath $JsonPath) {
        Copy-Item -LiteralPath $JsonPath -Destination (Join-Path $dir 'opencode.json') -Force
    }
    $manifest = [ordered]@{ timestamp = $stamp; backupDir = $dir; reason = 'free-models'; files = @('opencode.json') }
    $manifest | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dir 'manifest.json') -Encoding UTF8
    return $dir
}

function Get-AgentModel($cfg) {
    if ($null -eq $cfg) { return $null }
    foreach ($pk in @('agents', 'agent')) {
        $bag = $cfg.$pk
        if ($null -eq $bag) { continue }
        if ($bag.PSObject.Properties.Name -notcontains $AgentId) { continue }
        $entry = $bag.$AgentId
        if ($null -eq $entry) { continue }
        $m = $entry.model
        if ($m -is [string]) { return $m }
        if ($m -and $m.providerID) { return ("{0}/{1}" -f $m.providerID, $m.model) }
    }
    return $null
}

function Write-Stamp($model) {
    New-Item -ItemType Directory -Force -Path $StampDir | Out-Null
    $ids = Get-FreeModelIds
    $stamp = [ordered]@{
        enabled   = $true
        agent     = $AgentId
        model     = $model
        models    = @($ids)
        updatedAt = (Get-Date).ToString('o')
    }
    $stamp | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $StampFile -Encoding UTF8
}

# ---------------------------------------------------------------- actions ---

function Invoke-Enable {
    if (-not (Test-Path -LiteralPath $Fragment)) { Fail "fragment missing: $Fragment"; return 1 }
    if (-not (Test-Path -LiteralPath $OcHome)) { New-Item -ItemType Directory -Force -Path $OcHome | Out-Null }

    $ids = Get-FreeModelIds
    $want = 'opencode/deepseek-v4.1-flash-free'
    if ($Model) { $want = $Model }
    if ($ids -notcontains $want) {
        Note "requested model '$want' is not in the live free roster - falling back to $($ids[0])"
        $want = $ids[0]
    }

    $dir = Backup-Config
    Note "config backed up: $dir"

    $merger = Join-Path $PSScriptRoot 'merge-config.ps1'
    if (Test-Path -LiteralPath $merger) {
        & $merger -OcHome $OcHome -FragmentPath $Fragment | Out-Null
    } else {
        Fail "merge-config.ps1 missing next to this script"
        return 1
    }

    # Rebind the model the merge installed (the fragment carries a default).
    $cfg = Read-Config
    if ($null -eq $cfg) { Fail "opencode.json unreadable after merge"; return 1 }
    foreach ($pk in @('agents', 'agent')) {
        if ($cfg.PSObject.Properties.Name -contains $pk -and $cfg.$pk -and $cfg.$pk.PSObject.Properties.Name -contains $AgentId) {
            $cfg.$pk.$AgentId.model = $want
        }
    }
    Write-Config $cfg
    Write-Stamp $want

    $bound = Get-AgentModel (Read-Config)
    if ($bound -ne $want) { Fail "agent '$AgentId' bound to '$bound', expected '$want'"; return 1 }
    Ok "free agent '$AgentId' -> $bound"
    Ok "$($ids.Count) free model(s) available: $($ids -join ', ')"
    return 0
}

function Invoke-Disable {
    $cfg = Read-Config
    if ($null -eq $cfg) { Fail "no config at $JsonPath"; return 1 }
    $removed = @()
    foreach ($pk in @('agents', 'agent')) {
        if ($cfg.PSObject.Properties.Name -notcontains $pk) { continue }
        $bag = $cfg.$pk
        if ($null -eq $bag) { continue }
        if ($bag.PSObject.Properties.Name -contains $AgentId) {
            $bag.PSObject.Properties.Remove($AgentId)
            $removed += $pk
        }
        if (@($bag.PSObject.Properties).Count -eq 0 -and $removed -contains $pk) {
            $cfg.PSObject.Properties.Remove($pk)
            $removed += "$pk (empty bag)"
        }
    }
    if ($removed.Count -eq 0) {
        Note "agent '$AgentId' was not configured - nothing removed"
        return 0
    }
    $dir = Backup-Config
    Write-Config $cfg
    if (Test-Path -LiteralPath $StampFile) { Remove-Item -LiteralPath $StampFile -Force }
    Ok "removed agent '$AgentId' from: $($removed -join ', ')"
    Note "config backed up: $dir"
    return 0
}

function Invoke-List {
    $ids = Get-FreeModelIds
    $bound = Get-AgentModel (Read-Config)
    Say "free roster ($($ids.Count)):"
    foreach ($id in $ids) {
        $mark = if ($id -eq $bound) { ' <- bound' } else { '' }
        Say "  $id$mark"
    }
    if ($bound) { Ok "agent '$AgentId' -> $bound" } else { Note "agent '$AgentId' not configured (run: -Action enable)" }
    return 0
}

function Invoke-Set {
    if (-not $Model) { Fail "-Action set needs -Model <opencode/xxx-free>"; return 2 }
    $ids = Get-FreeModelIds
    if ($ids -notcontains $Model) {
        Fail "'$Model' is not in the free roster. Available: $($ids -join ', ')"
        return 2
    }
    $cfg = Read-Config
    if ($null -eq $cfg) { Fail "no config at $JsonPath"; return 1 }

    $has = $false
    foreach ($pk in @('agents', 'agent')) {
        if ($cfg.PSObject.Properties.Name -contains $pk -and $cfg.$pk -and $cfg.$pk.PSObject.Properties.Name -contains $AgentId) { $has = $true }
    }
    if (-not $has) {
        Note "agent '$AgentId' absent - enabling first"
        $rc = Invoke-Enable
        if ($rc -ne 0) { return $rc }
        $cfg = Read-Config
    }

    $dir = Backup-Config
    foreach ($pk in @('agents', 'agent')) {
        if ($cfg.PSObject.Properties.Name -contains $pk -and $cfg.$pk -and $cfg.$pk.PSObject.Properties.Name -contains $AgentId) {
            $cfg.$pk.$AgentId.model = $Model
        }
    }
    if ($AsDefault) {
        $cfg | Add-Member -NotePropertyName 'model' -NotePropertyValue $Model -Force
    }
    Write-Config $cfg
    Write-Stamp $Model
    Ok "agent '$AgentId' -> $Model"
    Note "config backed up: $dir"
    if ($AsDefault) { Ok "default model also set to $Model" }
    return 0
}

function Invoke-Verify {
    $fails = 0
    $ids = Get-FreeModelIds

    if (-not (Test-Path -LiteralPath $JsonPath)) { Fail "config missing: $JsonPath"; return 1 }
    $cfg = $null
    try { $cfg = Read-Config } catch { Fail "opencode.json does not parse: $($_.Exception.Message)"; return 1 }
    Ok "opencode.json parses"

    $bound = Get-AgentModel $cfg
    if (-not $bound) {
        Fail "agent '$AgentId' not configured (run: -Action enable)"
        return 1
    }
    Ok "agent '$AgentId' -> $bound"

    if (-not (Test-IsFreeId $bound)) { Fail "bound model is not a free-tier id: $bound"; $fails++ }
    else { Ok "bound model is a free-tier id" }

    if ($ids -notcontains $bound) { Fail "bound model not present in the live roster ($($ids.Count) ids)"; $fails++ }
    else { Ok "bound model present in the live roster" }

    $exe = Get-Command opencode -ErrorAction SilentlyContinue
    if ($exe) { Ok "opencode on PATH ($($exe.Source))" } else { Fail "opencode not on PATH"; $fails++ }

    if ($Live -and $exe) {
        Say "[note] live call: opencode run --agent $AgentId --standalone (free tier)"
        # Native stderr + a Stop preference would abort the script on the exe's
        # own banner output, so relax it for the call and read the exit code.
        $prevEap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $text = ''
        try {
            $text = (& $exe.Source run --standalone --agent $AgentId "Reply with exactly: OK" 2>&1 | Out-String)
        } catch {
            $text = "ERROR: $($_.Exception.Message)"
        } finally {
            $ErrorActionPreference = $prevEap
        }
        $clean = ($text -replace "`e\[[0-9;]*m", '')
        if ($clean -match '(^|\W)OK(\W|$)') { Ok "live free-tier call returned OK" }
        else {
            Fail "live free-tier call did not return OK"
            $fails++
            if (-not $Quiet) { Write-Host $clean }
        }
    } elseif (-not $Live) {
        Note "add -Live to spend one real free-tier call and prove the lane end to end"
    }

    if ($fails -gt 0) { Fail "$fails check(s) failed" } else { Ok "free-model lane verified" }
    if ($fails -gt 0) { return 1 }
    return 0
}

function Invoke-Status {
    $cfg = $null
    try { $cfg = Read-Config } catch { }
    $bound = Get-AgentModel $cfg
    $ids = Get-FreeModelIds
    $state = [pscustomobject]@{
        OcHome          = $OcHome
        AgentConfigured = [bool]$bound
        Agent           = $AgentId
        BoundModel      = $bound
        FreeModelCount  = $ids.Count
        FreeModels      = ($ids -join ', ')
        Stamp           = (Test-Path -LiteralPath $StampFile)
        OpenCodeOnPath  = [bool](Get-Command opencode -ErrorAction SilentlyContinue)
    }
    if ($Quiet) { return $state }
    return $state
}

switch ($Action) {
    'status' { Invoke-Status | Format-List; exit 0 }
    'enable' { exit (Invoke-Enable) }
    'disable' { exit (Invoke-Disable) }
    'list' { exit (Invoke-List) }
    'set' { exit (Invoke-Set) }
    'verify' { exit (Invoke-Verify) }
    default { Fail "unknown action: $Action"; exit 2 }
}
