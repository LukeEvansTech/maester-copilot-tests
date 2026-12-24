#Requires -Modules Pester, Maester

BeforeDiscovery {
    $script:tag = @('Copilot', 'Purview', 'AuditLogging')
}

Describe 'Microsoft 365 Copilot — Purview audit logging' -Tag $script:tag {

    Context 'Unified audit log' {
        It 'is recording events' {
            # Only Exchange Online reports this. Security & Compliance PowerShell always says False:
            # https://learn.microsoft.com/purview/audit-log-enable-disable
            if (-not (Test-MtConnection ExchangeOnline)) {
                Set-ItResult -Skipped -Because 'it needs a connection to Exchange Online.'
                return
            }

            # With both services connected, the plain command name runs whichever connected last.
            $exchange = Get-ConnectionInformation |
                Where-Object { $_.State -eq 'Connected' -and -not $_.IsEopSession } |
                Select-Object -Last 1
            $module = Split-Path -Path $exchange.ModuleName -Leaf
            $config = & "$module\Get-AdminAuditLogConfig"

            $config.UnifiedAuditLogIngestionEnabled |
                Should -BeTrue -Because 'CopilotInteraction events are written to the unified audit log, and nothing is recorded while it is off.'
        }
    }
}
