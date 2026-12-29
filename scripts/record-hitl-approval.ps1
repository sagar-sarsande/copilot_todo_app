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

if (-not [Environment]::UserInteractive) {
  throw 'Approval requires an interactive human confirmation; automated agent execution is not allowed.'
}
if ($Human -match '^(Human|test|unknown|automated|agent)$') {
  throw 'Approval Human value must identify a real human, not a generic agent or test identifier.'
}
$confirmation = Read-Host "Type APPROVE:$Stage to approve this stage"
if ($confirmation -ne "APPROVE:$Stage") {
  throw "Approval cancelled: exact confirmation APPROVE:$Stage was not provided."
}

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
