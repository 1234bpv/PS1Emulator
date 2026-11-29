# Checks work/features.json against work/state.md and the repository.
# Fails on a mismatch, so the end-of-session protocol does not stay a promise.
# Run: pwsh -NoProfile -File work/check-state.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$errors = @()

$fPath = Join-Path $root 'work/features.json'
$sPath = Join-Path $root 'work/state.md'
$states = @('not started', 'in progress', 'done', 'closed')

$f = Get-Content -Raw -Encoding utf8 $fPath | ConvertFrom-Json
$ids = @()
foreach ($x in $f.features) {
    foreach ($k in @('id', 'name', 'state', 'level', 'steps', 'check')) {
        if (-not $x.PSObject.Properties.Name.Contains($k)) { $errors += "feature $($x.id): no field $k" }
    }
    if ($states -notcontains $x.state) { $errors += "feature $($x.id): unknown state '$($x.state)'" }
    $ids += $x.id
}
foreach ($x in $f.features) {
    foreach ($d in $x.depends_on) {
        if ($ids -notcontains $d) { $errors += "feature $($x.id): depends on unknown $d" }
    }
}
if (($ids | Sort-Object -Unique).Count -ne $ids.Count) { $errors += 'the list has duplicate ids' }

# A feature that was once in the repository must not be removed (section 16 of the methodology).
# HEAD still holds the Ukrainian file: its key and its old ids are mapped to the English ones.
$idMap = @{
    'F0-середовище' = 'F0-environment'
    'F1-память' = 'F1-memory'
    'F2-звук' = 'F2-sound'
    'F3-пресети' = 'F3-presets'
    'F4-оснастка' = 'F4-harness'
    'F6-сумісність' = 'F6-compatibility'
    'F7-пакування' = 'F7-packaging'
    'F8-бічні-клавіші' = 'F8-side-keys'
    'F11-нахил-журнал' = 'F11-tilt-log'
}
# git writes the blob in the console code page, so it is read as UTF-8 here.
$psi = [System.Diagnostics.ProcessStartInfo]::new('git')
$psi.ArgumentList.Add('-C')
$psi.ArgumentList.Add($root)
$psi.ArgumentList.Add('show')
$psi.ArgumentList.Add('HEAD:work/features.json')
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
$psi.UseShellExecute = $false
$git = [System.Diagnostics.Process]::Start($psi)
$head = $git.StandardOutput.ReadToEnd()
$git.StandardError.ReadToEnd() | Out-Null
$git.WaitForExit()
if ($git.ExitCode -eq 0 -and $head) {
    $headF = $head | ConvertFrom-Json
    $headList = if ($headF.features) { $headF.features } else { $headF.функції }
    foreach ($old in $headList.id) {
        $new = if ($idMap.ContainsKey($old)) { $idMap[$old] } else { $old }
        if ($ids -notcontains $new) { $errors += "feature $old was removed from the list" }
    }
}

$state = Get-Content -Raw -Encoding utf8 $sPath
foreach ($field in @('Step', 'Features', 'Last check run', 'Open findings', 'Next step')) {
    if ($state -notmatch "(?m)^- $([regex]::Escape($field)):\s*\S") { $errors += "state.md: no filled field '$field'" }
}
foreach ($field in @('Step', 'Next step')) {
    if ($state -match "(?m)^- $([regex]::Escape($field)):\s*(.+?)\s*$") {
        $v = $Matches[1]
        if ($v -ne 'none' -and $ids -notcontains $v) { $errors += "state.md: field '$field' names unknown feature '$v'" }
    }
}
$done = @($f.features | Where-Object { $_.state -eq 'done' -or $_.state -eq 'closed' }).Count
if ($state -match '(?m)^- Features:\s*(\d+)\s+of\s+(\d+)') {
    if ([int]$Matches[1] -ne $done) { $errors += "state.md: claimed $($Matches[1]) done, list has $done" }
    if ([int]$Matches[2] -ne $ids.Count) { $errors += "state.md: claimed $($Matches[2]) features, list has $($ids.Count)" }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Output "MISMATCH: $_" }
    exit 1
}
Write-Output "state consistent: features $($ids.Count), done $done"
exit 0
