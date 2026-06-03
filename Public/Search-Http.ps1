function Search-Http {
    <#
    .SYNOPSIS
        Fetch HTTP response metadata for a URL or hostname.
    .PARAMETER Target
        URL or hostname (https assumed when scheme omitted).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Target
    )

    process {
        $target = $Target.Trim()
        if ($target -notmatch '^https?://') {
            $target = "https://$target"
        }

        try {
            $response = Invoke-WebRequest -Uri $target -Method Head -MaximumRedirection 5 -TimeoutSec (Get-IntelFetchConfig).RequestTimeoutSeconds -UseBasicParsing -ErrorAction Stop
        }
        catch {
            if ($_.Exception.Response) {
                $response = $_.Exception.Response
            }
            else {
                Write-Error $_.Exception.Message
                return
            }
        }

        $headers = @{}
        if ($response.Headers) {
            foreach ($key in $response.Headers.Keys) {
                $headers[$key] = $response.Headers[$key] -join ', '
            }
        }

        [PSCustomObject]@{
            Url           = $target
            StatusCode    = [int]$response.StatusCode
            FinalUri      = if ($response.BaseResponse.ResponseUri) { $response.BaseResponse.ResponseUri.AbsoluteUri } else { $target }
            Server        = $headers['Server']
            ContentType   = $headers['Content-Type']
            SecurityHeaders = [PSCustomObject]@{
                StrictTransportSecurity = $headers['Strict-Transport-Security']
                ContentSecurityPolicy   = $headers['Content-Security-Policy']
                XContentTypeOptions     = $headers['X-Content-Type-Options']
                XFrameOptions           = $headers['X-Frame-Options']
            }
            AllHeaders    = $headers
        }
    }
}
