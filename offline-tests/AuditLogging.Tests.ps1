#Requires -Modules Pester, Maester

BeforeAll {
    . "$PSScriptRoot/Get-OfflineResult.ps1"

    # Each connection imports its own module, as the real ones do. The last one wins a plain command name.
    function Get-AuditResult {
        param([string[]]$ConnectedTo, [bool]$Enabled)
        $connected = $ConnectedTo
        $connections = foreach ($service in $connected) {
            $isCompliance = $service -eq 'SecurityCompliance'
            $config = [PSCustomObject]@{ UnifiedAuditLogIngestionEnabled = $Enabled -and -not $isCompliance }
            New-Module -Name "tmpEXO_$service" -ArgumentList $config -ScriptBlock {
                $config = $args[0]
                function Get-AdminAuditLogConfig { $config }
            } | Import-Module -Global -Force
            [PSCustomObject]@{ State = 'Connected'; IsEopSession = $isCompliance; ModuleName = "/tmp/tmpEXO_$service" }
        }

        try {
            $results = Get-OfflineResult -TestFile 'Test-CopilotAuditLogging.Tests.ps1' -Command @{
                'Test-MtConnection'         = { param($Service) $Service -in $connected }.GetNewClosure()
                'Get-ConnectionInformation' = { $connections }.GetNewClosure()
            }
            $results['is recording events']
        } finally {
            Remove-Module -Name 'tmpEXO_*' -Force
        }
    }
}

Describe 'Audit logging test' {
    It 'passes when the audit log is recording' {
        Get-AuditResult -ConnectedTo ExchangeOnline -Enabled $true | Should -Be 'Passed'
    }

    It 'fails when the audit log is off' {
        Get-AuditResult -ConnectedTo ExchangeOnline -Enabled $false | Should -Be 'Failed'
    }

    It 'reads Exchange Online when Security & Compliance PowerShell connected last' {
        Get-AuditResult -ConnectedTo ExchangeOnline, SecurityCompliance -Enabled $true | Should -Be 'Passed'
    }

    It 'is skipped when only Security & Compliance PowerShell is connected' {
        Get-AuditResult -ConnectedTo SecurityCompliance -Enabled $true | Should -Be 'Skipped'
    }
}
