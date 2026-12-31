[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path $env:TEMP ('stage-run-tests-' + [guid]::NewGuid().ToString())
$scripts = Join-Path $testRoot 'scripts'
$checkpoints = Join-Path $testRoot 'docs\checkpoints'
$logger = Join-Path $scripts 'record-stage-run.ps1'

function Assert-True {
  param([string]$Name, [bool]$Condition)
  if (-not $Condition) { throw "Test '$Name' failed." }
  Write-Output "PASS $Name"
}

function Invoke-StageRun {
  param(
    [string]$Stage = 'implementation',
    [string]$RunId,
    [int]$Attempt,
    [string]$Event,
    [bool]$Transient = $false,
    [string]$ErrorType = '',
    [string]$ErrorMessage = ''
  )

  $arguments = @{
    Stage = $Stage
    RunId = $RunId
    Attempt = $Attempt
    Event = $Event
  }
  if ($Transient) { $arguments.Transient = $true }
  if ($ErrorType) { $arguments.ErrorType = $ErrorType }
  if ($ErrorMessage) { $arguments.ErrorMessage = $ErrorMessage }
  return (& $logger @arguments | ConvertFrom-Json)
}

try {
  New-Item -ItemType Directory -Path $scripts, $checkpoints -Force | Out-Null
  Copy-Item -LiteralPath (Join-Path $repositoryRoot 'scripts\record-stage-run.ps1') -Destination $logger

  $state = Get-Content -LiteralPath (Join-Path $repositoryRoot 'docs\checkpoints\state.json') -Raw |
    ConvertFrom-Json
  $state.stageRuns = @()
  foreach ($stage in @('requirements','architecture','design-review','planning','implementation','review','verify','pr')) {
    $state.stages.PSObject.Properties[$stage].Value.status = 'approved'
  }
  $state | ConvertTo-Json -Depth 20 |
    Set-Content -LiteralPath (Join-Path $checkpoints 'state.json') -Encoding UTF8

  $runId = [guid]::NewGuid().ToString()
  $started = Invoke-StageRun -RunId $runId -Attempt 1 -Event started
  Assert-True 'first attempt starts' $started.recorded
  $failed = Invoke-StageRun -RunId $runId -Attempt 1 -Event failed -Transient $true `
    -ErrorType 'HttpError' -ErrorMessage "request failed token=topsecret`nAuthorization: Basic dXNlcjp0b3BzZWNyZXQ=`nCookie: sid=cookie-secret; theme=hidden`nclient_secret=clientsecret x-api-key=keysecret access_token=accesssecret"
  Assert-True 'transient first failure permits retry' ($failed.retryAllowed -and $failed.waitSeconds -eq 5)

  $null = Invoke-StageRun -RunId $runId -Attempt 2 -Event started
  $failed = Invoke-StageRun -RunId $runId -Attempt 2 -Event failed -Transient $true `
    -ErrorType 'TimeoutError' -ErrorMessage 'network timed out'
  Assert-True 'transient second failure permits retry with longer wait' ($failed.retryAllowed -and $failed.waitSeconds -eq 15)

  $null = Invoke-StageRun -RunId $runId -Attempt 3 -Event started
  $failed = Invoke-StageRun -RunId $runId -Attempt 3 -Event failed -Transient $true `
    -ErrorType 'TimeoutError' -ErrorMessage 'network timed out'
  Assert-True 'third attempt stops retries and blocks stage' (-not $failed.retryAllowed)

  $savedState = Get-Content -LiteralPath (Join-Path $checkpoints 'state.json') -Raw | ConvertFrom-Json
  Assert-True 'all attempts are recorded in state file' ($savedState.stageRuns.Count -eq 6)
  Assert-True 'later stages are invalidated when implementation starts' (
    $savedState.stages.review.status -eq 'pending' -and
    $savedState.stages.verify.status -eq 'pending' -and
    $savedState.stages.pr.status -eq 'pending'
  )
  Assert-True 'logged error redacts credentials' (
    $savedState.stageRuns[1].error -notmatch 'topsecret|abcsecret|dXNlcjp0b3BzZWNyZXQ|cookie-secret|hidden|clientsecret|keysecret|accesssecret'
  )

  $permanentRun = [guid]::NewGuid().ToString()
  $null = Invoke-StageRun -RunId $permanentRun -Attempt 1 -Event started
  $failed = Invoke-StageRun -RunId $permanentRun -Attempt 1 -Event failed `
    -ErrorType 'PermissionError' -ErrorMessage 'permission denied'
  Assert-True 'permanent failures are not retried' (-not $failed.retryAllowed)

  $rejectedInvalidRetry = $false
  try {
    $null = Invoke-StageRun -RunId $permanentRun -Attempt 2 -Event started
  } catch {
    $rejectedInvalidRetry = $true
  }
  Assert-True 'retry after permanent failure is rejected' $rejectedInvalidRetry

  $sequenceRun = [guid]::NewGuid().ToString()
  $null = Invoke-StageRun -RunId $sequenceRun -Attempt 1 -Event started
  $null = Invoke-StageRun -RunId $sequenceRun -Attempt 1 -Event failed -Transient $true `
    -ErrorType 'TimeoutError' -ErrorMessage 'timed out'
  $rejectedSkippedAttempt = $false
  try {
    $null = Invoke-StageRun -RunId $sequenceRun -Attempt 3 -Event started
  } catch {
    $rejectedSkippedAttempt = $true
  }
  Assert-True 'skipping retry attempt is rejected' $rejectedSkippedAttempt

  $crossStageRun = [guid]::NewGuid().ToString()
  $null = Invoke-StageRun -Stage requirements -RunId $crossStageRun -Attempt 1 -Event started
  $rejectedCrossStageRun = $false
  try {
    $null = Invoke-StageRun -Stage architecture -RunId $crossStageRun -Attempt 1 -Event started
  } catch {
    $rejectedCrossStageRun = $true
  }
  Assert-True 'run ID cannot be reused across stages' $rejectedCrossStageRun
} finally {
  if (Test-Path -LiteralPath $testRoot) {
    Remove-Item -LiteralPath $testRoot -Recurse -Force
  }
}
