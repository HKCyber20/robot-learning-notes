param([Parameter()] [string] $Root = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$taskErrors = [System.Collections.Generic.List[string]]::new()
function Add-ValidationError { param([string] $Message) $taskErrors.Add($Message) }
function Get-NormalizedRelativePath { param([string] $BasePath,[string] $FullPath) ($FullPath.Substring($BasePath.Length).TrimStart([char[]]'\\/') -replace '[\\/]','/') }
function Read-RepositoryText { param([string] $Path) Get-Content -LiteralPath $Path -Raw -Encoding utf8 }
function Test-PathWithinRoot { param([string] $Path,[string] $BasePath) $p=$BasePath.TrimEnd([char[]]'\\/')+[IO.Path]::DirectorySeparatorChar; $Path.Equals($BasePath,[StringComparison]::OrdinalIgnoreCase) -or $Path.StartsWith($p,[StringComparison]::OrdinalIgnoreCase) }
function Resolve-ReparseAwarePath {
    param([string] $Path)
    $full=[IO.Path]::GetFullPath($Path)
    for($pass=0; $pass -lt 64; $pass++) {
        $pathRoot=[IO.Path]::GetPathRoot($full); $current=$pathRoot; $rewritten=$false
        $segments=@($full.Substring($pathRoot.Length) -split '[\\/]' | Where-Object { $_.Length -gt 0 })
        for($index=0; $index -lt $segments.Count; $index++) {
            $next=Join-Path $current $segments[$index]
            if(Test-Path -LiteralPath $next) {
                $item=Get-Item -Force -LiteralPath $next
                if(($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    $target=[string](@($item.Target)[0])
                    if([string]::IsNullOrWhiteSpace($target)) { throw "Cannot resolve reparse point: $next" }
                    if([IO.Path]::IsPathRooted($target)) { $replacement=[IO.Path]::GetFullPath($target) } else { $replacement=[IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $next) $target)) }
                    for($remaining=$index+1; $remaining -lt $segments.Count; $remaining++) { $replacement=Join-Path $replacement $segments[$remaining] }
                    $full=[IO.Path]::GetFullPath($replacement); $rewritten=$true; break
                }
            }
            $current=$next
        }
        if(-not $rewritten) { return [IO.Path]::GetFullPath($current) }
    }
    throw "Too many reparse-point resolutions for path: $Path"
}
function Remove-MarkdownNonVisibleContent {
    param([string] $Content)
    $working=[regex]::Replace($Content,'\A---\s*\r?\n.*?\r?\n---(?:\r?\n|\z)','',[Text.RegularExpressions.RegexOptions]::Singleline)
    $builder=[Text.StringBuilder]::new(); $fenceCharacter=$null; $fenceLength=0
    foreach($line in ($working -split '\r?\n',-1)) {
        if($null -ne $fenceCharacter) {
            $closingPattern='^ {0,3}'+[regex]::Escape($fenceCharacter)+'{'+$fenceLength+',}[ \t]*$'
            if($line -match $closingPattern) { $fenceCharacter=$null; $fenceLength=0 }
            continue
        }
        $opening=[regex]::Match($line,'^ {0,3}(?<fence>`{3,}|~{3,})(?<info>.*)$')
        if($opening.Success) {
            $fence=$opening.Groups['fence'].Value; $candidateCharacter=$fence.Substring(0,1)
            if($candidateCharacter -ne '`' -or -not $opening.Groups['info'].Value.Contains('`')) { $fenceCharacter=$candidateCharacter; $fenceLength=$fence.Length; continue }
        }
        if($line -match '^(?: {4}|\t)') { continue }
        [void]$builder.AppendLine($line)
    }
    $working=[regex]::Replace($builder.ToString(),'(?s)(?<ticks>`+).*?\k<ticks>','')
    [regex]::Replace($working,'(?s)<!--.*?(?:-->|$)','')
}
function Get-MarkdownLinkTargets {
    param([string] $Content)
    $targets=[System.Collections.Generic.List[string]]::new()
    foreach($linkStart in ([regex]'\[[^\]\r\n]*\]\(').Matches($Content)) {
        $index=$linkStart.Index+$linkStart.Length
        while($index -lt $Content.Length -and [char]::IsWhiteSpace($Content[$index])) { $index++ }
        if($index -ge $Content.Length) { continue }
        if($Content[$index] -eq '<') {
            $end=$Content.IndexOf('>',$index+1)
            if($end -gt $index+1) { $targets.Add($Content.Substring($index+1,$end-$index-1)) }
            continue
        }
        $builder=[Text.StringBuilder]::new(); $depth=0
        while($index -lt $Content.Length) {
            $character=$Content[$index]
            if($character -eq '(') { $depth++; [void]$builder.Append($character); $index++; continue }
            if($character -eq ')') { if($depth -eq 0) { break }; $depth--; [void]$builder.Append($character); $index++; continue }
            if([char]::IsWhiteSpace($character) -and $depth -eq 0) { break }
            [void]$builder.Append($character); $index++
        }
        if($builder.Length -gt 0) { $targets.Add($builder.ToString()) }
    }
    $targets
}
if (-not (Test-Path -LiteralPath $Root -PathType Container)) { [Console]::Error.WriteLine("ERROR: repository root does not exist: $Root"); exit 1 }

$resolvedRoot=(Resolve-Path -LiteralPath $Root).Path.TrimEnd([char[]]'\\/')
$physicalRoot=(Resolve-ReparseAwarePath $resolvedRoot).TrimEnd([char[]]'\\/')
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
    if(-not $status.Success -or $status.Groups['value'].Value -notin @('outline','learning','reviewed','complete')) { Add-ValidationError "invalid status front matter: $relativePath" }
    $updated=[regex]::Match($front.Groups['body'].Value,'(?m)^last_updated:\s*(?<value>\d{4}-\d{2}-\d{2})\s*$'); $date=[datetime]::MinValue
    if(-not $updated.Success -or -not [datetime]::TryParseExact($updated.Groups['value'].Value,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::None,[ref]$date)) { Add-ValidationError "invalid last_updated front matter: $relativePath" }
}
$outlineFiles=@($markdownFiles | Where-Object { $r=Get-NormalizedRelativePath $resolvedRoot $_.FullName; $r.StartsWith('tracks/pi05/outlines/',[StringComparison]::OrdinalIgnoreCase) -and $_.Name -ine 'README.md' })
if($outlineFiles.Count -ne 40) { Add-ValidationError "expected exactly 40 non-README outlines but found $($outlineFiles.Count)" }
foreach($file in $outlineFiles) {
    $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $content=Read-RepositoryText $file.FullName
    $front=[regex]::Match($content,'\A---\s*\r?\n(?<body>.*?)\r?\n---(?:\r?\n|\z)',[Text.RegularExpressions.RegexOptions]::Singleline)
    $status=if($front.Success){[regex]::Match($front.Groups['body'].Value,'(?m)^status:\s*(?<value>[A-Za-z]+)\s*$')}else{$null}
    if(-not $front.Success -or -not $status.Success -or $status.Groups['value'].Value -ne 'outline') { Add-ValidationError "outline status must be outline: $relativePath" }
    $visibleContent=Remove-MarkdownNonVisibleContent $content
    if(-not $visibleContent.Contains($requiredOutlineState)) { Add-ValidationError "outline must contain the required lifecycle marker: $relativePath" }
}
foreach($file in $markdownFiles) {
    $relativePath=Get-NormalizedRelativePath $resolvedRoot $file.FullName; $content=Read-RepositoryText $file.FullName; $linkContent=Remove-MarkdownNonVisibleContent $content
    foreach($target in (Get-MarkdownLinkTargets $linkContent)) {
        $target=$target.Trim(); if($target -match '^(?:https?|mailto):' -or $target.StartsWith('#')) { continue }; $local=($target -split '#',2)[0]; if([string]::IsNullOrWhiteSpace($local)) { continue }
        if($local -match '^[A-Za-z]:[\\/]') { Add-ValidationError "Windows absolute link target in ${relativePath}: $target"; continue }
        try {
            if($local.StartsWith('/')) { $candidate=Join-Path $resolvedRoot $local.TrimStart([char[]]'\\/') } else { $candidate=Join-Path $file.DirectoryName $local }
            $resolved=[IO.Path]::GetFullPath($candidate)
        } catch { Add-ValidationError "invalid local link target in ${relativePath}: $target"; continue }
        if(-not (Test-PathWithinRoot $resolved $resolvedRoot)) { Add-ValidationError "local link target escapes repository in ${relativePath}: $target"; continue }
        if(-not (Test-Path -LiteralPath $resolved)) { Add-ValidationError "missing local link target in ${relativePath}: $target"; continue }
        try { $physicalTarget=Resolve-ReparseAwarePath $resolved } catch { Add-ValidationError "cannot resolve local link target in ${relativePath}: $target"; continue }
        if(-not (Test-PathWithinRoot $physicalTarget $physicalRoot)) { Add-ValidationError "local link target escapes repository in ${relativePath}: $target" }
    }
}
if($taskErrors.Count -gt 0) { foreach($taskError in $taskErrors) { [Console]::Error.WriteLine("ERROR: $taskError") }; exit 1 }
Write-Output 'Validation passed: 40 outlines and repository boundaries are valid.'
exit 0
