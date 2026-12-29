param(
    # The watch's name under "This PC"; the default comes from -Device.
    [string]$DeviceName,
    # fr265 (default) or vivoactive6. Each watch reads into its own folder
    # under bin\, so two wearers never share an archive.
    [string]$Device = "fr265"
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
. (Join-Path $PSScriptRoot "friend-device.ps1")
$deviceInfo = Get-FriendDevice $Device
if (-not $DeviceName) { $DeviceName = $deviceInfo.Name }
$dataRoot = Join-Path $repo ("bin\" + $deviceInfo.Data)

$shell = New-Object -ComObject Shell.Application
$watch = Find-FriendWatch $shell $DeviceName
$DeviceName = $watch.Name
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $dataRoot "downloads\$stamp"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$storage = $watch.GetFolder.Items() | Where-Object Name -eq "Internal Storage" | Select-Object -First 1
$garmin = $storage.GetFolder.Items() | Where-Object Name -eq "GARMIN" | Select-Object -First 1
$apps = $garmin.GetFolder.Items() | Where-Object Name -eq "Apps" | Select-Object -First 1
$logs = $apps.GetFolder.Items() | Where-Object Name -eq "LOGS" | Select-Object -First 1
if (-not $logs) { throw "GARMIN/Apps/LOGS was not found." }

$logBases = @($deviceInfo.Logs)
$destination = $shell.Namespace($outDir)
$selectedBase = $null
foreach ($base in $logBases) {
    $txtItem = $logs.GetFolder.Items() |
        Where-Object { $_.ExtendedProperty("System.FileName") -ieq ($base + ".txt") } |
        Select-Object -First 1
    if ($txtItem -and $txtItem.ExtendedProperty("System.Size") -gt 0) {
        $selectedBase = $base
        break
    }
}
if (-not $selectedBase) { $selectedBase = $logBases[0] }

foreach ($extension in @("bak", "txt")) {
    $name = $selectedBase + "." + $extension
    $item = $logs.GetFolder.Items() |
        Where-Object { $_.ExtendedProperty("System.FileName") -ieq $name } |
        Select-Object -First 1
    if ($item) { $destination.CopyHere($item, 16) }
}

# Garmin's own crash log. Friend has no entry unless it crashed; .BAK is the
# copy Garmin has already uploaded.
foreach ($name in @("CIQ_LOG.YML", "CIQ_LOG.BAK")) {
    $item = $logs.GetFolder.Items() |
        Where-Object { $_.ExtendedProperty("System.FileName") -ieq $name } |
        Select-Object -First 1
    if ($item) { $destination.CopyHere($item, 16) }
}

$txtPath = Join-Path $outDir ($selectedBase + ".txt")
for ($i = 0; $i -lt 20 -and -not (Test-Path -LiteralPath $txtPath); $i += 1) {
    Start-Sleep -Milliseconds 500
}
if (-not (Test-Path -LiteralPath $txtPath)) {
    throw "Friend's log was not found. Open Friend and leave it with Back (every exit writes an export), then reconnect."
}

. (Join-Path $PSScriptRoot "friend-export.ps1")

$allLines = @()
$bakPath = Join-Path $outDir ($selectedBase + ".bak")
if (Test-Path -LiteralPath $bakPath) { $allLines += Get-Content -LiteralPath $bakPath }
$allLines += Get-Content -LiteralPath $txtPath

$block = Get-FriendExportBlock $allLines
if (-not $block) {
    throw "No complete Friend export was found. Open Friend and leave it with Back (every exit writes an export), then reconnect."
}
$exportMarker = $block[0] -split ","
$schemaVersion = if ($exportMarker.Count -ge 2) { $exportMarker[1] } else { "unknown" }
$appVersion = if ($exportMarker.Count -ge 3) { $exportMarker[2] } else { "0.1.0-unlabelled" }
$deviceLine = @($block | Where-Object { $_ -like "FRIEND_DEVICE,*" }) | Select-Object -First 1
$deviceParts = if ($deviceLine) { $deviceLine -split "," } else { @() }
[pscustomobject]@{
    app_version = $appVersion
    schema_version = $schemaVersion
    retrieved_at = (Get-Date).ToString("o")
    device = $DeviceName
    part_number = if ($deviceParts.Count -ge 2) { $deviceParts[1] } else { $null }
    firmware = if ($deviceParts.Count -ge 3) { $deviceParts[2] } else { $null }
    connect_iq = if ($deviceParts.Count -ge 4) { $deviceParts[3] } else { $null }
    tones_on = if ($deviceParts.Count -ge 5) { $deviceParts[4] } else { $null }
    vibrate_on = if ($deviceParts.Count -ge 6) { $deviceParts[5] } else { $null }
} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $outDir "export-metadata.json")

$snapshots = @(Read-FriendCsvSection $block "snap")
$sessions = @(Read-FriendCsvSection $block "session3")
if ($sessions.Count -eq 0) { $sessions = @(Read-FriendCsvSection $block "session") }
$chapters = @(Read-FriendCsvSection $block "chapter3")
$live = @(ConvertFrom-FriendLive4 (Get-FriendSectionLines $block "live4"))
if ($live.Count -eq 0) { $live = @(Read-FriendCsvSection $block "live3") }
if ($live.Count -eq 0) { $live = @(Read-FriendCsvSection $block "live") }
$pet = Read-FriendPet $block
$look = Read-FriendLook $block
if ($pet) {
    # pet.json is the whole friend: friend-adopt.ps1 can bring it back from this file.
    if ($look) { $pet | Add-Member -NotePropertyName emblem -NotePropertyValue $look.emblem }
    $pet | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $outDir "pet.json")
}
if ($look -and $null -ne $look.swipes) {
    # Which hints Friend chose for this watch: see readInputStyle in WristDiaryView.mc.
    $style = if ($look.swipes -eq 1) { "swipe and tap (no Up/Down buttons)" } else { "buttons" }
    Write-Host "[controls] Friend drives this watch by: $style"
}
$offers = @(Read-FriendOffers $block)
$offers | Export-Csv (Join-Path $outDir "offers.csv") -NoTypeInformation
$snapshots | Export-Csv (Join-Path $outDir "snapshots.csv") -NoTypeInformation
$sessions | Export-Csv (Join-Path $outDir "sessions.csv") -NoTypeInformation
$chapters | Export-Csv (Join-Path $outDir "chapters.csv") -NoTypeInformation
$live | Export-Csv (Join-Path $outDir "live.csv") -NoTypeInformation

# Each export only carries the newest records, so every read also grows a
# permanent archive; repeated reads add up to the whole history.
$archiveDir = Join-Path $dataRoot "archive"
New-Item -ItemType Directory -Force -Path $archiveDir | Out-Null
$newRows = @(
    Add-FriendArchive (Join-Path $archiveDir "snapshots.csv") $snapshots "epoch"
    Add-FriendArchive (Join-Path $archiveDir "sessions.csv") $sessions "start_epoch"
    Add-FriendArchive (Join-Path $archiveDir "chapters.csv") $chapters "start_epoch"
    Add-FriendArchive (Join-Path $archiveDir "live.csv") $live "epoch"
)
# An offer still open when Friend closed stays in the archive as it was first
# seen; the downloads folder has every read's own offers.csv.
$newOffers = Add-FriendArchive (Join-Path $archiveDir "offers.csv") $offers "epoch"

Write-Host "[copied] $outDir"
Write-Host "[export] Friend v$appVersion schema=$schemaVersion"
Write-Host "[records] snapshots=$($snapshots.Count) sessions=$($sessions.Count) chapters=$($chapters.Count) live=$($live.Count)"
Write-Host "[archive] $archiveDir added snapshots=$($newRows[0]) sessions=$($newRows[1]) chapters=$($newRows[2]) live=$($newRows[3])"
if ($pet) {
    # The watch's own answer, to hold against pet-model.ps1.
    . (Join-Path $PSScriptRoot "pet-model.ps1")
    $reached = 0
    while ((Get-BandThreshold ($reached + 1)) -le $pet.xp) { $reached += 1 }
    $gate = $PetConfig.EvoEvery * ($pet.evos + 1)
    $shown = if ($reached -ge $gate) { $gate - 1 } else { $reached }
    Write-Host "[pet] $($pet.xp) XP, band $shown $(Get-BandName $shown), mood $($pet.mood), warmth $($pet.warm), shields $($pet.shields), $($pet.ch_total) chapters, $($pet.active_days) active days, trail $($pet.walk_m) m in $($pet.walk_count) walks"
    if ($reached -ge $gate) { Write-Host "[pet] enough XP to evolve (band $gate): confirm it on the GROWING card" }
}
if ($pet) { Write-Host "[backup] $(Join-Path $outDir 'pet.json') is the whole friend; build-friend.ps1 -Adopt <that file> brings it back." }
if ($offers.Count -gt 0) {
    Write-Host "`nWhat Friend asked (newest last; $newOffers new)"
    $offers | Select-Object @{ Name = "when"; Expression = {
            [DateTimeOffset]::FromUnixTimeSeconds($_.epoch).ToLocalTime().ToString("MM-dd HH:mm") } },
        kind,answer,run_steps,backfill_m,chapter_buckets,strength |
        Format-Table -AutoSize
} elseif ($schemaVersion -match '^\d+$' -and [int]$schemaVersion -ge 7) {
    Write-Host "[offers] Friend has not asked WALKING? or WORKING OUT? since 0.14.0 was installed."
}
if ($snapshots.Count -gt 0) {
    Write-Host "`nLatest check-in"
    $snapshots[-1] | Format-List
}
if ($sessions.Count -gt 0) {
    Write-Host "`nRecent sessions"
    # exit_reason: 1 Back, 2 the watch closed it, 0 or blank = before v0.4.0.
    $sessions | Select-Object -Last 8 start_epoch,duration_s,exit_reason,
        @{ Name = "idle_s"; Expression = {
            if ($_.last_input_s -and [int]$_.last_input_s -ge 0) {
                [int]$_.duration_s - [int]$_.last_input_s
            } }
        },
        inputs,hides,battery_start,battery_end,mem_peak_kb,hr4h_avg,hr_avg,hr_max,
        motion_avg,moving_pct,steps_start,steps_end |
        Format-Table -AutoSize
}
$withRr = @($sessions | Where-Object { $_.rr_count -ne $null -and $_.rr_count -ne "" })
if ($withRr.Count -gt 0) {
    # T11: rr_count -1 = the watch refused the beat-interval option; 0 = enabled
    # but nothing arrived. vary % near 0 means interpolated beats, not HRV.
    Write-Host "`nBeat intervals (T11)"
    $withRr | Select-Object -Last 8 start_epoch,duration_s,rr_count,
        @{ Name = "vary_pct"; Expression = {
            if ([int]$_.rr_count -gt 0) { [int](100 * [int]$_.rr_changes / [int]$_.rr_count) } } },
        rr_min_ms,rr_max_ms,rr_walk_count,
        @{ Name = "walk_vary_pct"; Expression = {
            if ([int]$_.rr_walk_count -gt 0) { [int](100 * [int]$_.rr_walk_changes / [int]$_.rr_walk_count) } } } |
        Format-Table -AutoSize
}
if ($chapters.Count -gt 0) {
    Write-Host "`nRecent effort chapters"
    $chapters | Select-Object -Last 12 start_epoch,duration_s,partial,baseline_hr,
        hr_avg,hr_max,hr_delta_peak,motion_avg,moving_pct,steps_start,steps_end,reason |
        Format-Table -AutoSize
}
