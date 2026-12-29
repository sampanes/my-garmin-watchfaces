param(
    [string]$SdkPath,
    [string]$DeveloperKey,
    [switch]$OpenFolders,
    # fr265 (default) or vivoactive6. The output is bin\friend\friend-<device>.prg.
    [string]$Device = "fr265",
    # A pet.json from read-friend.ps1: this one build brings that friend back
    # on a watch that has none (see friend-adopt.ps1).
    [string]$Adopt
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "friend-device.ps1")
$null = Get-FriendDevice $Device

$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$jungle = Join-Path $repo "garmin-pet\probes\wrist-diary\monkey.jungle"
$viewSource = Join-Path $repo "garmin-pet\probes\wrist-diary\source\WristDiaryView.mc"
$outDir = Join-Path $repo "bin\friend"
$outPrg = Join-Path $outDir "friend-$Device.prg"
$versionMatch = Select-String -LiteralPath $viewSource -Pattern 'const APP_VERSION = "([0-9]+\.[0-9]+\.[0-9]+)";' | Select-Object -First 1
if (-not $versionMatch) { throw "Could not read Friend APP_VERSION from $viewSource" }
$friendVersion = $versionMatch.Matches[0].Groups[1].Value

if (-not $SdkPath) {
    $sdkRoot = Join-Path $env:APPDATA "Garmin\ConnectIQ\Sdks"
    $sdk = Get-ChildItem -Path $sdkRoot -Directory -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if (-not $sdk) { throw "Could not find a Connect IQ SDK under $sdkRoot. Pass -SdkPath." }
    $SdkPath = $sdk.FullName
}

$monkeyc = Join-Path $SdkPath "bin\monkeyc.bat"
if (-not (Test-Path $monkeyc)) { throw "Could not find monkeyc.bat at $monkeyc" }

if (-not $DeveloperKey) {
    if ($env:MONKEYC_DEVELOPER_KEY) {
        $DeveloperKey = $env:MONKEYC_DEVELOPER_KEY
    } else {
        $DeveloperKey = Join-Path $env:USERPROFILE "MonkeyC\developer_key"
    }
}
if (-not (Test-Path $DeveloperKey)) {
    throw "Could not find developer key at $DeveloperKey. Pass -DeveloperKey or set MONKEYC_DEVELOPER_KEY."
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$adoptScript = Join-Path $PSScriptRoot "friend-adopt.ps1"
if ($Adopt) { & $adoptScript -Pet $Adopt }
$buildCode = 1
try {
    Write-Host "[build] Friend v$friendVersion for $Device -> $outPrg"
    & $monkeyc -o $outPrg -f $jungle -y $DeveloperKey -d $Device -w -l 2
    $buildCode = $LASTEXITCODE
} finally {
    # The saved friend lives in this one PRG only, never in the working tree.
    if ($Adopt) { & $adoptScript -Clear }
}
if ($buildCode -ne 0) { exit $buildCode }
Write-Host "[done] Friend v$friendVersion -> $outPrg"
if ($Adopt) {
    Write-Host "[adopt] This PRG brings a saved friend back on a watch with none. Install it, open Friend once, then install a normal build."
}

if ($OpenFolders) {
    Start-Process explorer.exe $outDir
    Start-Process explorer.exe "shell:MyComputerFolder"
}
