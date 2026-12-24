#Requires -Modules Pester, Maester

function Get-OfflineResult {
    <#
    .SYNOPSIS
        Runs one Copilot test file against fake tenant commands and returns each test's result by name.

    .PARAMETER TestFile
        File name under tests/.

    .PARAMETER Command
        Script blocks to run in place of tenant commands, keyed by command name. A global function
        wins over a module cmdlet, so the test file runs unchanged. The originals are put back after.
    #>
    param(
        [Parameter(Mandatory)][string]$TestFile,
        [Parameter(Mandatory)][hashtable]$Command
    )

    $original = @{}
    foreach ($name in $Command.Keys) {
        # Keep the script block: the function object itself changes when it is overwritten.
        $original[$name] = (Get-Item -Path "Function:\$name" -ErrorAction Ignore).ScriptBlock
        Set-Item -Path "Function:\global:$name" -Value $Command[$name]
    }

    try {
        $configuration = New-PesterConfiguration
        $configuration.Run.Path = "$PSScriptRoot/../tests/$TestFile"
        $configuration.Run.PassThru = $true
        $configuration.Output.Verbosity = 'None'
        $run = Invoke-Pester -Configuration $configuration
    } finally {
        foreach ($name in $Command.Keys) {
            if ($original[$name]) {
                Set-Item -Path "Function:\global:$name" -Value $original[$name]
            } else {
                Remove-Item -Path "Function:\$name"
            }
        }
    }

    $results = @{}
    foreach ($test in $run.Tests) { $results[$test.Name] = $test.Result }
    if ($results.Count -eq 0) { throw "No tests ran in $TestFile" }
    $results
}
