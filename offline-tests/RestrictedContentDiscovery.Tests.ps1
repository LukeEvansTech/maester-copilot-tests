#Requires -Modules Pester, Maester

BeforeAll {
    . "$PSScriptRoot/Get-OfflineResult.ps1"

    $script:savedSites = $env:COPILOT_RCD_SITES

    function Get-SiteResult {
        param([string]$Site)
        $env:COPILOT_RCD_SITES = $Site
        try {
            $results = Get-OfflineResult -TestFile 'Test-CopilotRestrictedContentDiscovery.Tests.ps1' -Command @{
                'Get-SPOSite' = {
                    [CmdletBinding()]
                    param($Identity)
                    switch ($Identity) {
                        'https://contoso.sharepoint.com/sites/hr' { [PSCustomObject]@{ RestrictContentOrgWideSearch = $true } }
                        'https://contoso.sharepoint.com/sites/finance' { [PSCustomObject]@{ RestrictContentOrgWideSearch = $true } }
                        'https://contoso.sharepoint.com/sites/open' { [PSCustomObject]@{ RestrictContentOrgWideSearch = $false } }
                        'https://contoso.sharepoint.com/sites/old' { [PSCustomObject]@{ Url = $Identity } }
                        default { throw "Cannot get site $Identity" }
                    }
                }
            }
        } finally {
            $env:COPILOT_RCD_SITES = $savedSites
        }
        $results['are all hidden from Copilot and organisation-wide search']
    }
}

Describe 'Restricted Content Discovery test' {
    It 'passes when every listed site is restricted' {
        Get-SiteResult 'https://contoso.sharepoint.com/sites/hr, https://contoso.sharepoint.com/sites/finance' | Should -Be 'Passed'
    }

    It 'fails when one listed site is not restricted' {
        Get-SiteResult 'https://contoso.sharepoint.com/sites/hr,https://contoso.sharepoint.com/sites/open' | Should -Be 'Failed'
    }

    It 'fails when the site does not report the setting' {
        Get-SiteResult 'https://contoso.sharepoint.com/sites/old' | Should -Be 'Failed'
    }

    It 'fails when a site cannot be read' {
        Get-SiteResult 'https://contoso.sharepoint.com/sites/missing' | Should -Be 'Failed'
    }

    It 'is skipped when no sites are listed' {
        Get-SiteResult '' | Should -Be 'Skipped'
    }
}
