function Search-Dns {
    <#
    .SYNOPSIS
        Resolve DNS records for a hostname using the local resolver.
    .PARAMETER Domain
        Domain or hostname to look up.
    .PARAMETER RecordType
        DNS record types to query (A, AAAA, MX, NS, TXT, CNAME, SOA, PTR).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Domain,

        [ValidateSet('A', 'AAAA', 'MX', 'NS', 'TXT', 'CNAME', 'SOA', 'PTR', 'All')]
        [string[]]$RecordType = @('A', 'AAAA', 'MX', 'NS', 'TXT', 'CNAME')
    )

    begin {
        if ($RecordType -contains 'All') {
            $RecordType = @('A', 'AAAA', 'MX', 'NS', 'TXT', 'CNAME', 'SOA')
        }
    }

    process {
        $domain = $Domain.Trim().TrimEnd('.')
        $results = [System.Collections.Generic.List[object]]::new()

        foreach ($type in $RecordType) {
            try {
                $answers = Resolve-DnsName -Name $domain -Type $type -ErrorAction Stop
                foreach ($answer in $answers) {
                    if ($answer.NameHost -or $answer.IPAddress -or $answer.Strings) {
                        $results.Add([PSCustomObject]@{
                            Domain     = $domain
                            RecordType = $type
                            Name       = $answer.Name
                            Data       = if ($answer.IPAddress) { $answer.IPAddress }
                                         elseif ($answer.NameHost) { $answer.NameHost }
                                         elseif ($answer.Strings) { ($answer.Strings -join '; ') }
                                         else { $answer.Type }
                            TTL        = $answer.TTL
                        })
                    }
                }
            }
            catch {
                Write-Verbose "No $type records for $domain : $($_.Exception.Message)"
            }
        }

        if ($results.Count -eq 0) {
            Write-Warning "No DNS records returned for $domain"
            return
        }

        return $results
    }
}
