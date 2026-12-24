#Requires -Modules Pester, Maester

BeforeDiscovery {
    $script:tag = @('Copilot', 'Purview', 'SensitivityLabels')
}

Describe 'Microsoft 365 Copilot — sensitivity labels' -Tag $script:tag {

    BeforeAll {
        # https://learn.microsoft.com/graph/api/tenantdatasecurityandgovernance-list-sensitivitylabels
        $response = Invoke-MgGraphRequest -Method GET -Uri '/v1.0/security/dataSecurityAndGovernance/sensitivityLabels'

        # A label with sublabels only groups them and cannot be applied itself, so count the sublabels.
        $script:labels = @(
            $response.value |
                Where-Object { $_.isEnabled } |
                ForEach-Object { if ($_.sublabels) { $_.sublabels } else { $_ } } |
                Where-Object { $_.isEnabled -and $_.isAppliable -ne $false } |
                Sort-Object -Property { $_.id } -Unique
        )
    }

    Context 'Sensitivity-label catalogue' {
        It 'has at least three enabled labels, not counting parent labels' {
            $script:labels.Count | Should -BeGreaterOrEqual 3 -Because 'fewer labels cannot separate public, internal and confidential content.'
        }

        It 'has at least one label that applies to files' {
            $fileLabels = @($script:labels | Where-Object { ($_.applicableTo -split ',').Trim() -contains 'file' })
            $fileLabels.Count | Should -BeGreaterOrEqual 1 -Because 'Copilot reads files, and an email-only label cannot classify them.'
        }
    }
}
