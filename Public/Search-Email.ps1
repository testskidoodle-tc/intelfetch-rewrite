function Search-Email {
    <#
    .SYNOPSIS
        Basic email OSINT: format validation, domain DNS, and disposable-domain hints.
    .PARAMETER Email
        Email address to analyze.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Email
    )

    process {
        $email = $Email.Trim().ToLower()
        if ($email -notmatch '^[^@\s]+@([^@\s]+\.[^@\s]+)$') {
            Write-Error "Invalid email format: $email"
            return
        }

        $local, $domain = $email -split '@', 2
        $mx = @()
        try {
            $mx = (Resolve-DnsName -Name $domain -Type MX -ErrorAction Stop | Sort-Object Preference).NameExchange
        }
        catch {
            Write-Verbose "No MX for $domain"
        }

        $disposableDomains = @(
            'mailinator.com', 'guerrillamail.com', 'tempmail.com', '10minutemail.com',
            'yopmail.com', 'throwaway.email', 'getnada.com'
        )
        $isDisposable = $disposableDomains -contains $domain

        [PSCustomObject]@{
            Email           = $email
            LocalPart       = $local
            Domain          = $domain
            HasMx           = ($mx.Count -gt 0)
            MailExchanges   = ($mx -join ', ')
            LikelyDisposable = $isDisposable
            Notes           = if ($isDisposable) { 'Domain matches known disposable-mail list (heuristic).' } else { $null }
        }
    }
}
