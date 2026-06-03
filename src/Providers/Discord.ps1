function Get-DiscordSnowflakeInfo {
    param([string]$Id)
    if ($Id -notmatch '^\d{17,20}$') {
        return @{ error = 'Discord user IDs are 17–20 digit snowflakes' }
    }
    try {
        $epoch = 1420070400000
        $ms = [bigint]$Id -shr 22
        $created = [DateTimeOffset]::FromUnixTimeMilliseconds($ms + $epoch).UtcDateTime
        return @{
            id           = $Id
            createdUtc   = $created.ToString('yyyy-MM-dd HH:mm:ss')
            note         = 'Timestamp derived from snowflake (public algorithm). No profile without user token.'
        }
    } catch {
        return @{ error = 'Invalid snowflake' }
    }
}

function Invoke-DiscordOsint {
    param([string]$Input)
    $q = $Input.Trim()
    Write-Section 'Discord ID / snowflake'
    if ($q -match '^\d{17,20}$') {
        $info = Get-DiscordSnowflakeInfo -Id $q
        Write-ResultBlock $info
        Write-IfLine ''
        Write-IfLine '  Discord has no public user lookup API. Profile data requires authorization.' $script:Muted
        Write-IfLine '  Use Discord ID only for snowflake metadata and your own lawful investigations.' $script:Muted
    } else {
        Write-IfLine '  Enter a numeric Discord user ID (snowflake), not a username.' $script:Warn
        Write-IfLine '  Usernames are not globally unique and are not exposed via a free public API.' $script:Muted
    }
}
