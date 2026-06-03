function Search-Username {
    <#
    .SYNOPSIS
        Probe public profile URLs for a username (existence check via HTTP status).
    .PARAMETER Username
        Handle to search.
    .PARAMETER Sites
        Optional subset: GitHub, Reddit, Twitter, Instagram, TikTok.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Username,

        [ValidateSet('GitHub', 'Reddit', 'Twitter', 'Instagram', 'TikTok', 'All')]
        [string[]]$Sites = @('All')
    )

    begin {
        $catalog = @{
            GitHub    = 'https://github.com/{0}'
            Reddit    = 'https://www.reddit.com/user/{0}'
            Twitter   = 'https://x.com/{0}'
            Instagram = 'https://www.instagram.com/{0}/'
            TikTok    = 'https://www.tiktok.com/@{0}'
        }

        if ($Sites -contains 'All') {
            $Sites = $catalog.Keys
        }
    }

    process {
        $user = ($Username -replace '@', '').Trim()
        $timeout = (Get-IntelFetchConfig).RequestTimeoutSeconds
        $ua = (Get-IntelFetchConfig).UserAgent

        foreach ($site in $Sites) {
            $url = $catalog[$site] -f [uri]::EscapeDataString($user)
            $status = 'Unknown'
            $exists = $null

            try {
                $r = Invoke-WebRequest -Uri $url -Method Head -MaximumRedirection 0 -TimeoutSec $timeout -UseBasicParsing -Headers @{ 'User-Agent' = $ua } -ErrorAction Stop
                $status = [int]$r.StatusCode
                $exists = $status -lt 400
            }
            catch {
                if ($_.Exception.Response) {
                    $status = [int]$_.Exception.Response.StatusCode
                    $exists = $status -eq 200
                }
                else {
                    $status = $_.Exception.Message
                }
            }

            [PSCustomObject]@{
                Username = $user
                Site     = $site
                Url      = $url
                Status   = $status
                LikelyExists = $exists
            }

            Start-Sleep -Milliseconds 400
        }
    }
}
