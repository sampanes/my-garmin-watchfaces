$ErrorActionPreference = "Stop"

# Host-side check of the adopt path: a friend read off a watch (pet.json)
# becomes the source file a build carries it in, number for number, and the
# committed source file is the empty one. The Connect IQ compiler remains the
# authority for FriendPet.adopt itself.
. (Join-Path $PSScriptRoot "friend-export.ps1")

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "$Message (expected=$Expected actual=$Actual)"
    }
}

function Assert-Throws([scriptblock]$Action, [string]$Message) {
    $threw = $false
    try { $null = & $Action 6>$null } catch { $threw = $true }
    if (-not $threw) { throw "$Message (nothing was refused)" }
}

function Get-AdoptNumbers([string]$Path) {
    $text = Get-Content -LiteralPath $Path -Raw
    if ($text -notmatch 'return \[([^\]]*)\] as Lang\.Array<Lang\.Number>;') { throw "$Path has no friend list" }
    $inside = $Matches[1].Trim()
    $numbers = @()
    if ($inside) { $numbers = @($inside -split ",\s*" | ForEach-Object { [long]$_ }) }
    if ($text -notmatch 'function friendAdoptEmblem\(\) as Lang\.Number \{\s*return (-?\d+);') { throw "$Path has no emblem" }
    return @{ Numbers = $numbers; Emblem = [int]$Matches[1] }
}

$adopt = Join-Path $PSScriptRoot "friend-adopt.ps1"
$source = Join-Path $PSScriptRoot "..\garmin-pet\probes\wrist-diary\source"
$committed = Join-Path $source "FriendAdopt.mc"
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("friend-adopt-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null
try {
    # An invented friend with every field different, read back out of an export line.
    $line = "FRIEND_PET,1,1793379606,-25200,93,1797549344,1797549345,1175,1,1797458588,100,1,20804,21,20805,2725,1,0,1797543445,58,20801,1,4,3,2,6,42872,12,37,2,3,1289,1"
    $pet = Read-FriendPet @($line)
    Assert-Equal @($pet.PSObject.Properties).Count 32 "The export line holds 32 numbers"
    $petFile = Join-Path $work "pet.json"
    $out = Join-Path $work "FriendAdopt.mc"

    # Without an emblem (an export older than format 7): the watch keeps its own.
    $pet | ConvertTo-Json | Set-Content -LiteralPath $petFile
    & $adopt -Pet $petFile -OutFile $out 6>$null
    $made = Get-AdoptNumbers $out
    Assert-Equal $made.Numbers.Count 32 "All 32 numbers are carried"
    $expected = @(($line -split ",") | Select-Object -Skip 1)
    for ($i = 0; $i -lt 32; $i += 1) {
        Assert-Equal $made.Numbers[$i] ([long]$expected[$i]) "Number $i ($($FriendPetColumns[$i]))"
    }
    Assert-Equal $made.Emblem -1 "No emblem in the file means the watch's own is kept"

    # With the emblem read-friend.ps1 adds from the look line.
    $pet | Add-Member -NotePropertyName emblem -NotePropertyValue 7
    $pet | ConvertTo-Json | Set-Content -LiteralPath $petFile
    & $adopt -Pet $petFile -OutFile $out 6>$null
    Assert-Equal (Get-AdoptNumbers $out).Emblem 7 "The emblem comes along"
    Assert-Equal (Get-AdoptNumbers $out).Numbers[6] 1175 "XP sits in slot 6 with an emblem in the file too"

    # Refusals: a friend with a field missing, one saved by a newer layout, an
    # unhatched one, and both or neither switch.
    $short = $pet | Select-Object * -ExcludeProperty owed_flags
    $short | ConvertTo-Json | Set-Content -LiteralPath $petFile
    Assert-Throws { & $adopt -Pet $petFile -OutFile $out } "A friend with a missing field"
    $newer = $pet | Select-Object *
    $newer.v = 99
    $newer | ConvertTo-Json | Set-Content -LiteralPath $petFile
    Assert-Throws { & $adopt -Pet $petFile -OutFile $out } "A friend saved by a newer layout"
    $egg = $pet | Select-Object *
    $egg.born = 0
    $egg | ConvertTo-Json | Set-Content -LiteralPath $petFile
    Assert-Throws { & $adopt -Pet $petFile -OutFile $out } "A friend that never hatched"
    Assert-Throws { & $adopt -OutFile $out } "Neither -Pet nor -Clear"
    Assert-Throws { & $adopt -Pet $petFile -Clear -OutFile $out } "Both -Pet and -Clear"

    # -Clear writes exactly the committed file, and the committed file adopts
    # nobody: a saved friend must never reach the repository.
    & $adopt -Clear -OutFile $out 6>$null
    Assert-Equal (Get-AdoptNumbers $out).Numbers.Count 0 "-Clear carries nobody"
    Assert-Equal (Get-AdoptNumbers $committed).Numbers.Count 0 "The committed FriendAdopt.mc carries nobody"
    # Line endings aside: a checkout may hold the committed file with CRLF.
    $clearText = [System.IO.File]::ReadAllText($out) -replace "`r`n", "`n"
    $committedText = [System.IO.File]::ReadAllText($committed) -replace "`r`n", "`n"
    Assert-Equal ($clearText -ceq $committedText) $true "-Clear reproduces the committed file"
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

# The watch side this depends on.
$petSource = Get-Content -LiteralPath (Join-Path $source "FriendPet.mc") -Raw
if ($petSource -notmatch 'const SIZE = 32;') { throw "FriendPet.mc no longer saves 32 numbers: friend-adopt.ps1 and the pet columns need the new layout" }
if ($petSource -notmatch 'function adopt\(saved as Lang\.Array<Lang\.Number>, emblem as Lang\.Number\)') { throw "FriendPet.mc has no adopt()" }
$viewSource = Get-Content -LiteralPath (Join-Path $source "WristDiaryView.mc") -Raw
if ($viewSource -notmatch 'mPet\.adopt\(saved, friendAdoptEmblem\(\)\)') { throw "WristDiaryView.mc never calls adopt()" }

# Every known watch has its own data folder and log names.
. (Join-Path $PSScriptRoot "friend-device.ps1")
$folders = @($FriendDevices.Keys | ForEach-Object { $FriendDevices[$_].Data })
Assert-Equal @($folders | Sort-Object -Unique).Count $folders.Count "No two watches share a data folder"
Assert-Equal (Get-FriendDevice "fr265").Data "friend" "The FR265 keeps the folder its archive is already in"
Assert-Equal (Get-FriendDevice "vivoactive6").Logs[0] "friend-vivoactive6" "The Vivoactive's log is named after its PRG"
Assert-Throws { Get-FriendDevice "fr955" } "An unknown watch"

Write-Host "[pass] Friend adopt: 32 numbers carried in order, emblem kept or brought, refusals, -Clear equals the committed file, one data folder per watch"
