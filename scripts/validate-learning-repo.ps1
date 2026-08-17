param([Parameter()] [string] $Root = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$taskErrors = [System.Collections.Generic.List[string]]::new()
function Add-ValidationError { param([string] $Message) $taskErrors.Add($Message) }
function Get-NormalizedRelativePath { param([string] $BasePath,[string] $FullPath) ($FullPath.Substring($BasePath.Length).TrimStart([char[]]'\\/') -replace '[\\/]','/') }
function Read-RepositoryText { param([string] $Path) Get-Content -LiteralPath $Path -Raw -Encoding utf8 }
function Test-PathWithinRoot { param([string] $Path,[string] $BasePath) $p=$BasePath.TrimEnd([char[]]'\\/')+[IO.Path]::DirectorySeparatorChar; $Path.Equals($BasePath,[StringComparison]::OrdinalIgnoreCase) -or $Path.StartsWith($p,[StringComparison]::OrdinalIgnoreCase) }
if (-not (Test-Path -LiteralPath $Root -PathType Container)) { [Console]::Error.WriteLine("ERROR: repository root does not exist: $Root"); exit 1 }

$resolvedRoot=(Resolve-Path -LiteralPath $Root).Path.TrimEnd([char[]]'\\/')
$forbiddenExtensions=@('.pdf','.aux','.fdb_latexmk','.fls','.log','.out','.synctex.gz','.toc','.xdv')
$forbiddenSegments=@('interviews','profiles','inbox','growth','resume','transcript')
$ignoredSegments=@('.git','tmp','.superpowers')
$learningDirectories=@('notes/','tracks/pi05/prerequisites/','tracks/pi05/outlines/','articles/')
$requiredOutlineState=[string]([char]0x72B6)+[char]0x6001+[char]0xFF1A+[char]0x6301+[char]0x7EED+[char]0x66F4+[char]0x65B0
$files=@(Get-ChildItem -LiteralPath $resolvedRoot -File -Recurse -Force | Where-Object { $s=(Get-NormalizedRelativePath $resolvedRoot $_.FullName)-split '/'; -not (($s | Where-Object { $_ -in $ignoredSegments }).Count -gt 0) })
foreach($file in $files) {
    $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $lowerPath=$relativePath.ToLowerInvariant()
    if($forbiddenExtensions | Where-Object { $lowerPath.EndsWith($_) }) { Add-ValidationError "forbidden stored file: $relativePath" }
    if(($relativePath -split '/') | Where-Object { $_.ToLowerInvariant() -in $forbiddenSegments }) { Add-ValidationError "forbidden path segment: $relativePath" }
    if($file.Extension -in @('.md','.tex') -and (Read-RepositoryText $file.FullName) -match '[A-Za-z]:\\') { Add-ValidationError "Windows absolute path found in $relativePath" }
}
$markdownFiles=@($files | Where-Object { $_.Extension -ieq '.md' })
$learningMarkdownFiles=@($markdownFiles | Where-Object { $r=Get-NormalizedRelativePath $resolvedRoot $_.FullName; $r -notmatch '(?i)(^|/)README\.md$' -and ($learningDirectories | Where-Object { $r.StartsWith($_,[StringComparison]::OrdinalIgnoreCase) }) })
foreach($file in $learningMarkdownFiles) {
    $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $content=Read-RepositoryText $file.FullName
    $front=[regex]::Match($content,'\A---\s*\r?\n(?<body>.*?)\r?\n---(?:\r?\n|\z)',[Text.RegularExpressions.RegexOptions]::Singleline)
    if(-not $front.Success) { Add-ValidationError "missing front matter: $relativePath"; continue }
    $status=[regex]::Match($front.Groups['body'].Value,'(?m)^status:\s*(?<value>[A-Za-z]+)\s*$')
    if(-not $status.Success -or $status.Groups['value'].Value -notin @('learning','outline')) { Add-ValidationError "invalid status front matter: $relativePath" }
    $updated=[regex]::Match($front.Groups['body'].Value,'(?m)^last_updated:\s*(?<value>\d{4}-\d{2}-\d{2})\s*$'); $date=[datetime]::MinValue
    if(-not $updated.Success -or -not [datetime]::TryParseExact($updated.Groups['value'].Value,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::None,[ref]$date)) { Add-ValidationError "invalid last_updated front matter: $relativePath" }
}
$outlineFiles=@($markdownFiles | Where-Object { $r=Get-NormalizedRelativePath $resolvedRoot $_.FullName; $r.StartsWith('tracks/pi05/outlines/',[StringComparison]::OrdinalIgnoreCase) -and $_.Name -ine 'README.md' })
if($outlineFiles.Count -ne 40) { Add-ValidationError "expected exactly 40 non-README outlines but found $($outlineFiles.Count)" }
foreach($file in $outlineFiles) { $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $content=Read-RepositoryText $file.FullName; if($content -notmatch '(?m)^status:\s*outline\s*$') { Add-ValidationError "outline status must be outline: $relativePath" }; if(-not $content.Contains($requiredOutlineState)) { Add-ValidationError "outline must contain the required lifecycle marker: $relativePath" } }
$linkPattern=[regex]'\[[^\]]*\]\(\s*(?<target><[^>]+>|[^)\s]+)'
foreach($file in $markdownFiles) {
    $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $content=Read-RepositoryText $file.FullName; $linkContent=[regex]::Replace($content,'(?ms)^```.*?^```[^\r\n]*(?:\r?\n|\z)','')
    $linkContent=[regex]::Replace($linkContent,'(?s)(?<ticks>`+).*?\k<ticks>','')
    foreach($match in $linkPattern.Matches($linkContent)) {
        $target=$match.Groups['target'].Value.Trim(); if($target.StartsWith('<') -and $target.EndsWith('>')) { $target=$target.Substring(1,$target.Length-2) }; if($target -match '^(?:https?|mailto):' -or $target.StartsWith('#')) { continue }; $local=($target -split '#',2)[0]; if([string]::IsNullOrWhiteSpace($local)) { continue }; if($local.StartsWith('/')) { $candidate=Join-Path $resolvedRoot $local.TrimStart([char[]]'\\/') } else { $candidate=Join-Path $file.DirectoryName $local }; $resolved=[IO.Path]::GetFullPath($candidate); if(-not (Test-PathWithinRoot $resolved $resolvedRoot) -or -not(Test-Path -LiteralPath $resolved)) { Add-ValidationError "missing local link target in ${relativePath}: $target" }
    }
}
if($taskErrors.Count -gt 0) { foreach($taskError in $taskErrors) { [Console]::Error.WriteLine("ERROR: $taskError") }; exit 1 }
Write-Output 'Validation passed: 40 outlines and repository boundaries are valid.'
exit 0
