function Search-CrtSh {
    <#
    .SYNOPSIS
        Certificate transparency subdomains and issuers from crt.sh.
    .PARAMETER Domain
        Domain to search (e.g. example.com).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Domain
    )

    process {
        $domain = $Domain.Trim().TrimStart('*.')
        $uri = "https://crt.sh/?q=$([uri]::EscapeDataString("%.$domain"))&output=json"
        $certs = Invoke-IntelFetchRequest -Uri $uri

        if (-not $certs) {
            Write-Warning "No certificate data for $domain"
            return
        }

        $certs |
            Select-Object -Property @{
                Name = 'Name'; Expression = { $_.name_value }
            }, issuer_name, not_before, not_after, serial_number |
            ForEach-Object {
                $names = ($_.Name -split "`n") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ -and $_ -like "*$domain" } | Select-Object -Unique
                foreach ($name in $names) {
                    [PSCustomObject]@{
                        Domain     = $domain
                        Subdomain  = $name
                        Issuer     = $_.issuer_name
                        NotBefore  = $_.not_before
                        NotAfter   = $_.not_after
                        Serial     = $_.serial_number
                    }
                }
            } |
            Sort-Object Subdomain -Unique
    }
}
