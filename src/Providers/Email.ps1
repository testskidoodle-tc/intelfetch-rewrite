function Get-GravatarProfile {
    param([string]$Email)
    $hash = [BitConverter]::ToString(
        [System.Security.Cryptography.MD5]::Create().ComputeHash(
            [Text.Encoding]::UTF8.GetBytes($Email.Trim().ToLower())
        )
    ).Replace('-', '').ToLower()
    $uri = "https://www.gravatar.com/$hash.json"
    $r = Invoke-IntelJson -Uri $uri
    if (-not $r.Ok) { return @{ found = $false; hash = $hash } }
    $entry = $r.Data.entry[0]
    return @{
        found      = $true
        hash       = $hash
        name       = $entry.displayName
        username   = $entry.preferredUsername
        profile    = $entry.profileUrl
        avatar     = "https://www.gravatar.com/avatar/$hash"
        accounts   = ($entry.accounts | ForEach-Object { "$($_.domain): $($_.username)" }) -join '; '
    }
}

function Get-EmailRep {
    param([string]$Email)
    $key = (Get-IntelConfig).emailRepKey
    $headers = @{ 'User-Agent' = 'IntelFetch-Rewrite/1.0' }
    if ($key) { $headers['Key'] = $key }
    $uri = "https://emailrep.io/$([uri]::EscapeDataString($Email))"
    $r = Invoke-IntelJson -Uri $uri -Headers $headers
    if (-not $r.Ok) {
        return @{ error = 'EmailRep unavailable (rate limit or key required). See emailrep.io' }
    }
    $d = $r.Data
    return @{
        reputation = $d.reputation
        suspicious = $d.suspicious
        references = $d.references
        details    = ($d.details | ConvertTo-Json -Compress -Depth 3)
    }
}

function Get-EmailMx {
    param([string]$Email)
    $domain = ($Email -split '@')[-1]
    if (-not $domain) { return @{ error = 'Invalid email' } }
    try {
        $mx = Resolve-DnsName -Name $domain -Type MX -ErrorAction Stop |
            Sort-Object Preference |
            Select-Object -First 5 -ExpandProperty NameExchange
        return @{ domain = $domain; mx = ($mx -join ', ') }
    } catch {
        return @{ domain = $domain; mx = 'none or lookup failed' }
    }
}

function Get-HibpBreaches {
    param([string]$Email)
    $key = (Get-IntelConfig).hibpApiKey
    if (-not $key) {
        return @{ note = 'Add hibpApiKey to config.json (free at haveibeenpwned.com/API/Key)' }
    }
    $uri = "https://haveibeenpwned.com/api/v3/breachedaccount/$([uri]::EscapeDataString($Email))?truncateResponse=false"
    $headers = @{
        'hibp-api-key' = $key
        'User-Agent'   = 'IntelFetch-Rewrite'
    }
    $r = Invoke-IntelRequest -Uri $uri -Headers $headers
    if ($r.Status -eq 404) { return @{ breaches = 'none known' } }
    if (-not $r.Ok) { return @{ error = "HIBP error ($($r.Status))" } }
    $data = $r.Content | ConvertFrom-Json
    $names = $data | ForEach-Object { $_.Name }
    return @{ breaches = ($names -join ', '); count = $names.Count }
}

function Invoke-EmailOsint {
    param([string]$Email)
    $results = [ordered]@{}
    Write-Section 'Gravatar (public profile)'
    $g = Get-GravatarProfile -Email $Email
    $results['Gravatar'] = if ($g.found) { 'found' } else { 'not found' }
    Write-ResultBlock @{
        Status   = $results['Gravatar']
        Name     = $g.name
        Username = $g.username
        Profile  = $g.profile
        Accounts = $g.accounts
    }

    Write-Section 'EmailRep (reputation)'
    $er = Get-EmailRep -Email $Email
    if ($er.error) { Write-IfLine "  $($er.error)" $script:Warn }
    else {
        Write-ResultBlock @{
            Reputation = $er.reputation
            Suspicious = $er.suspicious
            References = $er.references
        }
    }

    Write-Section 'DNS / MX'
    $mx = Get-EmailMx -Email $Email
    Write-ResultBlock @{ Domain = $mx.domain; 'MX records' = $mx.mx }

    Write-Section 'Have I Been Pwned (breaches)'
    $hibp = Get-HibpBreaches -Email $Email
    Write-ResultBlock $hibp
}
