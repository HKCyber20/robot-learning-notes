$ErrorActionPreference='Stop'; $repositoryRoot=Split-Path -Parent $PSScriptRoot; $taskValidator=Join-Path $repositoryRoot 'scripts\validate-learning-repo.ps1'; $taskPowerShell=(Get-Command powershell.exe).Source; $tempRoot=[IO.Path]::GetTempPath(); $fixtureRoot=Join-Path $tempRoot ("validate-learning-repo-"+[Guid]::NewGuid())
function Get-OutlineState { [string]([char]0x72B6)+[char]0x6001+[char]0xFF1A+[char]0x6301+[char]0x7EED+[char]0x66F4+[char]0x65B0 }
function Get-UnicodeTitle { [string]([char]0x4E2D)+[char]0x6587 }
function New-ValidFixture { param([string]$Root) New-Item -ItemType Directory -Path (Join-Path $Root 'articles'),(Join-Path $Root 'tracks\pi05\outlines') -Force|Out-Null; @'
---
title: Fixture article
status: learning
last_updated: 2026-08-17
---

[first outline](../tracks/pi05/outlines/01-title.md)
'@|Set-Content (Join-Path $Root 'articles\fixture-article.md') -Encoding utf8; for($i=1;$i -le 40;$i++){ "---`ntitle: Outline $i`nstatus: outline`nlast_updated: 2026-08-17`n---`n`n$(Get-OutlineState)"|Set-Content (Join-Path $Root ("tracks\pi05\outlines\{0:D2}-title.md" -f $i)) -Encoding utf8 } }
function Reset-Fixture { param([string]$Root) if(Test-Path -LiteralPath $Root){Remove-Item -LiteralPath $Root -Recurse -Force}; New-ValidFixture $Root }
function Invoke-ValidationCase { param([Parameter(Mandatory)][string]$Root,[Parameter(Mandatory)][int]$ExpectedExitCode,[Parameter(Mandatory)][string]$Name) & $taskPowerShell -NoProfile -File $taskValidator -Root $Root; if($LASTEXITCODE -ne $ExpectedExitCode){throw "$Name expected exit $ExpectedExitCode but received $LASTEXITCODE"} }
try {
 Reset-Fixture $fixtureRoot; Invoke-ValidationCase $fixtureRoot 0 'valid fixture'
 Reset-Fixture $fixtureRoot; New-Item -ItemType File -Path (Join-Path $fixtureRoot 'paper.pdf') -Force|Out-Null; Invoke-ValidationCase $fixtureRoot 1 'stored paper PDF'
 Reset-Fixture $fixtureRoot; Add-Content (Join-Path $fixtureRoot 'articles\fixture-article.md') '[broken](missing.md)' -Encoding utf8; Invoke-ValidationCase $fixtureRoot 1 'broken local link'
 Reset-Fixture $fixtureRoot; $o=Join-Path $fixtureRoot 'tracks\pi05\outlines\01-title.md'; (Get-Content $o -Raw).Replace('status: outline','status: learning')|Set-Content $o -Encoding utf8; Invoke-ValidationCase $fixtureRoot 1 'outline status changed to learning'
 Reset-Fixture $fixtureRoot; Add-Content (Join-Path $fixtureRoot 'articles\fixture-article.md') 'C:\\Users\\Example\\notes.md' -Encoding utf8; Invoke-ValidationCase $fixtureRoot 1 'Windows absolute Markdown path'
 Reset-Fixture $fixtureRoot; [IO.File]::WriteAllText((Join-Path $fixtureRoot 'articles\fixture-article.md'),"---`ntitle: $(Get-UnicodeTitle)`nstatus: learning`nlast_updated: 2026-08-17`n---`n",[Text.UTF8Encoding]::new($false)); Invoke-ValidationCase $fixtureRoot 0 'LF-only Unicode front matter'
 Reset-Fixture $fixtureRoot; New-Item -ItemType Directory -Path (Join-Path $fixtureRoot '.superpowers\sdd') -Force|Out-Null; Set-Content (Join-Path $fixtureRoot '.superpowers\sdd\scratch.md') 'C:\\scratch\\note.md' -Encoding utf8; Invoke-ValidationCase $fixtureRoot 0 'superpowers scratch exclusion'
 Reset-Fixture $fixtureRoot; Add-Content (Join-Path $fixtureRoot 'articles\fixture-article.md') @'
```markdown
[broken](missing.md)
```
'@ -Encoding utf8; Invoke-ValidationCase $fixtureRoot 0 'fenced code link exclusion'
 Reset-Fixture $fixtureRoot; Add-Content (Join-Path $fixtureRoot 'articles\fixture-article.md') '`[broken](missing.md)`' -Encoding utf8; Invoke-ValidationCase $fixtureRoot 0 'inline code link exclusion'
 Write-Host 'PASS: validator fixture cases passed'
} finally { $rt=[IO.Path]::GetFullPath($tempRoot);$rf=[IO.Path]::GetFullPath($fixtureRoot);if(-not $rt.EndsWith([IO.Path]::DirectorySeparatorChar)){$rt+=[IO.Path]::DirectorySeparatorChar};if(-not $rf.StartsWith($rt,[StringComparison]::OrdinalIgnoreCase)){throw "Refusing to clean fixture outside temp root: $rf"};if(Test-Path $rf){Remove-Item $rf -Recurse -Force} }
