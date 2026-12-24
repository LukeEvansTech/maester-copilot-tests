# Restricted Content Discovery

Checks that the SharePoint sites you name are kept out of Copilot answers and organisation-wide search.

[Restricted Content Discovery](https://learn.microsoft.com/sharepoint/restricted-content-discovery) is set on each site, and Microsoft advises using it selectively. There is no tenant-wide value that is right or wrong, so you list the sites that should have it:

```powershell
$env:COPILOT_RCD_SITES = 'https://contoso.sharepoint.com/sites/hr,https://contoso.sharepoint.com/sites/finance'
```

The test fails if a listed site does not have the setting or cannot be read. It is skipped when the list is empty.

A pass means the setting is on. Search and Copilot can take time to catch up with a change, and the setting does not alter who can open the content.

## Connection

The test uses `Get-SPOSite`, so it needs `Connect-SPOService` on Windows. The SharePoint connection in Maester 3 uses PnP PowerShell and is not a substitute.

Install the module in Windows PowerShell, then import it into PowerShell 7 and connect:

```powershell
powershell.exe -NoProfile -Command "Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser"
Import-Module Microsoft.Online.SharePoint.PowerShell -UseWindowsPowerShell
Connect-SPOService -Url https://contoso-admin.sharepoint.com
```

PowerShell 7 [needs `-UseWindowsPowerShell`](https://learn.microsoft.com/powershell/sharepoint/sharepoint-online/connect-sharepoint-online). That loads the module in a Windows PowerShell process, which does not look in the PowerShell 7 module folders.

## What it replaces

Earlier versions tested Restricted SharePoint Search. Microsoft is retiring that feature and [has blocked new enablement since 31 July 2026](https://learn.microsoft.com/sharepoint/restricted-sharepoint-search).

Source: [`tests/Test-CopilotRestrictedContentDiscovery.Tests.ps1`](https://github.com/LukeEvansTech/maester-copilot-tests/blob/main/tests/Test-CopilotRestrictedContentDiscovery.Tests.ps1).
