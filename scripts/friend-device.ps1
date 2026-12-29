# The watches Friend is built for, dot-sourced by build-friend.ps1,
# install-friend.ps1 and read-friend.ps1.
#
# Name:  what Windows calls the watch under "This PC" (a -like pattern).
# Data:  where reads of that watch land under bin\. Each watch has its own
#        folder: the archive merges rows by timestamp, so two wearers must
#        never share one.
# Logs:  the log basenames Friend may write to on that watch, newest first.
#        Garmin names the log (and the saved data) after the file name the app
#        was first sideloaded under, and keeps that name while the app id in
#        the manifest stays the same: the FR265 still logs to wrist-diary-fr265
#        from before the PRG was called friend-fr265. A fresh install logs
#        under the PRG's own name.
$FriendDevices = [ordered]@{
    fr265 = @{
        Name = "Forerunner 265"
        Data = "friend"
        Logs = @("wrist-diary-fr265", "friend-fr265")
    }
    vivoactive6 = @{
        Name = "*voactive 6*"
        Data = "friend-vivoactive6"
        Logs = @("friend-vivoactive6")
    }
}

function Get-FriendDevice([string]$Device) {
    if (-not $FriendDevices.Contains($Device)) {
        throw "Unknown device '$Device'. Known: $($FriendDevices.Keys -join ', ')."
    }
    return $FriendDevices[$Device]
}

# The connected watch as a shell item. $Name may be a -like pattern.
function Find-FriendWatch($Shell, [string]$Name) {
    $found = @($Shell.Namespace(17).Items() | Where-Object { $_.Name -like $Name })
    if ($found.Count -eq 0) {
        $seen = @($Shell.Namespace(17).Items() | ForEach-Object { $_.Name }) -join ", "
        throw "No connected watch matches '$Name'. This PC shows: $seen. Pass -DeviceName with the watch's name as shown there."
    }
    if ($found.Count -gt 1) {
        throw "More than one device matches '$Name': $(@($found | ForEach-Object { $_.Name }) -join ', '). Pass -DeviceName with the exact name."
    }
    return $found[0]
}
