[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][ValidateSet('requirements','architecture','design-review','planning','implementation','review','verify','pr')][string]$Stage,
  [Parameter(Mandatory=$true)][ValidateSet('pending','in-review','approved','changes-requested','rejected','blocked')][string]$Status,
  [string]$Artifact,
  [string]$Approval,
  [string]$Details
)

$statePath = Join-Path $PSScriptRoot '..\docs\checkpoints\state.json'
if (-not (Test-Path -LiteralPath $statePath)) { throw "State file not found: $statePath" }

$state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
$timestamp = (Get-Date).ToUniversalTime().ToString('o')

$state.updatedAt = $timestamp
$state.currentStage = $Stage
$stageState = $state.stages.PSObject.Properties[$Stage].Value
$stageState.status = $Status
if ($PSBoundParameters.ContainsKey('Artifact')) { $stageState.artifact = $Artifact }
if ($PSBoundParameters.ContainsKey('Approval')) { $stageState.approval = $Approval }
if ($PSBoundParameters.ContainsKey('Details')) { $stageState.details = $Details }

$state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
Write-Output $statePath
