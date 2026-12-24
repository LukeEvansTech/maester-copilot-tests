# maester-copilot-tests

Custom [Maester](https://maester.dev) tests focused on Microsoft 365 Copilot security controls.

[Maester](https://github.com/maester365/maester) is a PowerShell-based test framework for Microsoft 365 security configuration. This repository extends it with tests specific to the controls that change Copilot's blast radius:

- Sensitivity labels, including ones for files.
- Restricted Content Discovery on the SharePoint sites you choose.
- Microsoft Purview audit logging, which records `CopilotInteraction` events.

## Status

Early — public seed of an ongoing project. Tests follow the Maester custom-test convention: each `Test-*.Tests.ps1` file is a Pester test that can be discovered and executed by `Invoke-Maester`.

## Install

```powershell
Install-Module Maester, ExchangeOnlineManagement
git clone https://github.com/LukeEvansTech/maester-copilot-tests.git
cd maester-copilot-tests
```

## Run

```powershell
Import-Module Maester
Connect-ExchangeOnline
Connect-MgGraph -Scopes ((Get-MtGraphScope) + 'SensitivityLabel.Read')
Invoke-Maester -Path ./tests
```

Or include this folder alongside your existing Maester custom-tests folder and run from there.

The label test needs [`SensitivityLabel.Read`](https://learn.microsoft.com/graph/api/tenantdatasecurityandgovernance-list-sensitivitylabels), which `Connect-Maester` does not request and an administrator must consent to. That API is only available in the global Microsoft cloud.

The audit test needs Exchange Online, from the `ExchangeOnlineManagement` module, and is skipped without it.

The Restricted Content Discovery test needs a list of sites and a SharePoint Online connection. See [how to set it up](docs/docs/tests/restricted-content-discovery.md). It is skipped until you give it a list.

## Tests included

| Test file                                                | Control checked                                                                                               |
| -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `tests/Test-CopilotSensitivityLabels.Tests.ps1`          | At least three sensitivity labels are enabled, not counting parent labels, and at least one applies to files. |
| `tests/Test-CopilotAuditLogging.Tests.ps1`               | The unified audit log is recording events.                                                                    |
| `tests/Test-CopilotRestrictedContentDiscovery.Tests.ps1` | The SharePoint sites you list have Restricted Content Discovery on.                                           |

The label test does not check that the labels are published to users, or that your files carry one.

## Offline tests

`offline-tests/` runs tenant tests against made-up responses, including ones it must fail. It needs Pester 5 and Maester but no sign-in:

```powershell
Invoke-Pester ./offline-tests
```

## Contributing

PRs welcome. New tests should:

- Live in `tests/` and follow the `Test-Copilot*.Tests.ps1` naming convention.
- Use the connections shown under [Run](#run). If a test needs another Graph permission, add it there.
- Come with a file in `offline-tests/` that shows the test both passing and failing.
- Tag with `Tag` of `'Copilot'` plus the relevant Microsoft 365 area (`'Purview'`, `'SharePoint'`, `'Entra'`, etc.) so they can be selectively run.

See [CONTRIBUTING](.github/CONTRIBUTING.md).

## Licence

[MIT](LICENSE).
