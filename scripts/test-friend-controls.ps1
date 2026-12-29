$ErrorActionPreference = "Stop"

# Host-side check of how Friend is driven. Two things are held here.
#
# 1. A model of the rules: which input does what on which screen, for a watch
#    with five buttons and for one that pages by swiping. The Connect IQ
#    implementation remains the authority for device behavior.
# 2. That the Monkey C still says what the model assumes: the delegate takes
#    START from the key and leaves the "select" behavior alone, the tap list is
#    the one modeled, and every hint goes through the word helpers.

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "$Message (expected=$Expected actual=$Actual)"
    }
}

# ---- the model --------------------------------------------------------------
# Screens where a tap does what START does. Nothing here records, saves,
# discards or is permanent.
$TapSelects = @("EGG", "HATCHING", "EVOLVE", "REWARD", "GREW", "WALK_RESULT", "LEAVE")
# Screens where only the button may act: a recording starts, ends, is saved or
# thrown away there, or the choice cannot be undone.
$ButtonOnly = @("WALK", "END_WALK", "WALK_OFFER", "WORKOUT_OFFER", "EVOLVE_CONFIRM", "EXPORT", "EMBLEM")

function Invoke-Tap([string]$Screen, [bool]$EvoReady = $false, [bool]$EmblemFollows = $false) {
    if ($TapSelects -contains $Screen) { return "select" }
    # The voice card keeps the hatch unless the emblem card comes after it.
    if ($Screen -eq "VOICE" -and $EmblemFollows) { return "select" }
    if ($Screen -eq "GROWTH" -and $EvoReady) { return "select" }
    if ($Screen -eq "HOME") { return "pet" }
    return "nothing"
}

function Invoke-Back([string]$Screen, [bool]$Swipes, [bool]$EffortActive) {
    if ($Screen -eq "HOME") {
        if ($Swipes -and $EffortActive) { return "ask" }
        return "leave"
    }
    if ($Screen -eq "LEAVE") { return "leave" }
    return "step back"
}

function Get-Cards([bool]$Swipes) {
    if ($Swipes) { return @("HOME", "TODAY", "GROWTH", "TRAIL") }
    return @("HOME", "TODAY", "GROWTH", "TRAIL", "EXPORT")
}

foreach ($screen in $ButtonOnly) {
    Assert-Equal (Invoke-Tap $screen) "nothing" "A tap on $screen"
}
Assert-Equal (Invoke-Tap "HOME") "pet" "A tap on home pets the friend"
Assert-Equal (Invoke-Tap "GROWTH") "nothing" "A tap on the growth card with nothing to do"
Assert-Equal (Invoke-Tap "GROWTH" $true) "select" "A tap on the growth card when evolution is ready"
Assert-Equal (Invoke-Tap "EVOLVE") "select" "A tap picks the look being shown"
Assert-Equal (Invoke-Tap "EVOLVE_CONFIRM") "nothing" "A tap never makes the permanent choice"
Assert-Equal (Invoke-Tap "VOICE") "nothing" "A tap never keeps the hatch"
Assert-Equal (Invoke-Tap "VOICE" $false $true) "select" "A tap moves from the voice to the emblem card"
Assert-Equal (Invoke-Tap "EMBLEM") "nothing" "A tap never keeps a new look"
Assert-Equal @($TapSelects | Where-Object { $ButtonOnly -contains $_ }).Count 0 "No screen is in both lists"

Assert-Equal (Invoke-Back "HOME" $false $true) "leave" "Back on a button watch leaves, effort or not"
Assert-Equal (Invoke-Back "HOME" $true $false) "leave" "Back on a swipe watch with nothing being counted"
Assert-Equal (Invoke-Back "HOME" $true $true) "ask" "Back on a swipe watch in an effort asks first"
Assert-Equal (Invoke-Back "LEAVE" $true $true) "leave" "A second Back leaves"
Assert-Equal (Invoke-Tap "LEAVE") "select" "A tap on the leave card stays"

Assert-Equal ((Get-Cards $false) -contains "EXPORT") $true "A button watch pages to the debug card"
Assert-Equal ((Get-Cards $true) -contains "EXPORT") $false "A swipe watch does not"
# The evolve hint counts on the growth card being two pages from home.
Assert-Equal ([array]::IndexOf((Get-Cards $true), "GROWTH")) 2 "Growth is two swipes from home"
Assert-Equal ([array]::IndexOf((Get-Cards $false), "GROWTH")) 2 "Growth is two presses from home"

# ---- the Monkey C says the same ---------------------------------------------
$source = Join-Path $PSScriptRoot "..\garmin-pet\probes\wrist-diary\source"
$delegate = Get-Content -LiteralPath (Join-Path $source "WristDiaryDelegate.mc") -Raw
$view = Get-Content -LiteralPath (Join-Path $source "WristDiaryView.mc") -Raw

# The delegate: START from the key, never from the "select" behavior, which a
# tap also raises.
if ($delegate -match 'function onSelect\(') { throw "The delegate overrides onSelect again: a tap would be START, and onTap would never run" }
foreach ($needed in @('function onKey\(', 'WatchUi\.KEY_ENTER', 'function onTap\(', 'function onHold\(', 'function onBack\(',
                      'function onNextPage\(', 'function onPreviousPage\(', 'function onMenu\(')) {
    if ($delegate -notmatch $needed) { throw "The delegate has lost: $needed" }
}
if ($delegate -notmatch '(?s)function onTap\(.*?mView\.tapAction\(\)') { throw "onTap no longer goes to tapAction" }
if ($delegate -notmatch '(?s)function onKey\(.*?mView\.selectAction\(\)') { throw "onKey no longer goes to selectAction" }

# The tap list.
if ($view -notmatch '(?s)function tapSelects\(\) as Lang\.Boolean \{(.*?)\n    \}') { throw "WristDiaryView.mc has no tapSelects()" }
$body = $Matches[1]
$inCode = @([regex]::Matches($body, 'mScreen == SCREEN_([A-Z_]+)') | ForEach-Object { $_.Groups[1].Value })
$expected = @($TapSelects + "GROWTH" + "VOICE") | Sort-Object
Assert-Equal (($inCode | Sort-Object) -join ",") ($expected -join ",") "The screens tapSelects() names"
if ($body -notmatch 'mScreen == SCREEN_GROWTH && mEvoReady') { throw "The growth card takes a tap only when evolution is ready" }
if ($body -notmatch 'if \(mScreen == SCREEN_VOICE\) \{ return mRepick && mBand >= 1; \}') { throw "The voice card takes a tap only when the emblem card follows" }

# Back from home, and the card stack.
if ($view -notmatch 'if \(mSwipes && mChapterState == CHAPTER_ACTIVE && !mStopped\) \{\s+mScreen = SCREEN_LEAVE;') { throw "Back from home no longer asks on a swipe watch" }
if ($view -notmatch '(?s)if \(mSwipes\) \{\s+order = \[SCREEN_HOME, SCREEN_TODAY, SCREEN_GROWTH,\s+SCREEN_TRAIL\] as') { throw "The swipe watch's card stack changed" }
if ($view -notmatch 'settings\.inputButtons & System\.BUTTON_INPUT_UP') { throw "readInputStyle no longer asks for the Up button" }

# Every hint goes through a word helper, so neither watch is told about a
# control it does not have.
$literal = @([regex]::Matches($view, '"(START|UP/DOWN|UP|DOWN|MENU|PRESS|TAP|SWIPE|HOLD) [a-z][^"]*"') | ForEach-Object { $_.Value })
if ($literal.Count -gt 0) { throw "A hint names a control outright: $($literal -join ', ')" }
$words = @{ startWord = @("PRESS", "START"); tapWord = @("TAP", "START"); pageWord = @("SWIPE", "UP/DOWN");
            upWord = @("SWIPE", "UP"); menuWord = @("HOLD", "MENU") }
foreach ($name in $words.Keys) {
    $pattern = 'function ' + $name + '\(\) as Lang\.String \{ return mSwipes \? "' + [regex]::Escape($words[$name][0]) +
               '" : "' + [regex]::Escape($words[$name][1]) + '"; \}'
    if ($view -notmatch $pattern) { throw "$name() no longer says $($words[$name] -join ' / ')" }
}

# Both watches are in the manifest, and each has its own folder and log name.
$manifest = Get-Content -LiteralPath (Join-Path $source "..\manifest.xml") -Raw
. (Join-Path $PSScriptRoot "friend-device.ps1")
foreach ($device in $FriendDevices.Keys) {
    if ($manifest -notmatch ('<iq:product id="' + $device + '"/>')) { throw "The manifest does not list $device" }
}
Assert-Equal @([regex]::Matches($manifest, '<iq:product id=')).Count $FriendDevices.Count "Every product in the manifest has a row in friend-device.ps1"

Write-Host "[pass] Friend controls: tap list, button-only screens, Back asks on a swipe watch in an effort, card stacks, START from the key, hint words, both watches listed"
