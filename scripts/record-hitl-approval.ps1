[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][ValidateSet('requirements','architecture','design-review','planning','implementation','review','verify','pr')][string]$Stage,
  [Parameter(Mandatory=$true)][ValidateSet('approved','rejected','changes-requested')][string]$Status,
  [Parameter(Mandatory=$true)][string]$Human,
  [string]$Decision = '',
  [string]$Conditions = ''
)

$checkpointDir = Join-Path $PSScriptRoot '..\docs\checkpoints'
New-Item -ItemType Directory -Path $checkpointDir -Force | Out-Null

$content = @"
# Approval: $Stage
- Status: $Status
- Human: $Human
- Timestamp: $((Get-Date).ToUniversalTime().ToString('o'))
- Decision: $Decision
- Conditions: $Conditions
"@

$output = Join-Path $checkpointDir "$Stage-approval.md"
Set-Content -LiteralPath $output -Value $content -Encoding UTF8

& (Join-Path $PSScriptRoot 'set-stage-state.ps1') -Stage $Stage -Status $Status -Approval $output
Write-Output $output
