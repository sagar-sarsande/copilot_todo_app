[CmdletBinding()]
param()

$payloadText = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($payloadText)) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: pre-tool payload is empty, so the operation cannot be inspected.' } | ConvertTo-Json -Compress
  exit 0
}

try {
  $payload = $payloadText | ConvertFrom-Json
} catch {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: pre-tool payload is invalid JSON, so the operation cannot be inspected.' } | ConvertTo-Json -Compress
  exit 0
}

$toolName = if ($payload.toolName) { $payload.toolName } elseif ($payload.tool_name) { $payload.tool_name } else { $null }
$hasToolArgs = $null -ne $payload.PSObject.Properties['toolArgs']
$hasToolInput = $null -ne $payload.PSObject.Properties['tool_input']
$rawToolArgs = if ($hasToolArgs) { $payload.toolArgs } elseif ($hasToolInput) { $payload.tool_input } else { $null }
if ($toolName -isnot [string] -or [string]::IsNullOrWhiteSpace($toolName)) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: tool name is missing or invalid, so the operation cannot be inspected.' } | ConvertTo-Json -Compress
  exit 0
}

$validArgumentType = (
  $rawToolArgs -is [string] -or
  $rawToolArgs -is [System.Collections.IDictionary] -or
  $rawToolArgs -is [System.Management.Automation.PSCustomObject] -or
  $rawToolArgs -is [System.Array]
)
if (-not $validArgumentType -or
    ($rawToolArgs -is [string] -and [string]::IsNullOrWhiteSpace($rawToolArgs)) -or
    ($rawToolArgs -is [System.Collections.IDictionary] -and $rawToolArgs.Count -eq 0) -or
    ($rawToolArgs -is [System.Management.Automation.PSCustomObject] -and @($rawToolArgs.PSObject.Properties).Count -eq 0) -or
    ($rawToolArgs -is [System.Array] -and $rawToolArgs.Length -eq 0)) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: tool name or arguments are missing, so the operation cannot be inspected.' } | ConvertTo-Json -Compress
  exit 0
}
$toolArgs = $rawToolArgs | ConvertTo-Json -Depth 8 -Compress
if ($toolArgs -eq '{}' -or $toolArgs -eq '[]') {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: tool arguments are empty, so the operation cannot be inspected.' } | ConvertTo-Json -Compress
  exit 0
}

$readOnlyGitHubTool = $toolName -match '(?i)^(github-mcp-server-(get_|list_|search_|list-copilot))'
$githubMutationTool = $toolName -match '(?i)^(github-mcp-server-|github_)' -and -not $readOnlyGitHubTool
if ($githubMutationTool) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: GitHub MCP mutation tools require a separately approved and auditable external-write action.' } | ConvertTo-Json -Compress
  exit 0
}

$checkpointDir = Join-Path $PSScriptRoot '..\docs\checkpoints'
$prApprovalPath = Join-Path $checkpointDir 'pr-approval.md'
$draftPrApproved = $false
if (Test-Path -LiteralPath $prApprovalPath) {
  $prApproval = Get-Content -LiteralPath $prApprovalPath -Raw
  $draftPrApproved = (
    $prApproval -match '(?im)^(?:\uFEFF)?# Approval:[ \t]*pr[ \t]*\r?$' -and
    $prApproval -match '(?im)^- Status:[ \t]*approved[ \t]*\r?$' -and
    $prApproval -match '(?im)^- Human:[ \t]*\S[^\r\n]*\r?$' -and
    $prApproval -notmatch '(?im)^- Human:[ \t]*(?:Human|test|unknown|automated|agent)[ \t]*\r?$' -and
    $prApproval -match '(?im)^- Decision:[ \t]*Draft PR approved[ \t]*\r?$' -and
    $prApproval -match '(?im)^- Conditions:[ \t]*Create a draft PR only; do not mark it ready[ \t]*\r?$'
  )
}

$branchPublicationPattern = '(?i)(?:^|[\s""''])git(?:\.exe)?\s+push\b'
$isBranchPublication = $toolArgs -match $branchPublicationPattern
$isRiskyBranchPublication = $isBranchPublication -and (
  $toolArgs -match '(?i)(--force(?:-with-lease)?|(?:^|[\s""''])-f(?:[\s""'']|$)|--delete|--mirror|--all|--tags|(?:^|[\s])\+[^\s""'']+|(?:^|[\s]):[^\s""'']+)'
)
$isPrCreate = $toolArgs -match 'gh\s+pr\s+create'
$hasStandaloneDraftFlag = $toolArgs -match '(?i)(?:^|[\s""''])--draft(?:[\s""'']|$)'
$hasDraftOverride = $toolArgs -match '(?i)--draft\s*='
$isDraftPrCreate = $isPrCreate -and $hasStandaloneDraftFlag -and -not $hasDraftOverride
if ($isBranchPublication -and -not $draftPrApproved) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: branch publication requires an approved PR draft checkpoint.' } | ConvertTo-Json -Compress
  exit 0
}
if ($isRiskyBranchPublication) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: force, deletion, mirror, all-branch, and tag publication are not covered by draft PR approval.' } | ConvertTo-Json -Compress
  exit 0
}
if ($isDraftPrCreate -and -not $draftPrApproved) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: draft PR creation requires an approved PR draft checkpoint.' } | ConvertTo-Json -Compress
  exit 0
}
if ($isPrCreate -and -not $isDraftPrCreate) {
  @{ permissionDecision = 'deny'; permissionDecisionReason = 'Blocked: PR creation must use draft mode; ready PRs require a separate approval.' } | ConvertTo-Json -Compress
  exit 0
}

$blockedPatterns = @(
  'gh\s+pr\s+(ready|merge)',
  '(?i)gh\s+api\b.*(?:-X|--method)(?:\s*=?\s*)(?:POST|PUT|PATCH|DELETE)\b',
  '(?i)Invoke-(?:RestMethod|WebRequest)\b.*-Method(?:\s*=?\s*)(?:Post|Put|Patch|Delete)\b',
  '(?i)curl(?:\.exe)?\b.*(?:-X|--request)(?:\s*=?\s*)(?:POST|PUT|PATCH|DELETE)\b'
)

foreach ($pattern in $blockedPatterns) {
  if ($toolArgs -match $pattern) {
    $reason = "Blocked by HITL policy: external write or merge operation requires explicit approval. Review the workflow checkpoints before retrying."
    @{ permissionDecision = 'deny'; permissionDecisionReason = $reason } | ConvertTo-Json -Compress
    exit 0
  }
}

Write-Output '{}'
