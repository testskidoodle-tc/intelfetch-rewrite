function Search-Ip {
    <#
    .SYNOPSIS
        Geolocation and network context for an IPv4 or IPv6 address.
    .PARAMETER Address
        IP address to investigate.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Address
    )

    process {
        $ip = $Address.Trim()
        if ($ip -notmatch '^(?:\d{1,3}\.){3}\d{1,3}$|^[0-9a-fA-F:]+$') {
            Write-Error "Invalid IP address: $ip"
            return
        }

        $encoded = [uri]::EscapeDataString($ip)
        $data = Invoke-IntelFetchRequest -Uri "http://ip-api.com/json/$encoded"

        if ($data.status -ne 'success') {
            Write-Error "Lookup failed: $($data.message)"
            return
        }

        $reverse = $null
        try {
            $ptr = Resolve-DnsName -Name $data.query -Type PTR -ErrorAction Stop | Select-Object -First 1
            $reverse = $ptr.NameHost
        }
        catch {
            $reverse = $null
        }

        [PSCustomObject]@{
            IP        = $data.query
            Country   = $data.country
            Region    = $data.regionName
            City      = $data.city
            ISP       = $data.isp
            Org       = $data.org
            ASN       = $data.as
            Reverse   = $reverse
            Latitude  = $data.lat
            Longitude = $data.lon
            Timezone  = $data.timezone
        }
    }
}
