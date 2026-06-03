function Get-IntelFetchConfig {
    [CmdletBinding()]
    param()

    $paths = @(
        (Join-Path $PSScriptRoot '..\config.json'),
        (Join-Path (Get-Location) 'config.json'),
        (Join-Path $env:USERPROFILE 'Documents\IntelFetch\config.json')
    )

    $defaults = @{
        UserAgent               = 'IntelFetch-Rewrite/1.0 (OSINT; PowerShell)'
        RequestTimeoutSeconds   = 30
        ApiKeys                 = @{
            VirusTotal     = ''
            Shodan         = ''
            HaveIBeenPwned = ''
        }
    }

    foreach ($path in $paths) {
        $resolved = [System.IO.Path]::GetFullPath($path)
        if (Test-Path -LiteralPath $resolved) {
            $raw = Get-Content -LiteralPath $resolved -Raw | ConvertFrom-Json
            return [PSCustomObject]@{
                UserAgent             = if ($raw.UserAgent) { $raw.UserAgent } else { $defaults.UserAgent }
                RequestTimeoutSeconds = if ($raw.RequestTimeoutSeconds) { [int]$raw.RequestTimeoutSeconds } else { $defaults.RequestTimeoutSeconds }
                ApiKeys               = [PSCustomObject]@{
                    VirusTotal     = $raw.ApiKeys.VirusTotal
                    Shodan         = $raw.ApiKeys.Shodan
                    HaveIBeenPwned = $raw.ApiKeys.HaveIBeenPwned
                }
            }
        }
    }

    return [PSCustomObject]$defaults
}
