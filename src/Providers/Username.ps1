$script:UsernameSites = @(
    @{ Name = 'GitHub';    Url = 'https://github.com/{0}' }
    @{ Name = 'GitLab';    Url = 'https://gitlab.com/{0}' }
    @{ Name = 'Reddit';    Url = 'https://www.reddit.com/user/{0}' }
    @{ Name = 'Twitter/X'; Url = 'https://x.com/{0}' }
    @{ Name = 'Instagram'; Url = 'https://www.instagram.com/{0}/' }
    @{ Name = 'TikTok';    Url = 'https://www.tiktok.com/@{0}' }
    @{ Name = 'Pinterest'; Url = 'https://www.pinterest.com/{0}/' }
    @{ Name = 'Medium';    Url = 'https://medium.com/@{0}' }
    @{ Name = 'Dev.to';    Url = 'https://dev.to/{0}' }
    @{ Name = 'Hacker News'; Url = 'https://news.ycombinator.com/user?id={0}' }
    @{ Name = 'Steam (custom URL)'; Url = 'https://steamcommunity.com/id/{0}' }
    @{ Name = 'Spotify';   Url = 'https://open.spotify.com/user/{0}' }
    @{ Name = 'SoundCloud'; Url = 'https://soundcloud.com/{0}' }
    @{ Name = 'Twitch';    Url = 'https://www.twitch.tv/{0}' }
    @{ Name = 'Keybase';   Url = 'https://keybase.io/{0}' }
)

function Get-GitHubUser {
    param([string]$Username)
    $uri = "https://api.github.com/users/$([uri]::EscapeDataString($Username))"
    $r = Invoke-IntelJson -Uri $uri -Headers @{ 'User-Agent' = 'IntelFetch-Rewrite' }
    if (-not $r.Ok) { return @{ found = $false } }
    $d = $r.Data
    return @{
        found     = $true
        name      = $d.name
        bio       = $d.bio
        location  = $d.location
        company   = $d.company
        blog      = $d.blog
        created   = $d.created_at
        publicRepos = $d.public_repos
        url       = $d.html_url
    }
}

function Get-RedditUser {
    param([string]$Username)
    $uri = "https://www.reddit.com/user/$([uri]::EscapeDataString($Username))/about.json"
    $r = Invoke-IntelJson -Uri $uri -Headers @{ 'User-Agent' = 'IntelFetch-Rewrite/1.0' }
    if (-not $r.Ok) { return @{ found = $false } }
    $d = $r.Data.data
    if ($d.is_suspended) { return @{ found = $false; note = 'suspended' } }
    return @{
        found    = $true
        karma    = "$($d.link_karma) link / $($d.comment_karma) comment"
        created  = [DateTimeOffset]::FromUnixTimeSeconds([long]$d.created_utc).UtcDateTime.ToString('yyyy-MM-dd')
        verified = $d.has_verified_email
    }
}

function Invoke-UsernameOsint {
    param([string]$Username)
    $u = $Username.Trim().TrimStart('@')

    Write-Section 'GitHub API'
    $gh = Get-GitHubUser -Username $u
    if ($gh.found) {
        Write-ResultBlock @{
            Name     = $gh.name
            Bio      = $gh.bio
            Location = $gh.location
            Company  = $gh.company
            Blog     = $gh.blog
            Since    = $gh.created
            Repos    = $gh.publicRepos
            URL      = $gh.url
        }
    } else { Write-IfLine '  Not found on GitHub' $script:Muted }

    Write-Section 'Reddit API'
    $rd = Get-RedditUser -Username $u
    if ($rd.found) {
        Write-ResultBlock @{ Karma = $rd.karma; Created = $rd.created; 'Verified email' = $rd.verified }
    } else { Write-IfLine '  Not found on Reddit' $script:Muted }

    Write-Section 'Profile URL probe (public pages)'
    Write-IfLine '  Checking platforms — only public HTTP responses.' $script:Muted
    Write-Host ''
    foreach ($site in $script:UsernameSites) {
        $url = $site.Url -f [uri]::EscapeDataString($u)
        $status = Test-ProfileUrl -Url $url
        $color = switch ($status) {
            'found'     { $script:Good }
            'not found' { $script:Muted }
            'blocked'   { $script:Warn }
            default     { $script:Bad }
        }
        Write-Host ('  {0,-22}' -f $site.Name) -NoNewline -ForegroundColor $script:Muted
        Write-Host $status -ForegroundColor $color
        Start-Sleep -Milliseconds 350
    }
}
