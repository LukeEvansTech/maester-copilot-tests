# Sensitivity labels

Checks that the tenant has at least three enabled sensitivity labels, and that at least one of them applies to files. A label with sublabels only groups them, so its sublabels are counted and it is not.

It reads the label list only. It does not check that the labels are published to users, or that any file carries one.

## Permission

`SensitivityLabel.Read`, which `Connect-Maester` does not request. With a delegated sign-in the list may cover only the labels published to that account. See the [Graph API page](https://learn.microsoft.com/graph/api/tenantdatasecurityandgovernance-list-sensitivitylabels).

Source: [`tests/Test-CopilotSensitivityLabels.Tests.ps1`](https://github.com/LukeEvansTech/maester-copilot-tests/blob/main/tests/Test-CopilotSensitivityLabels.Tests.ps1).
