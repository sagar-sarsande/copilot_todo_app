[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$sourceHook = Join-Path $repositoryRoot 'scripts\hitl-pretool-hook.ps1'
$testRoot = Join-Path $env:TEMP ('hitl-hook-tests-' + [guid]::NewGuid().ToString())
$approvedRoot = Join-Path $testRoot 'approved'
$unapprovedRoot = Join-Path $testRoot 'unapproved'

function New-HookFixture {
  param(
    [string]$Root,
    [bool]$Approved
  )

  $scripts = Join-Path $Root 'scripts'
  $checkpoints = Join-Path $Root 'docs\checkpoints'
  New-Item -ItemType Directory -Path $scripts, $checkpoints -Force | Out-Null
  $hook = Join-Path $scripts 'hitl-pretool-hook.ps1'
  Copy-Item -LiteralPath $sourceHook -Destination $hook

  if ($Approved) {
    @'
# Approval: pr
- Status: approved
- Human: Repository maintainer
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Draft PR approved
- Conditions: Create a draft PR only; do not mark it ready
'@ | Set-Content -LiteralPath (Join-Path $checkpoints 'pr-approval.md') -Encoding UTF8
  }

  return $hook
}

function Invoke-Hook {
  param(
    [string]$HookPath,
    [string]$Arguments,
    [string]$RawPayload
  )

  $id = [guid]::NewGuid().ToString()
  $inputPath = Join-Path $testRoot ($id + '.input.json')
  $outputPath = Join-Path $testRoot ($id + '.output.json')
  $errorPath = Join-Path $testRoot ($id + '.error.txt')
  if ($PSBoundParameters.ContainsKey('RawPayload')) {
    Set-Content -LiteralPath $inputPath -Value $RawPayload -Encoding ASCII -NoNewline
  } else {
    @{ toolName = 'powershell'; toolArgs = $Arguments } | ConvertTo-Json -Compress |
      Set-Content -LiteralPath $inputPath -Encoding ASCII -NoNewline
  }

  $commandLine = '-NoProfile -ExecutionPolicy Bypass -File "' + $HookPath + '"'
  $process = Start-Process -FilePath 'powershell.exe' -ArgumentList $commandLine `
    -RedirectStandardInput $inputPath -RedirectStandardOutput $outputPath `
    -RedirectStandardError $errorPath -NoNewWindow -PassThru -Wait

  if ($process.ExitCode -ne 0) {
    $errorText = if (Test-Path -LiteralPath $errorPath) {
      Get-Content -LiteralPath $errorPath -Raw
    } else {
      ''
    }
    throw "Hook exited with $($process.ExitCode): $errorText"
  }

  $result = Get-Content -LiteralPath $outputPath -Raw | ConvertFrom-Json
  Remove-Item -LiteralPath $inputPath, $outputPath, $errorPath -Force -ErrorAction SilentlyContinue
  return $result
}

function Assert-HookDecision {
  param(
    [string]$Name,
    [string]$HookPath,
    [string]$Arguments,
    [bool]$ShouldDeny
  )

  $result = Invoke-Hook -HookPath $HookPath -Arguments $Arguments
  $denied = $null -ne $result.PSObject.Properties['permissionDecision'] -and
    $result.permissionDecision -eq 'deny'
  if ($denied -ne $ShouldDeny) {
    throw "Test '$Name' failed. Expected denied=$ShouldDeny; got: $($result | ConvertTo-Json -Compress)"
  }
  Write-Output "PASS $Name"
}

function Assert-RawPayloadDenied {
  param(
    [string]$Name,
    [string]$HookPath,
    [string]$Payload
  )

  $result = Invoke-Hook -HookPath $HookPath -RawPayload $Payload
  if ($null -eq $result.PSObject.Properties['permissionDecision'] -or
      $result.permissionDecision -ne 'deny') {
    throw "Test '$Name' failed. Expected a deny decision; got: $($result | ConvertTo-Json -Compress)"
  }
  Write-Output "PASS $Name"
}

function Assert-RawPayloadDecision {
  param(
    [string]$Name,
    [string]$HookPath,
    [string]$Payload,
    [bool]$ShouldDeny
  )

  $result = Invoke-Hook -HookPath $HookPath -RawPayload $Payload
  $denied = $null -ne $result.PSObject.Properties['permissionDecision'] -and
    $result.permissionDecision -eq 'deny'
  if ($denied -ne $ShouldDeny) {
    throw "Test '$Name' failed. Expected denied=$ShouldDeny; got: $($result | ConvertTo-Json -Compress)"
  }
  Write-Output "PASS $Name"
}

try {
  New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
  $approvedHook = New-HookFixture -Root $approvedRoot -Approved $true
  $unapprovedHook = New-HookFixture -Root $unapprovedRoot -Approved $false
  $wrongStageRoot = Join-Path $testRoot 'wrong-stage'
  $wrongStageHook = New-HookFixture -Root $wrongStageRoot -Approved $false
  @'
# Approval: verify
- Status: approved
- Human: test
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Draft PR approved
- Conditions: Create a draft PR only; do not mark it ready
'@ | Set-Content -LiteralPath (Join-Path $wrongStageRoot 'docs\checkpoints\pr-approval.md') -Encoding UTF8
  $blankHumanRoot = Join-Path $testRoot 'blank-human'
  $blankHumanHook = New-HookFixture -Root $blankHumanRoot -Approved $false
  @'
# Approval: pr
- Status: approved
- Human:
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Draft PR approved
- Conditions: Create a draft PR only; do not mark it ready
'@ | Set-Content -LiteralPath (Join-Path $blankHumanRoot 'docs\checkpoints\pr-approval.md') -Encoding UTF8
  $wrongStatusRoot = Join-Path $testRoot 'wrong-status'
  $wrongStatusHook = New-HookFixture -Root $wrongStatusRoot -Approved $false
  @'
# Approval: pr
- Status: changes-requested
- Human: test
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Draft PR approved
- Conditions: Create a draft PR only; do not mark it ready
'@ | Set-Content -LiteralPath (Join-Path $wrongStatusRoot 'docs\checkpoints\pr-approval.md') -Encoding UTF8
  $wrongDecisionRoot = Join-Path $testRoot 'wrong-decision'
  $wrongDecisionHook = New-HookFixture -Root $wrongDecisionRoot -Approved $false
  @'
# Approval: pr
- Status: approved
- Human: test
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Approve a ready PR
- Conditions: Create a draft PR only; do not mark it ready
'@ | Set-Content -LiteralPath (Join-Path $wrongDecisionRoot 'docs\checkpoints\pr-approval.md') -Encoding UTF8
  $wrongConditionsRoot = Join-Path $testRoot 'wrong-conditions'
  $wrongConditionsHook = New-HookFixture -Root $wrongConditionsRoot -Approved $false
  @'
# Approval: pr
- Status: approved
- Human: test
- Timestamp: 2026-01-01T00:00:00Z
- Decision: Draft PR approved
- Conditions: Draft publication only if convenient
'@ | Set-Content -LiteralPath (Join-Path $wrongConditionsRoot 'docs\checkpoints\pr-approval.md') -Encoding UTF8
  $space = [char]32
  $branchPublish = 'git' + $space + 'push' + $space + '-u origin feature/test'
  $forcePublish = 'git' + $space + 'push' + $space + '--force origin feature/test'
  $shortForcePublish = 'git' + $space + 'push' + $space + '-f origin feature/test'
  $shortForceTrailing = 'git' + $space + 'push origin feature/test -f'
  $forceLease = 'git' + $space + 'push' + $space + '--force-with-lease origin feature/test'
  $plusRefspec = 'git' + $space + 'push origin +main'
  $deleteRefspec = 'git' + $space + 'push origin :main'
  $deleteOption = 'git' + $space + 'push' + $space + '--delete origin old-branch'
  $mirrorOption = 'git' + $space + 'push' + $space + '--mirror'
  $allOption = 'git' + $space + 'push' + $space + '--all'
  $tagsOption = 'git' + $space + 'push' + $space + '--tags'
  $exeBranchPublish = 'git.exe' + $space + 'push origin feature/test'
  $createPr = 'gh' + $space + 'pr' + $space + 'create'
  $draft = $createPr + $space + '--draft'
  $draftFalse = $createPr + $space + '--draft=false'
  $draftsOption = $createPr + $space + '--drafts'
  $conflictingDrafts = $draft + $space + '--draft=false'
  $readyPr = 'gh' + $space + 'pr' + $space + 'ready'
  $mergePr = 'gh' + $space + 'pr' + $space + 'merge'
  $apiWrite = 'gh' + $space + 'api' + $space + 'repos/example/repo -X POST'
  $compactApiWrite = 'gh' + $space + 'api repos/example/repo -XDELETE'
  $longApiWrite = 'gh' + $space + 'api repos/example/repo --method delete'
  $restWrite = ('Invoke-' + 'RestMethod') + ' https://example.test ' + ('-Method' + $space + 'post')
  $curlWrite = 'curl.exe https://example.test --request=PATCH'

  Assert-HookDecision 'approved branch publication allowed' $approvedHook $branchPublish $false
  Assert-HookDecision 'git executable variant allowed' $approvedHook $exeBranchPublish $false
  Assert-HookDecision 'force publication denied' $approvedHook $forcePublish $true
  Assert-HookDecision 'short force flag denied' $approvedHook $shortForcePublish $true
  Assert-HookDecision 'trailing short force flag denied' $approvedHook $shortForceTrailing $true
  Assert-HookDecision 'force with lease denied' $approvedHook $forceLease $true
  Assert-HookDecision 'force refspec denied' $approvedHook $plusRefspec $true
  Assert-HookDecision 'delete refspec denied' $approvedHook $deleteRefspec $true
  Assert-HookDecision 'delete option denied' $approvedHook $deleteOption $true
  Assert-HookDecision 'mirror option denied' $approvedHook $mirrorOption $true
  Assert-HookDecision 'all branches option denied' $approvedHook $allOption $true
  Assert-HookDecision 'tags option denied' $approvedHook $tagsOption $true
  Assert-HookDecision 'unapproved branch publication denied' $unapprovedHook $branchPublish $true
  Assert-HookDecision 'approved draft creation allowed' $approvedHook $draft $false
  Assert-HookDecision 'unapproved draft creation denied' $unapprovedHook $draft $true
  Assert-HookDecision 'draft false denied' $approvedHook $draftFalse $true
  Assert-HookDecision 'drafts option denied' $approvedHook $draftsOption $true
  Assert-HookDecision 'conflicting draft option denied' $approvedHook $conflictingDrafts $true
  Assert-HookDecision 'wrong-stage checkpoint denied' $wrongStageHook $branchPublish $true
  Assert-HookDecision 'checkpoint without human denied' $blankHumanHook $branchPublish $true
  Assert-HookDecision 'wrong status denied' $wrongStatusHook $branchPublish $true
  Assert-HookDecision 'wrong decision denied' $wrongDecisionHook $branchPublish $true
  Assert-HookDecision 'wrong conditions denied' $wrongConditionsHook $branchPublish $true
  Assert-HookDecision 'non-draft PR creation denied' $approvedHook $createPr $true
  Assert-HookDecision 'ready conversion denied' $approvedHook $readyPr $true
  Assert-HookDecision 'merge denied' $approvedHook $mergePr $true
  Assert-HookDecision 'mutating API request denied' $approvedHook $apiWrite $true
  Assert-HookDecision 'compact API write denied' $approvedHook $compactApiWrite $true
  Assert-HookDecision 'long API method denied' $approvedHook $longApiWrite $true
  Assert-HookDecision 'REST method write denied' $approvedHook $restWrite $true
  Assert-HookDecision 'curl write denied' $approvedHook $curlWrite $true
  Assert-RawPayloadDenied 'empty payload denied' $approvedHook ''
  Assert-RawPayloadDenied 'malformed payload denied' $approvedHook '{'
  Assert-RawPayloadDenied 'missing arguments denied' $approvedHook '{"toolName":"powershell"}'
  Assert-RawPayloadDenied 'missing tool name denied' $approvedHook '{"toolArgs":"safe"}'
  Assert-RawPayloadDenied 'null arguments denied' $approvedHook '{"toolName":"powershell","toolArgs":null}'
  Assert-RawPayloadDenied 'numeric tool name denied' $approvedHook '{"toolName":42,"toolArgs":"safe"}'
  Assert-RawPayloadDenied 'numeric arguments denied' $approvedHook '{"toolName":"powershell","toolArgs":42}'
  Assert-RawPayloadDenied 'empty object arguments denied' $approvedHook '{"toolName":"powershell","toolArgs":{}}'
  Assert-RawPayloadDenied 'empty array arguments denied' $approvedHook '{"toolName":"powershell","toolArgs":[]}'
  Assert-RawPayloadDecision 'object-shaped branch publication allowed' $approvedHook '{"toolName":"powershell","toolArgs":{"command":"git push origin feature/test","description":"Push feature branch"}}' $false
  Assert-RawPayloadDenied 'GitHub MCP mutation tool denied' $approvedHook '{"toolName":"github-mcp-server-create_pull_request","toolArgs":{"owner":"example","repo":"example"}}'
} finally {
  if (Test-Path -LiteralPath $testRoot) {
    Remove-Item -LiteralPath $testRoot -Recurse -Force
  }
}
