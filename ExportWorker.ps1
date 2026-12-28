param([string]$job)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$script:temps=@()
$log=[pscustomobject]@{Path=(Join-Path $job 'progress.log')}
$log | Add-Member ScriptMethod AppendText {param($s)[IO.File]::AppendAllText($this.Path,[string]$s,(New-Object Text.UTF8Encoding($false)))}
function tmpdir {$p=Join-Path $job ('temp-'+[guid]::NewGuid().ToString('N'));[void][IO.Directory]::CreateDirectory($p);$script:temps+=$p;return $p}
function safePath($root,$rel){
 $base=[IO.Path]::GetFullPath($root).TrimEnd('\');$r=([string]$rel).Replace('/','\');if($r -eq '.'){$r=''};$segments=@($r.Split('\') | Where-Object {$_});$unsafe=@($segments | Where-Object {$_ -eq '.' -or $_ -eq '..' -or $_ -match '[<>:"|?*\x00-\x1f]' -or $_.EndsWith('.') -or $_.EndsWith(' ') -or $_ -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])($|\.)'});if([IO.Path]::IsPathRooted($r) -or $r.Contains(':') -or $unsafe.Count){throw "Unsafe path: $rel"};if(!$r){return $base};$p=[IO.Path]::GetFullPath((Join-Path $base $r));if($p -ne $base -and !$p.StartsWith($base+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Unsafe path: $rel"};return $p
}
function relative($root,$path){return $path.Substring($root.TrimEnd('\').Length).TrimStart('\')}
function cleanName($s){$s=([string]$s).Trim() -replace '[<>:"/\\|?*\x00-\x1f]','_';$s=$s.TrimEnd('.',' ');if(!$s -or $s -in @('.','..') -or $s -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])($|\.)'){throw 'Invalid pack name'};if($s.Length -gt 100){$s=$s.Substring(0,100).TrimEnd('.',' ')};return $s}
function gamePackName72($value){
 $original=cleanName $value
 # Keep existing ordinary pack names and assignments stable. Non-ASCII names
 # are converted to a deterministic loss-resistant ASCII ID for game lookup.
 if($original -notmatch '[^\x20-\x7e]'){return $original}
 $decomposed=$original.Normalize([Text.NormalizationForm]::FormD)
 $ascii=($decomposed -replace '\p{M}','') -replace '[^\x20-\x7e]',' '
 $ascii=($ascii -replace '\s+',' ').Trim([char[]]' .-_')
 if(!$ascii -or $ascii -notmatch '[A-Za-z0-9]'){$ascii='Skin'}
 if($ascii.Length -gt 75){$ascii=$ascii.Substring(0,75).Trim([char[]]' .-_')}
 $sha=[Security.Cryptography.SHA256]::Create()
 try{$hash=[BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($original.ToLowerInvariant()))).Replace('-','').Substring(0,12).ToLowerInvariant()}finally{$sha.Dispose()}
 return (cleanName ($ascii+' - '+$hash))
}

function packNameFor($value,$ube){
 $name=gamePackName72 $value
 if($ube){if($name -match ' - UBE$'){$name=$name.Substring(0,$name.Length-6)};if($name.Length -gt 94){$name=$name.Substring(0,94).TrimEnd('.',' ')};return (cleanName ($name+' - UBE'))}
 return $name
}
function getfiles($root){if(!(Test-Path -LiteralPath $root -PathType Container)){throw "Missing directory: $root"};$stack=New-Object 'System.Collections.Generic.Stack[string]';$stack.Push($root);while($stack.Count){$d=$stack.Pop();foreach($i in Get-ChildItem -LiteralPath $d -Force){if($i.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Links not supported: $($i.FullName)"};if($i.PSIsContainer){$stack.Push($i.FullName)}else{$i}}}}
function xmlEscape($s){return [Security.SecurityElement]::Escape([string]$s)}
function writeUtf8($path,$text){[IO.File]::WriteAllText($path,$text,(New-Object Text.UTF8Encoding($false)))}
function compatibilityKind7($entry,$rels){
 $identity=([string]$entry.Meta.Name+' '+[string]$entry.Meta.Source+' '+[string]$entry.Meta.Website)
 $bnp=$identity -match '(?i)\bBnP\b|Bits.and.Pieces'
 $rsv=($identity -match '(?i)\bRSV\b|racial.skin.variance|203575') -or (@($rels | Where-Object {$_ -match '(?i)(^|\\)RSV(\\|$)'}).Count -gt 0)
 $ube=@($rels | Where-Object {$_ -match '(?i)(^|\\)!UBE(\\|$)'})
 $race=@($rels | Where-Object {$_ -match '(?i)(^|\\)(femaleorc|maleorc|(?:wood|dark|high)elf(?:female|male)|(?:female|male)(?:wood|dark|high)elf)(\\|$)'})
 return [pscustomobject]@{BnP=$bnp;RSV=$rsv;UBE=$ube.Count;Race=$race.Count}
}
function checkSpecial7($entry,$rels){
 $kind=compatibilityKind7 $entry $rels
 if($kind.RSV){throw 'RSV detected: use Linked Packs for installed loose textures, or BnP RSV Plug & Play. Do not auto-convert. https://www.nexusmods.com/skyrimspecialedition/mods/203575'}
}

function stripTextureWrapper71([string]$rel){
 $rel=$rel.Replace('/','\')
 while($rel -match '^(?:payload\\|Data\\textures\\|textures\\)'){$rel=$rel.Substring($Matches[0].Length)}
 return $rel
}
function canonicalSkinPath71([string]$rel){
 $rel=stripTextureWrapper71 $rel
 # Use the actual UBE root, never move UBE files into conventional body folders.
 if($rel -match '(?i)(?:^|\\)(!UBE\\.+)$'){return [pscustomobject]@{Path=$Matches[1];Known=$true}}
 # Retain exact paths of game/custom races and unique characters below actors/character.
 if($rel -match '(?i)(?:^|\\)actors\\character\\(.+)$'){return [pscustomobject]@{Path=('actors\character\'+$Matches[1]);Known=$true}}
 # Bare standard/racial directories, including variants nested under a source wrapper.
 if($rel -match '(?i)(?:^|\\)((?:female|male|mouth|femaleorc|maleorc|(?:argonian|khajiit|breton|imperial|redguard|nord|woodelf|darkelf|highelf|snowelf|orc)(?:female|male)|(?:female|male)(?:argonian|khajiit|breton|imperial|redguard|nord|woodelf|darkelf|highelf|snowelf|orc))\\[^\\]+\.dds)$'){return [pscustomobject]@{Path=('actors\character\'+$Matches[1]);Known=$true}}
 # Only infer completely loose conventional files with unambiguous names.
 if($rel -notmatch '\\'){
  if($rel -match '^(female|male)headorc(?:_[a-z0-9]+)*\.dds$'){return [pscustomobject]@{Path=('actors\character\'+$Matches[1]+'orc\'+$rel);Known=$true}}
  if($rel -match '^(female|male)(?:body|hands|head(?:vampire)?)(?:_[a-z0-9]+)*\.dds$'){return [pscustomobject]@{Path=('actors\character\'+$Matches[1]+'\'+$rel);Known=$true}}
 }
 # Unknown/custom texture paths are preserved, not flattened into another race.
 return [pscustomobject]@{Path=$rel;Known=$false}
}
function writePackZip71($base,$partial){
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $z=[IO.Compression.ZipFile]::Open($partial,[IO.Compression.ZipArchiveMode]::Create)
 try{
  foreach($file in getfiles $base){
   $rel=(relative $base $file.FullName).Replace('\','/')
   [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,$file.FullName,$rel,[IO.Compression.CompressionLevel]::Optimal)
  }
 }finally{$z.Dispose()}
 # Confirm all generated FOMOD source paths exist in the completed ZIP, and
 # folder mappings explicitly land in the expected Data directory.
 $z=[IO.Compression.ZipFile]::OpenRead($partial)
 try{
  $entries=@{};foreach($e in $z.Entries){if($entries.ContainsKey($e.FullName)){throw "Duplicate archive path: $($e.FullName)"};$entries[$e.FullName]=$true}
  $cfg=$z.GetEntry('fomod/ModuleConfig.xml')
  if(!$cfg){throw 'Generated FOMOD configuration missing'}
  $sr=New-Object IO.StreamReader($cfg.Open());try{[xml]$xml=$sr.ReadToEnd()}finally{$sr.Dispose()}
  foreach($node in $xml.SelectNodes('//requiredInstallFiles/* | //plugin/files/*')){
   $src=$node.GetAttribute('source').Replace('\','/').TrimEnd('/');$dst=$node.GetAttribute('destination').Replace('\','/').TrimEnd('/')
   if($node.LocalName -eq 'folder'){
    if($dst -notin @('textures','SKSE')){throw "Invalid generated FOMOD folder destination: $dst"}
    $mappedFiles=@($entries.Keys | Where-Object {$_.StartsWith($src+'/',[StringComparison]::OrdinalIgnoreCase)})
    if(!$mappedFiles.Count){throw "Missing FOMOD folder: $src"}
    foreach($path in $mappedFiles){
     $suffix=$path.Substring($src.Length+1)
     if($dst -eq 'textures' -and ($suffix -notmatch '^OSkin/[^/]+/.+\.dds$' -or $suffix -match '[^\x20-\x7e]')){throw "Invalid installed skin path: $dst/$suffix"}
     if($dst -eq 'SKSE' -and $suffix -notmatch '^Plugins/OSkin/oskin_packs/[^/]+\.json$'){throw "Invalid installed linked pack path: $dst/$suffix"}
    }
   }elseif($node.LocalName -eq 'file'){if(!$entries.ContainsKey($src)){throw "Missing FOMOD file: $src"}}
  }
 }finally{$z.Dispose()}
}

function exportPack($entries,$name,$outDir,$isMerge){
 $name=cleanName (($name -replace '^OSkin(?: Pack)? - ','').Trim());$base=tmpdir;$packRoot=Join-Path $base 'textures\OSkin';[void][IO.Directory]::CreateDirectory($packRoot)
 $count=0;$packs=@{};$warnings=@();$sourceLines=@()
 foreach($entry in $entries){
  $m=$entry.Meta;$sourceLines+= ("Source: "+$m.Source+" | Name: "+$m.Name+" | Author: "+$m.Author+" | Version: "+$m.Version+" | Website: "+$m.Website);foreach($opt in $m.Options){$sourceLines+= "Choice: $opt"};if($m.Description){$sourceLines+= "Description: "+$m.Description}
  $root=Join-Path $entry.Root 'textures';$dds=@(getfiles $root | Where-Object {$_.Extension -ieq '.dds'});if(!$dds.Count){throw "No DDS: $root"}
  checkSpecial7 $entry @($dds | ForEach-Object {relative $root $_.FullName})
  $items=@();foreach($file in $dds){$rel=stripTextureWrapper71 (relative $root $file.FullName);$pn=$name;if($rel -match '^OSkin\\([^\\]+)\\(.+)$'){$pn=if($isMerge){$name}else{cleanName $Matches[1]};$rel=$Matches[2]};$normalized=canonicalSkinPath71 $rel;$rel=$normalized.Path;if($rel -match '[^\x20-\x7e]'){throw "Non-ASCII texture path cannot be safely mapped: $rel. Select a standard installed variant or rename the custom path in its source mod."};$ube=$rel -match '(^|\\)!UBE(\\|$)';if(!$normalized.Known -and $warnings.Count -lt 50){$warnings+= "Unknown custom path retained: $rel"};$items+= [pscustomobject]@{File=$file;Rel=$rel;Pack=$pn;UBE=$ube}}
  # All UBE files are always separated into dedicated packs (even when only UBE is present).
  foreach($item in $items){$pn=packNameFor $item.Pack $item.UBE;$dest=safePath (Join-Path $packRoot $pn) $item.Rel;[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
   if(Test-Path -LiteralPath $dest){if((Get-FileHash -LiteralPath $dest).Hash -ne (Get-FileHash -LiteralPath $item.File.FullName).Hash){throw "Conflicting textures: $pn / $($item.Rel). Choose one variant."}}
   else{Copy-Item -LiteralPath $item.File.FullName -Destination $dest;$count++}
   if(!$packs.ContainsKey($pn)){$packs[$pn]=@{Count=0;UBE=$item.UBE;Head=$false;Body=$false;Recognized=$false}}
   $p=$packs[$pn];if($p.UBE -ne $item.UBE){throw "UBE/non-UBE name collision: $pn"};$p.Count++;if($item.Rel -match '(?i)(head|!UBE\\Head\\)'){$p.Head=$true};if($item.Rel -match '(?i)(body|!UBE\\Body\\)'){$p.Body=$true};if($item.Rel -match '(?i)(female|male|!UBE|mouth|teeth|goamear|argonian|khajiit|genital|tng|hands|head|body)'){$p.Recognized=$true}
  }
 }
 if(!$count){throw 'No DDS textures exported'}
 $packLines=@();foreach($pn in ($packs.Keys | Sort-Object)){$p=$packs[$pn];$packLines+= "$pn : $($p.Count) DDS; UBE=$($p.UBE)";if($p.UBE -and $p.Head -and !$p.Body){$warnings+= "$pn : UBE head without body; merge matching UBE sources before converting"};if($p.Body -and !$p.Head){$warnings+= "$pn : body without head (possible neck seam; partial packs supported)"};if(!$p.Recognized){$warnings+= "$pn : custom texture paths; OSkin recognition not verified"}}
 $title='OSkin Pack - '+(gamePackName72 $name);$description="Unofficial personal conversion for OSkin NG 1.3.0. Requires OSkin NG in Skyrim SE/AE. Textures are copied unless an explicit optimization was selected. Install this pack using MO2. Choose matching body UVs. Do not redistribute without the original author's permission. "+($sourceLines -join ' | ')
 $authors=@($entries | ForEach-Object {$_.Meta.Author} | Where-Object {$_} | Select-Object -Unique);$author=if($authors.Count){$authors -join '; '}else{'Original author not supplied'}
 $web=@($entries | ForEach-Object {$_.Meta.Website} | Where-Object {$_} | Select-Object -Unique);$website=if($web.Count -eq 1){$web[0]}else{''}
 $fm=Join-Path $base 'fomod';[void][IO.Directory]::CreateDirectory($fm);$T=xmlEscape $title;$D=xmlEscape $description;$A=xmlEscape $author;$W=xmlEscape $website
 $info=@"
<?xml version="1.0" encoding="utf-8"?>
<fomod><Name>$T</Name><Author>$A</Author><Version>7.3.1-conversion</Version><Description>$D</Description><Website>$W</Website></fomod>
"@
 $previewTag='';if($entries.Count -eq 1 -and $entries[0].Meta.Image -and (Test-Path -LiteralPath $entries[0].Meta.Image -PathType Leaf)){$ext=[IO.Path]::GetExtension($entries[0].Meta.Image).ToLowerInvariant();if($ext -in @('.jpg','.jpeg','.png')){$img='preview'+$ext;Copy-Item -LiteralPath $entries[0].Meta.Image -Destination (Join-Path $fm $img);$previewTag='<image path="fomod\'+$img+'"/>'}}
 $moduleImageTag=$previewTag -replace '<image ','<moduleImage '
 $config=@"
<?xml version="1.0" encoding="utf-8"?>
<config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://qconsulting.ca/fo3/ModConfig5.0.xsd">
 <moduleName>$T</moduleName>$moduleImageTag
 <requiredInstallFiles><folder source="textures" destination="textures" priority="0"/><file source="OSkin-Conversion.txt" destination="OSkin-Conversion.txt"/></requiredInstallFiles>
</config>
"@
 writeUtf8 (Join-Path $fm 'info.xml') $info;writeUtf8 (Join-Path $fm 'ModuleConfig.xml') $config
 $report=@($title,'OSkin Studio 7.3.1 Public Beta | OSkin NG 1.3.0','Unofficial conversion; original authors retain their rights.','OSkin NG: https://www.nexusmods.com/skyrimspecialedition/mods/199146','Install through MO2, activate OSkin NG, then open its menu (K).','No UV conversion. Resizing only if selected; see Choices.','Sources:')+$sourceLines+@('','Packs:')+$packLines+@('','Install root: textures/OSkin/<pack>/... (no payload wrapper)')+@('','Warnings:')+$warnings
 writeUtf8 (Join-Path $base 'OSkin-Conversion.txt') ($report -join [Environment]::NewLine)
 [void][IO.Directory]::CreateDirectory($outDir);$zip=Join-Path $outDir ($title+'.zip');if(Test-Path -LiteralPath $zip){throw "Output already exists: $zip"}
 $partial=Join-Path $outDir ('.OSkin-'+[guid]::NewGuid().ToString('N')+'.tmp');try{writePackZip71 $base $partial;[IO.File]::Move($partial,$zip)}finally{if(Test-Path -LiteralPath $partial){Remove-Item -LiteralPath $partial -Force}}
 $log.AppendText("STAGED: $zip | $count DDS"+[Environment]::NewLine);foreach($warn in $warnings){$log.AppendText("WARN: $warn"+[Environment]::NewLine)}
}
$entries=@(Get-Content -LiteralPath (Join-Path $job 'request.json') -Raw -Encoding UTF8 | ConvertFrom-Json)
$i=0;$failed=0
foreach($e in $entries){
 try{exportPack @($e) $e.Meta.Name (Join-Path $job 'output') $false}catch{$failed++;$log.AppendText("ERROR: $($e.Meta.Name) : $_"+[Environment]::NewLine)}
 $i++;[IO.File]::WriteAllText((Join-Path $job 'progress.count'),[string]$i)
}
[IO.File]::WriteAllText((Join-Path $job 'result.json'),([ordered]@{attempted=$i;failed=$failed}|ConvertTo-Json -Compress))
if($failed){exit 2};exit 0
