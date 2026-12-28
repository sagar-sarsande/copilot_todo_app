[CmdletBinding()]
param()

$statePath = Join-Path $PSScriptRoot '..\docs\checkpoints\state.json'
if (-not (Test-Path -LiteralPath $statePath)) {
    Write-Error "Workflow state file not found: $statePath"
    exit 1
}

$state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
Write-Output ("Current stage: " + $state.currentStage)

foreach ($stageName in @('requirements','architecture','design-review','planning','implementation','review','verify','pr')) {
    $stage = $state.stages.PSObject.Properties[$stageName].Value
    $approvalPath = Join-Path $PSScriptRoot "..\docs\checkpoints\$stageName-approval.md"
    $approvalStatus = "not recorded"

    if (Test-Path -LiteralPath $approvalPath) {
        $approvalText = Get-Content -LiteralPath $approvalPath -Raw
        if ($approvalText -match '(approved|rejected|changes-requested)') {
            $approvalStatus = $Matches[1]
        }
    }

    Write-Output ("{0}: {1}; approval: {2}" -f $stageName, $stage.status, $approvalStatus)
}
