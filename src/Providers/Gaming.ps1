function Get-MinecraftProfile {
    param([string]$Username)
    $uri = "https://api.mojang.com/users/profiles/minecraft/$([uri]::EscapeDataString($Username))"
    $r = Invoke-IntelJson -Uri $uri
    if (-not $r.Ok) { return @{ found = $false } }
    $id = $r.Data.id
    $name = $r.Data.name
    $skinUri = "https://sessionserver.mojang.com/session/minecraft/profile/$id"
    $skin = Invoke-IntelJson -Uri $skinUri
    return @{
        found = $true
        uuid  = $id
        name  = $name
        skin  = if ($skin.Ok) { 'loaded' } else { 'n/a' }
    }
}

function Get-RobloxUser {
    param([string]$Username)
    $body = @{ usernames = @($Username); excludeBannedUsers = $false } | ConvertTo-Json
    $r = Invoke-IntelRequest -Uri 'https://users.roblox.com/v1/usernames/users' -Method POST -Body $body -Headers @{
        'Content-Type' = 'application/json'
        'User-Agent'   = 'IntelFetch-Rewrite'
    }
    if (-not $r.Ok) { return @{ found = $false } }
    $data = $r.Content | ConvertFrom-Json
    if (-not $data.data -or $data.data.Count -eq 0) { return @{ found = $false } }
    $u = $data.data[0]
    return @{
        found    = $true
        id       = $u.id
        name     = $u.name
        profile  = "https://www.roblox.com/users/$($u.id)/profile"
    }
}

function Get-SteamProfile {
    param([string]$Input)
    $cfg = Get-IntelConfig
    if (-not $cfg.steamApiKey) {
        return @{ error = 'Add steamApiKey to config.json (free: steamcommunity.com/dev/apikey)' }
    }
    $steamId = $null
    if ($Input -match '^\d{17}$') {
        $steamId = $Input
    } else {
        $vanity = "https://api.steampowered.com/ISteamUser/ResolveVanityURL/v1/?key=$($cfg.steamApiKey)&vanityurl=$([uri]::EscapeDataString($Input))"
        $v = Invoke-IntelJson -Uri $vanity
        if ($v.Ok -and $v.Data.response.success -eq 1) {
            $steamId = $v.Data.response.steamid
        }
    }
    if (-not $steamId) { return @{ found = $false } }
    $uri = "https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/?key=$($cfg.steamApiKey)&steamids=$steamId"
    $r = Invoke-IntelJson -Uri $uri
    if (-not $r.Ok -or -not $r.Data.response.players.Count) { return @{ found = $false } }
    $p = $r.Data.response.players[0]
    return @{
        found       = $true
        steamid     = $p.steamid
        persona     = $p.personaname
        profile     = $p.profileurl
        country     = $p.loccountrycode
        created     = if ($p.timecreated) { [DateTimeOffset]::FromUnixTimeSeconds([long]$p.timecreated).UtcDateTime.ToString('yyyy-MM-dd') } else { 'hidden' }
        lastLogoff  = if ($p.lastlogoff) { [DateTimeOffset]::FromUnixTimeSeconds([long]$p.lastlogoff).UtcDateTime.ToString('yyyy-MM-dd HH:mm') } else { 'n/a' }
    }
}

function Invoke-GamingOsint {
    param([string]$Platform, [string]$Query)
    switch ($Platform) {
        'minecraft' {
            Write-Section 'Mojang API'
            $m = Get-MinecraftProfile -Username $Query
            if ($m.found) { Write-ResultBlock @{ UUID = $m.uuid; Name = $m.name } }
            else { Write-IfLine '  Not found' $script:Muted }
        }
        'roblox' {
            Write-Section 'Roblox API'
            $rb = Get-RobloxUser -Username $Query
            if ($rb.found) { Write-ResultBlock @{ ID = $rb.id; Name = $rb.name; Profile = $rb.profile } }
            else { Write-IfLine '  Not found' $script:Muted }
        }
        'steam' {
            Write-Section 'Steam Web API'
            $st = Get-SteamProfile -Input $Query
            if ($st.error) { Write-IfLine "  $($st.error)" $script:Warn }
            elseif ($st.found) {
                Write-ResultBlock @{
                    SteamID = $st.steamid
                    Name    = $st.persona
                    URL     = $st.profile
                    Country = $st.country
                    Created = $st.created
                    'Last online' = $st.lastLogoff
                }
            } else { Write-IfLine '  Vanity URL / Steam ID not found' $script:Muted }
        }
    }
}
