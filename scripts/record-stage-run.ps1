[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][ValidateSet('requirements','architecture','design-review','planning','implementation','review','verify','pr')][string]$Stage,
  [Parameter(Mandatory=$true)][string]$RunId,
  [Parameter(Mandatory=$true)][ValidateRange(1,3)][int]$Attempt,
  [Parameter(Mandatory=$true)][ValidateSet('started','failed','succeeded')][string]$Event,
  [switch]$Transient,
  [string]$ErrorType,
  [string]$ErrorMessage
)

$ErrorActionPreference = 'Stop'
$statePath = Join-Path $PSScriptRoot '..\docs\checkpoints\state.json'
$parsedRunId = [guid]::Empty
if (-not [guid]::TryParse($RunId, [ref]$parsedRunId)) {
  throw 'RunId must be a GUID.'
}
if ($Event -ne 'failed' -and ($Transient -or $ErrorType -or $ErrorMessage)) {
  throw 'Failure details are valid only for a failed event.'
}
if ($Event -eq 'failed' -and ([string]::IsNullOrWhiteSpace($ErrorType) -or [string]::IsNullOrWhiteSpace($ErrorMessage))) {
  throw 'Failed events require ErrorType and ErrorMessage.'
}
if (-not (Test-Path -LiteralPath $statePath)) {
  throw "Workflow state file not found: $statePath"
}

$state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
if ($null -eq $state.PSObject.Properties['stageRuns']) {
  $state | Add-Member -MemberType NoteProperty -Name stageRuns -Value @()
}
if ($null -eq $state.stages.PSObject.Properties[$Stage]) {
  throw "Unknown stage in workflow state: $Stage"
}

$events = @($state.stageRuns)
$runEvents = @($events | Where-Object { $_.runId -eq $RunId })
if (@($runEvents | Where-Object { $_.stage -ne $Stage }).Count -gt 0) {
  throw 'A run ID cannot be shared across stages.'
}
$lastRunEvent = if ($runEvents.Count -gt 0) { $runEvents[-1] } else { $null }

if ($Event -eq 'started') {
  if ($Attempt -eq 1) {
    if ($runEvents.Count -ne 0) { throw 'Attempt 1 requires a new run ID.' }
  } elseif (
    $null -eq $lastRunEvent -or
    $lastRunEvent.event -ne 'failed' -or
    -not $lastRunEvent.transient -or
    $lastRunEvent.attempt -ne ($Attempt - 1)
  ) {
    throw 'A retry attempt requires the previous attempt to have failed transiently.'
  }
} else {
  if (
    $null -eq $lastRunEvent -or
    $lastRunEvent.event -ne 'started' -or
    $lastRunEvent.attempt -ne $Attempt
  ) {
    throw 'A stage outcome requires a matching started attempt.'
  }
}

$timestamp = (Get-Date).ToUniversalTime().ToString('o')
$record = [ordered]@{
  runId = $RunId
  stage = $Stage
  attempt = $Attempt
  event = $Event
  transient = if ($Event -eq 'failed') { [bool]$Transient } else { $null }
  errorType = $null
  error = $null
  timestamp = $timestamp
}

$retryAllowed = $false
$waitSeconds = 0
if ($Event -eq 'failed') {
  $safeErrorType = [regex]::Replace($ErrorType, '[^A-Za-z0-9_.-]', '')
  if ([string]::IsNullOrWhiteSpace($safeErrorType)) { $safeErrorType = 'Unknown' }
  $safeError = [regex]::Replace($ErrorMessage, '(?im)^\s*(authorization|proxy-authorization|cookie|set-cookie)\s*:\s*.*$', '$1: [REDACTED]')
  $safeError = [regex]::Replace($safeError, '(?i)\b(?:Bearer|Basic)\s+[A-Za-z0-9+/_.=-]+', '[REDACTED]')
  $safeError = [regex]::Replace($safeError, '(?i)(cookie|set-cookie)\s*["'']?\s*[:=]\s*[^,\r\n]+', '$1=[REDACTED]')
  $safeError = [regex]::Replace($safeError, '(?i)(authorization|proxy-authorization|client[-_]?secret|access[-_]?token|refresh[-_]?token|password|token|secret|pat|x-api-key|api[-_]?key)\s*["'']?\s*[:=]\s*["'']?[^,"''\s;]+', '$1=[REDACTED]')
  $safeError = [regex]::Replace($safeError, '(?i)(https?://)[^/@\s:]+:[^/@\s]+@', '$1[REDACTED]@')
  $safeError = [regex]::Replace($safeError, '\b(?:gh[pousr]_[A-Za-z0-9_]{12,}|AKIA[A-Z0-9]{16}|eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,})\b', '[REDACTED]')
  $safeError = [regex]::Replace($safeError, '[\r\n\t]+', ' ')
  if ($safeError.Length -gt 500) { $safeError = $safeError.Substring(0, 500) }
  $record.errorType = $safeErrorType
  $record.error = $safeError
  $retryAllowed = [bool]$Transient -and $Attempt -lt 3
  if ($retryAllowed) {
    $waitSeconds = if ($Attempt -eq 1) { 5 } else { 15 }
  }
}

$state.stageRuns = @($events) + [pscustomobject]$record
$state.currentStage = $Stage
$state.updatedAt = $timestamp
$stageState = $state.stages.PSObject.Properties[$Stage].Value
if ($Event -eq 'started' -or $Event -eq 'succeeded' -or $retryAllowed) {
  $stageState.status = 'in-review'
} else {
  $stageState.status = 'blocked'
}

$stageOrder = @('requirements','architecture','design-review','planning','implementation','review','verify','pr')
$stageIndex = [array]::IndexOf($stageOrder, $Stage)
if ($Event -eq 'started') {
  for ($index = $stageIndex + 1; $index -lt $stageOrder.Count; $index++) {
    $laterStage = $state.stages.PSObject.Properties[$stageOrder[$index]].Value
    $laterStage.status = 'pending'
  }
}

$tempPath = Join-Path (Split-Path -Parent $statePath) ([guid]::NewGuid().ToString('N') + '.tmp')
$backupPath = $tempPath + '.bak'
try {
  $json = $state | ConvertTo-Json -Depth 20
  [System.IO.File]::WriteAllText($tempPath, $json, (New-Object System.Text.UTF8Encoding($false)))
  [System.IO.File]::Replace($tempPath, $statePath, $backupPath)
} finally {
  if (Test-Path -LiteralPath $tempPath) {
    Remove-Item -LiteralPath $tempPath -Force
  }
  if (Test-Path -LiteralPath $backupPath) {
    Remove-Item -LiteralPath $backupPath -Force
  }
}

@{
  recorded = $true
  runId = $RunId
  stage = $Stage
  attempt = $Attempt
  event = $Event
  retryAllowed = $retryAllowed
  waitSeconds = $waitSeconds
} | ConvertTo-Json -Compress
