@{
    RootModule        = 'IntelFetch.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'a4f8c2e1-9b3d-4f6a-8c7e-1d2e3f4a5b6c'
    Author            = 'testskidoodle-tc'
    Description       = 'IntelFetch Rewrite — gather open-source intelligence from PowerShell.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @(
        'Invoke-IntelFetch',
        'Search-Dns',
        'Search-Ip',
        'Search-CrtSh',
        'Search-Email',
        'Search-Http',
        'Search-Wayback',
        'Search-Username'
    )
    PrivateData       = @{
        PSData = @{
            Tags         = @('OSINT', 'PowerShell', 'IntelFetch', 'Security', 'Recon')
            LicenseUri   = 'https://github.com/testskidoodle-tc/intelfetch-rewrite/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/testskidoodle-tc/intelfetch-rewrite'
            ReleaseNotes = 'Initial release: DNS, IP, crt.sh, email, HTTP, Wayback, username probes.'
        }
    }
}
