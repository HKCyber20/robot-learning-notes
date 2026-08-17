$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$taskValidator = Join-Path $repositoryRoot 'scripts\validate-learning-repo.ps1'
$taskPowerShell = (Get-Command powershell.exe).Source
$tempRoot = [IO.Path]::GetTempPath()
$fixtureRoot = Join-Path $tempRoot ("validate-learning-repo-" + [Guid]::NewGuid())
$outsideRoot = Join-Path $tempRoot ("validate-learning-repo-outside-" + [Guid]::NewGuid())
$junctionPath = $null
$utf8NoBom = [Text.UTF8Encoding]::new($false)

function Get-OutlineState { [string]([char]0x72B6) + [char]0x6001 + [char]0xFF1A + [char]0x6301 + [char]0x7EED + [char]0x66F4 + [char]0x65B0 }
function Get-UnicodeTitle { [string]([char]0x4E2D) + [char]0x6587 }
function Read-RepositoryText { param([string] $Path) [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) }
function Write-RepositoryText { param([string] $Path, [string] $Text) [IO.File]::WriteAllText($Path, $Text, $utf8NoBom) }
function Add-RepositoryText { param([string] $Path, [string] $Text) [IO.File]::AppendAllText($Path, "`n$Text", $utf8NoBom) }

function New-ValidFixture {
    param([string] $Root)
    New-Item -ItemType Directory -Path (Join-Path $Root 'articles'), (Join-Path $Root 'tracks\pi05\outlines') -Force | Out-Null
    Write-RepositoryText (Join-Path $Root 'articles\fixture-article.md') @'
---
title: Fixture article
status: learning
last_updated: 2026-08-17
---

[first outline](../tracks/pi05/outlines/01-title.md)
'@
    for ($i = 1; $i -le 40; $i++) {
        $outline = "---`ntitle: Outline $i`nstatus: outline`nlast_updated: 2026-08-17`n---`n`n$(Get-OutlineState)"
        Write-RepositoryText (Join-Path $Root ("tracks\pi05\outlines\{0:D2}-title.md" -f $i)) $outline
    }
}

function Reset-Fixture {
    param([string] $Root)
    if (Test-Path -LiteralPath $Root) { Remove-Item -LiteralPath $Root -Recurse -Force }
    New-ValidFixture $Root
}

function Remove-TempTree {
    param([string] $Path)
    $resolvedTemp = [IO.Path]::GetFullPath($tempRoot)
    $resolvedPath = [IO.Path]::GetFullPath($Path)
    if (-not $resolvedTemp.EndsWith([IO.Path]::DirectorySeparatorChar)) { $resolvedTemp += [IO.Path]::DirectorySeparatorChar }
    if (-not $resolvedPath.StartsWith($resolvedTemp, [StringComparison]::OrdinalIgnoreCase)) { throw "Refusing to clean path outside temp root: $resolvedPath" }
    if (Test-Path -LiteralPath $resolvedPath) { Remove-Item -LiteralPath $resolvedPath -Recurse -Force }
}

function Invoke-ValidationCase {
    param(
        [Parameter(Mandatory)] [string] $Root,
        [Parameter(Mandatory)] [int] $ExpectedExitCode,
        [Parameter(Mandatory)] [string] $Name,
        [string] $ExpectedError
    )

    $startInfo = [Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = $taskPowerShell
    $startInfo.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$taskValidator`" -Root `"$Root`""
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $process = [Diagnostics.Process]::Start($startInfo)
    $stdout = $process.StandardOutput.ReadToEnd()
    $stderr = $process.StandardError.ReadToEnd()
    $process.WaitForExit()

    if ($process.ExitCode -ne $ExpectedExitCode) {
        throw "$Name expected exit $ExpectedExitCode but received $($process.ExitCode)`nSTDOUT:`n$stdout`nSTDERR:`n$stderr"
    }
    if ($ExpectedExitCode -eq 0) {
        if ($stdout -notmatch '40 outlines') { throw "$Name success output did not mention 40 outlines`nSTDOUT:`n$stdout" }
        if (-not [string]::IsNullOrWhiteSpace($stderr)) { throw "$Name expected empty stderr`nSTDERR:`n$stderr" }
        return
    }
    if ([string]::IsNullOrWhiteSpace($ExpectedError)) { throw "$Name negative case did not declare its expected ERROR diagnostic" }
    if (-not [string]::IsNullOrWhiteSpace($stdout)) { throw "$Name expected empty stdout`nSTDOUT:`n$stdout" }
    if (-not $stderr.Contains($ExpectedError)) { throw "$Name did not emit expected diagnostic: $ExpectedError`nSTDERR:`n$stderr" }
    $unexpectedStderr = @($stderr -split '\r?\n' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) -and $_ -notmatch '^ERROR: ' })
    if ($unexpectedStderr.Count -gt 0) { throw "$Name emitted non-validator stderr (possible exception): $($unexpectedStderr -join ' | ')" }
}

try {
    Reset-Fixture $fixtureRoot
    Invoke-ValidationCase $fixtureRoot 0 'valid fixture'

    Reset-Fixture $fixtureRoot
    $article = Join-Path $fixtureRoot 'articles\fixture-article.md'
    Write-RepositoryText $article ((Read-RepositoryText $article).Replace('status: learning', 'status: reviewed'))
    Invoke-ValidationCase $fixtureRoot 0 'reviewed lifecycle status'

    Reset-Fixture $fixtureRoot
    $article = Join-Path $fixtureRoot 'articles\fixture-article.md'
    Write-RepositoryText $article ((Read-RepositoryText $article).Replace('status: learning', 'status: complete'))
    Invoke-ValidationCase $fixtureRoot 0 'complete lifecycle status'

    Reset-Fixture $fixtureRoot
    New-Item -ItemType File -Path (Join-Path $fixtureRoot 'paper.pdf') -Force | Out-Null
    Invoke-ValidationCase $fixtureRoot 1 'stored paper PDF' 'ERROR: forbidden stored file: paper.pdf'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') '[broken](missing.md)'
    Invoke-ValidationCase $fixtureRoot 1 'broken local link' 'ERROR: missing local link target in articles/fixture-article.md: missing.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace('status: outline', 'status: learning'))
    Invoke-ValidationCase $fixtureRoot 1 'outline status changed to learning' 'ERROR: outline status must be outline: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace('status: outline', 'status: learning') + "`nstatus: outline")
    Invoke-ValidationCase $fixtureRoot 1 'outline body status cannot bypass front matter' 'ERROR: outline status must be outline: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), "<!-- $(Get-OutlineState) -->"))
    Invoke-ValidationCase $fixtureRoot 1 'outline marker hidden in HTML comment' 'ERROR: outline must contain the required lifecycle marker: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    $fencedMarker = '```text' + "`n" + (Get-OutlineState) + "`n" + '```'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), $fencedMarker))
    Invoke-ValidationCase $fixtureRoot 1 'outline marker hidden in fenced code' 'ERROR: outline must contain the required lifecycle marker: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), "    $(Get-OutlineState)"))
    Invoke-ValidationCase $fixtureRoot 1 'outline marker hidden in four-space indented code' 'ERROR: outline must contain the required lifecycle marker: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), "`t$(Get-OutlineState)"))
    Invoke-ValidationCase $fixtureRoot 1 'outline marker hidden in tab-indented code' 'ERROR: outline must contain the required lifecycle marker: tracks/pi05/outlines/01-title.md'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    $fencedCommentThenMarker = '```text' + "`n<!--`n" + '```' + "`n`n" + (Get-OutlineState)
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), $fencedCommentThenMarker))
    Invoke-ValidationCase $fixtureRoot 0 'unclosed HTML comment inside fenced code preserves visible marker'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), "    <!--`n`n$(Get-OutlineState)"))
    Invoke-ValidationCase $fixtureRoot 0 'unclosed HTML comment inside indented code preserves visible marker'

    Reset-Fixture $fixtureRoot
    $outline = Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'
    $inlineCommentThenMarker = '`<!--`' + "`n`n" + (Get-OutlineState)
    Write-RepositoryText $outline ((Read-RepositoryText $outline).Replace((Get-OutlineState), $inlineCommentThenMarker))
    Invoke-ValidationCase $fixtureRoot 0 'unclosed HTML comment inside inline code preserves visible marker'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') 'C:\Users\Example\notes.md'
    Invoke-ValidationCase $fixtureRoot 1 'Windows absolute Markdown path' 'ERROR: Windows absolute path found in articles/fixture-article.md'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') '[external](C:\Users\Example\missing.md)'
    Invoke-ValidationCase $fixtureRoot 1 'Windows absolute Markdown link' 'ERROR: Windows absolute link target in articles/fixture-article.md: C:\Users\Example\missing.md'

    Reset-Fixture $fixtureRoot
    Write-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') "---`ntitle: $(Get-UnicodeTitle)`nstatus: learning`nlast_updated: 2026-08-17`n---`n"
    Invoke-ValidationCase $fixtureRoot 0 'LF-only Unicode front matter'

    Reset-Fixture $fixtureRoot
    New-Item -ItemType Directory -Path (Join-Path $fixtureRoot '.superpowers\sdd') -Force | Out-Null
    Write-RepositoryText (Join-Path $fixtureRoot '.superpowers\sdd\scratch.md') 'C:\scratch\note.md'
    Invoke-ValidationCase $fixtureRoot 0 'superpowers scratch exclusion'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') @'
```markdown
[broken](missing.md)
```
'@
    Invoke-ValidationCase $fixtureRoot 0 'backtick fenced code link exclusion'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') @'
~~~markdown
[broken](missing.md)
~~~
'@
    Invoke-ValidationCase $fixtureRoot 0 'tilde fenced code link exclusion'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') @'
   ```markdown
[broken](missing.md)
   ```
'@
    Invoke-ValidationCase $fixtureRoot 0 'indented fenced code link exclusion'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') @'
~~~markdown
[broken](missing.md)
'@
    Invoke-ValidationCase $fixtureRoot 0 'unclosed fenced code link exclusion'

    Reset-Fixture $fixtureRoot
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') '`[broken](missing.md)`'
    Invoke-ValidationCase $fixtureRoot 0 'inline code link exclusion'

    Reset-Fixture $fixtureRoot
    New-Item -ItemType Directory -Path (Join-Path $fixtureRoot 'assets') -Force | Out-Null
    Write-RepositoryText (Join-Path $fixtureRoot 'assets\target_(v1).md') 'target'
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') '[balanced](../assets/target_(v1).md)'
    Invoke-ValidationCase $fixtureRoot 0 'balanced parentheses local link'

    Reset-Fixture $fixtureRoot
    New-Item -ItemType Directory -Path $outsideRoot -Force | Out-Null
    Write-RepositoryText (Join-Path $outsideRoot 'secret.md') 'outside'
    $junctionPath = Join-Path $fixtureRoot 'articles\escape'
    try { New-Item -ItemType Junction -Path $junctionPath -Target $outsideRoot -Force | Out-Null } catch { throw "Junction fixture creation failed: $($_.Exception.Message)" }
    Add-RepositoryText (Join-Path $fixtureRoot 'articles\fixture-article.md') '[escape](escape/secret.md)'
    Invoke-ValidationCase $fixtureRoot 1 'junction escape link' 'ERROR: local link target escapes repository in articles/fixture-article.md: escape/secret.md'

    Write-Host 'PASS: validator fixture cases passed'
} finally {
    if ($junctionPath -and [IO.Directory]::Exists($junctionPath)) { [IO.Directory]::Delete($junctionPath, $false) }
    Remove-TempTree $fixtureRoot
    Remove-TempTree $outsideRoot
}
