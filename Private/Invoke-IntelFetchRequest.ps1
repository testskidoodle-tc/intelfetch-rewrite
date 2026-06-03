function Invoke-IntelFetchRequest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Uri,

        [ValidateSet('Get', 'Head')]
        [string]$Method = 'Get',

        [hashtable]$Headers,

        [object]$Body
    )

    $config = Get-IntelFetchConfig
    $params = @{
        Uri             = $Uri
        Method          = $Method
        TimeoutSec      = $config.RequestTimeoutSeconds
        UseBasicParsing = $true
        ErrorAction     = 'Stop'
        Headers         = @{
            'User-Agent' = $config.UserAgent
        }
    }

    if ($Headers) {
        foreach ($key in $Headers.Keys) {
            $params.Headers[$key] = $Headers[$key]
        }
    }

    if ($Body) {
        $params.Body = ($Body | ConvertTo-Json -Compress)
        $params.ContentType = 'application/json'
        $params.Method = 'Post'
    }

    try {
        return Invoke-RestMethod @params
    }
    catch {
        $status = $_.Exception.Response.StatusCode.value__
        $message = $_.Exception.Message
        Write-Error "Request failed ($status): $message"
    }
}
