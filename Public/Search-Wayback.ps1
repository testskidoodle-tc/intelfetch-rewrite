function Search-Wayback {
    <#
    .SYNOPSIS
        Check Internet Archive snapshots for a URL.
    .PARAMETER Url
        Page URL to look up.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Url
    )

    process {
        $url = $Url.Trim()
        if ($url -notmatch '^https?://') {
            $url = "https://$url"
        }

        $api = "https://archive.org/wayback/available?url=$([uri]::EscapeDataString($url))"
        $data = Invoke-IntelFetchRequest -Uri $api

        if (-not $data.archived_snapshots.closest.available) {
            Write-Warning "No archived snapshot found for $url"
            return [PSCustomObject]@{
                Url       = $url
                Available = $false
            }
        }

        $snap = $data.archived_snapshots.closest
        [PSCustomObject]@{
            Url         = $url
            Available   = $true
            SnapshotUrl = $snap.url
            Timestamp   = $snap.timestamp
            Status      = $snap.status
        }
    }
}
