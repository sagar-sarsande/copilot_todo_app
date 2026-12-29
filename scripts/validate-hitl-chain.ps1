[CmdletBinding()]
param()

$stages = @('requirements','architecture','design-review','planning','implementation','review','verify','pr')
$checkpointDir = Join-Path $PSScriptRoot '..\docs\checkpoints'

$errors = @()
foreach ($stage in $stages) {
  $path = Join-Path $checkpointDir "$stage-approval.md"
  if (Test-Path -LiteralPath $path) {
    $text = Get-Content -LiteralPath $path -Raw
    if ($text -notmatch '(?m)^- Status:\s*approved\s*\r?$') {
      $errors += ($stage + ': approval is not approved')
    }
  } else {
    $errors += ($stage + ': missing approval')
  }
}

if ($errors.Count -gt 0) {
  $errors | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output 'HITL chain: all stages approved'
