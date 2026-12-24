# Audit logging

Checks that the unified audit log is recording. `CopilotInteraction` events are written there, so there is no Copilot audit trail while it is off.

The test reads `UnifiedAuditLogIngestionEnabled` from `Get-AdminAuditLogConfig`. It does not look for Copilot events, so a pass does not show that any have arrived.

## Connection

Exchange Online. The test is skipped without it. Security & Compliance PowerShell is not a substitute, because [it always reports the setting as `False`](https://learn.microsoft.com/purview/audit-log-enable-disable).

Source: [`tests/Test-CopilotAuditLogging.Tests.ps1`](https://github.com/LukeEvansTech/maester-copilot-tests/blob/main/tests/Test-CopilotAuditLogging.Tests.ps1).
