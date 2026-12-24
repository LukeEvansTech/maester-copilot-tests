#Requires -Modules Pester, Maester

BeforeAll {
    . "$PSScriptRoot/Get-OfflineResult.ps1"

    function Get-LabelResult {
        param([hashtable[]]$Label)
        $response = @{ value = $Label }
        $graph = {
            param($Method, $Uri)
            if ("$Method $Uri" -ne 'GET /v1.0/security/dataSecurityAndGovernance/sensitivityLabels') {
                throw "Unexpected Graph call: $Method $Uri"
            }
            $response
        }.GetNewClosure()
        Get-OfflineResult -TestFile 'Test-CopilotSensitivityLabels.Tests.ps1' -Command @{ 'Invoke-MgGraphRequest' = $graph }
    }

    function Get-FakeLabel {
        param([string]$Id, [string]$ApplicableTo = 'email,file', [bool]$Enabled = $true, [hashtable[]]$Sublabel = @())
        @{ id = $Id; name = $Id; isEnabled = $Enabled; applicableTo = $ApplicableTo; sublabels = $Sublabel }
    }

    $script:count = 'has at least three enabled labels, not counting parent labels'
    $script:files = 'has at least one label that applies to files'
}

Describe 'Sensitivity label test' {
    It 'passes with three labels that apply to files' {
        $result = Get-LabelResult (Get-FakeLabel a), (Get-FakeLabel b), (Get-FakeLabel c)
        $result[$count] | Should -Be 'Passed'
        $result[$files] | Should -Be 'Passed'
    }

    It 'counts sublabels and not their parent' {
        $two = Get-FakeLabel parent -Sublabel (Get-FakeLabel a), (Get-FakeLabel b)
        (Get-LabelResult $two)[$count] | Should -Be 'Failed'
        (Get-LabelResult $two, (Get-FakeLabel c))[$count] | Should -Be 'Passed'
    }

    It 'counts a sublabel once when it is also listed on its own' {
        $child = Get-FakeLabel b
        (Get-LabelResult (Get-FakeLabel parent -Sublabel (Get-FakeLabel a), $child), $child)[$count] | Should -Be 'Failed'
    }

    It 'fails when a label is switched off' {
        $off = Get-FakeLabel c -Enabled $false
        (Get-LabelResult (Get-FakeLabel a), (Get-FakeLabel b), $off)[$count] | Should -Be 'Failed'
        (Get-LabelResult (Get-FakeLabel parent -Sublabel (Get-FakeLabel a), (Get-FakeLabel b), $off))[$count] | Should -Be 'Failed'
    }

    It 'ignores a label that says it cannot be applied' {
        $group = Get-FakeLabel group
        $group.isAppliable = $false
        (Get-LabelResult (Get-FakeLabel a), (Get-FakeLabel b), $group)[$count] | Should -Be 'Failed'
    }

    It 'ignores what the parent applies to' {
        $parent = Get-FakeLabel parent 'email,file' -Sublabel (Get-FakeLabel a 'email'), (Get-FakeLabel b 'email')
        (Get-LabelResult $parent)[$files] | Should -Be 'Failed'
    }

    It 'fails when no label applies to files' {
        $result = Get-LabelResult (Get-FakeLabel a 'email'), (Get-FakeLabel b 'email'), (Get-FakeLabel c 'teamwork')
        $result[$files] | Should -Be 'Failed'
    }

    It 'fails when the tenant has no labels' {
        $result = Get-LabelResult @()
        $result[$count] | Should -Be 'Failed'
        $result[$files] | Should -Be 'Failed'
    }

    It 'puts back the command it replaced' {
        try {
            Set-Item -Path Function:\global:Invoke-MgGraphRequest -Value { 'original' }
            Get-LabelResult (Get-FakeLabel a)
            Invoke-MgGraphRequest -Uri '/' | Should -Be 'original'
        } finally {
            Remove-Item -Path Function:\Invoke-MgGraphRequest
        }
    }
}
