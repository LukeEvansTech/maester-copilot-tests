#Requires -Modules Pester, Maester

BeforeDiscovery {
    $script:tag = @('Copilot', 'SharePoint', 'RestrictedContentDiscovery')
}

Describe 'Microsoft 365 Copilot — Restricted Content Discovery' -Tag $script:tag {

    Context 'Sites listed in COPILOT_RCD_SITES' {
        It 'are all hidden from Copilot and organisation-wide search' {
            $sites = @("$env:COPILOT_RCD_SITES" -split ',' | ForEach-Object Trim | Where-Object { $_ })
            if ($sites.Count -eq 0) {
                Set-ItResult -Skipped -Because 'COPILOT_RCD_SITES lists no sites. The setting is per site, so there is no tenant-wide value to check.'
                return
            }

            # https://learn.microsoft.com/sharepoint/restricted-content-discovery
            $unrestricted = @($sites | Where-Object {
                    (Get-SPOSite -Identity $_ -ErrorAction Stop).RestrictContentOrgWideSearch -ne $true
                })
            $unrestricted | Should -BeNullOrEmpty -Because 'each listed site is meant to stay out of Copilot answers until its permissions are reviewed.'
        }
    }
}
