param(
    # A pet.json written by read-friend.ps1 (bin\friend...\downloads\<stamp>\pet.json).
    [string]$Pet,
    # Write the empty file: the build adopts nobody. This is the committed state.
    [switch]$Clear,
    # Where to write. Tests pass a temp file; everything else uses the source file.
    [string]$OutFile
)

# Turns one saved friend into the source file a build carries it in
# (garmin-pet/probes/wrist-diary/source/FriendAdopt.mc). Friend takes the saved
# friend in only when the watch has none, so this is how a friend survives an
# uninstall, a watch reset, a new watch or a rewrite: read it off the old watch
# with read-friend.ps1, then build once with build-friend.ps1 -Adopt <pet.json>.
# That script puts the empty file back when the build is done, so a saved
# friend never stays in the working tree.

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
. (Join-Path $PSScriptRoot "friend-export.ps1")
if (-not $OutFile) {
    $OutFile = Join-Path $repo "garmin-pet\probes\wrist-diary\source\FriendAdopt.mc"
}
if ($Clear -eq [bool]$Pet) { throw "Pass exactly one of -Pet <pet.json> or -Clear." }

$values = @()
$emblem = -1
if ($Pet) {
    $saved = Get-Content -LiteralPath $Pet -Raw | ConvertFrom-Json
    foreach ($name in $FriendPetColumns) {
        if ($null -eq $saved.$name) { throw "$Pet has no '$name': it is not a whole friend." }
        $values += [long]$saved.$name
    }
    $petSource = Get-Content -LiteralPath (Join-Path $repo "garmin-pet\probes\wrist-diary\source\FriendPet.mc") -Raw
    if ($petSource -notmatch 'const VERSION = (\d+);') { throw "Could not read VERSION from FriendPet.mc" }
    $version = [int]$Matches[1]
    if ($values[0] -lt 1 -or $values[0] -gt $version) {
        throw "$Pet was saved by layout $($values[0]); this source reads up to $version. Build from a newer source."
    }
    if ($saved.born -le 0) { throw "$Pet has no birth time: it is not a hatched friend." }
    if ($null -ne $saved.emblem) { $emblem = [int]$saved.emblem }
}

$list = if ($values.Count -gt 0) { "[" + ($values -join ", ") + "]" } else { "[]" }
$text = @"
using Toybox.Lang;

// Written by scripts/friend-adopt.ps1; do not edit. The committed copy adopts
// nobody. A build made with ``build-friend.ps1 -Adopt <pet.json>`` carries one
// saved friend here: the 32 numbers of an export's FRIEND_PET line. Friend
// takes it in only when the watch holds no friend of its own (FriendPet.adopt),
// so the normal build installed after it changes nothing.
function friendAdoptPet() as Lang.Array<Lang.Number> {
    return $list as Lang.Array<Lang.Number>;
}

// The belly emblem to bring along, or -1 to leave the watch's own.
function friendAdoptEmblem() as Lang.Number {
    return $emblem;
}
"@
[System.IO.File]::WriteAllText($OutFile, ($text -replace "`r`n", "`n") + "`n")
if ($Pet) {
    Write-Host "[adopt] $OutFile now carries the friend from $Pet ($($saved.xp) XP, born $($saved.born))."
    Write-Host "[adopt] Do not commit it. build-friend.ps1 -Adopt restores the empty file itself; by hand: friend-adopt.ps1 -Clear"
} else {
    Write-Host "[adopt] $OutFile adopts nobody."
}
