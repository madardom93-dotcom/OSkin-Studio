Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$f=New-Object Windows.Forms.Form; $f.Text='OSkin Studio 7.3.1 - Public Beta | OSkin NG 1.3.0'; $f.ClientSize=New-Object Drawing.Size(1110,650); $f.StartPosition='CenterScreen'; $f.FormBorderStyle='Sizable'; $f.MaximizeBox=$true; $f.MinimumSize=New-Object Drawing.Size(900,620); $f.AutoScaleMode='Dpi'; $f.BackColor=[Drawing.Color]::FromArgb(24,29,39); $f.ForeColor=[Drawing.Color]::White; $f.Font=New-Object Drawing.Font('Segoe UI',10)
function label($text,$x,$y,$w,$h){$b=New-Object Windows.Forms.Label;$b.Text=$text;$b.SetBounds($x,$y,$w,$h);$f.Controls.Add($b);return $b}
function btn($x,$y,$w){$b=New-Object Windows.Forms.Button;$b.SetBounds($x,$y,$w,36);$b.FlatStyle='Flat';$b.BackColor=[Drawing.Color]::FromArgb(48,61,80);$b.ForeColor=[Drawing.Color]::White;$f.Controls.Add($b);return $b}
# Original artwork is stored as ordinary inspectable image files.
$script:appDir=$PSScriptRoot
$script:assetDir=Join-Path $script:appDir 'assets'
function bitmap73([string]$path){
 $img=[Drawing.Image]::FromFile($path)
 try{return [Drawing.Bitmap]::new($img)}finally{$img.Dispose()}
}
$script:icon73=$null
try{$script:icon73=[Drawing.Icon]::new((Join-Path $script:assetDir 'OSkin-Studio.ico'),32,32);$f.Icon=$script:icon73}catch{}
$brand73=New-Object Windows.Forms.PictureBox;$brand73.SetBounds(22,14,48,48);$brand73.SizeMode='Zoom';$f.Controls.Add($brand73)
try{$brand73.Image=bitmap73 (Join-Path $script:assetDir 'logo.png')}catch{}
$head=label 'OSkin Studio' 82 18 500 42;$head.Font=New-Object Drawing.Font('Segoe UI',24,[Drawing.FontStyle]::Bold)
$lang=New-Object Windows.Forms.ComboBox;$lang.SetBounds(650,25,175,30);$lang.DropDownStyle='DropDownList';[void]$lang.Items.AddRange(@('Čeština','English','Deutsch','Polski','Slovenčina'));$f.Controls.Add($lang)
$sub=label '' 25 68 800 28
$a=btn 25 105 190;$r=btn 225 105 140;$clear=btn 375 105 100;$fm=btn 485 105 175;$merge=btn 670 105 155;$fm.Text="FOMOD / Archive"
$l=New-Object Windows.Forms.ListBox;$l.SetBounds(25,150,800,195);$l.BackColor=[Drawing.Color]::FromArgb(35,43,56);$l.ForeColor=[Drawing.Color]::White;$l.SelectionMode='MultiExtended';$l.AllowDrop=$true;$f.Controls.Add($l)
$d=btn 25 360 190;$t=New-Object Windows.Forms.TextBox;$t.SetBounds(225,365,600,30);$t.Text=[Environment]::GetFolderPath('Desktop');$f.Controls.Add($t)
$c=btn 25 410 600;$c.BackColor=[Drawing.Color]::FromArgb(28,110,150);$open=btn 635 410 190
$bar=New-Object Windows.Forms.ProgressBar;$bar.SetBounds(25,460,800,12);$f.Controls.Add($bar)
$log=New-Object Windows.Forms.TextBox;$log.Multiline=$true;$log.ReadOnly=$true;$log.ScrollBars='Vertical';$log.SetBounds(25,485,800,140);$log.BackColor=[Drawing.Color]::FromArgb(35,43,56);$log.ForeColor=[Drawing.Color]::White;$f.Controls.Add($log)
$dict=@(
,@('Převod skinů pro OSkin NG | DDS → ZIP','Přidat skin','Odebrat','Vymazat','Výstupní složka','Převést do ZIP','Otevřít výstup','Vyber složku skinu','Přidej alespoň jeden skin','Hotovo','Chyba')
,@('Skin conversion for OSkin NG | DDS → ZIP','Add skin','Remove','Clear','Output folder','Convert to ZIP','Open output','Select skin folder','Add at least one skin','Finished','Error')
,@('Skin-Konvertierung für OSkin NG | DDS → ZIP','Skin hinzufügen','Entfernen','Leeren','Zielordner','In ZIP konvertieren','Ziel öffnen','Skin-Ordner wählen','Mindestens einen Skin hinzufügen','Fertig','Fehler')
,@('Konwersja skórek OSkin NG | DDS → ZIP','Dodaj skórkę','Usuń','Wyczyść','Folder docelowy','Konwertuj do ZIP','Otwórz folder','Wybierz folder skórki','Dodaj przynajmniej jedną skórkę','Gotowe','Błąd')
,@('Prevod skinov OSkin NG | DDS → ZIP','Pridať skin','Odobrať','Vymazať','Výstupný priečinok','Previesť do ZIP','Otvoriť výstup','Vyber priečinok skinu','Pridaj aspoň jeden skin','Hotovo','Chyba')
)
$lang.Add_SelectedIndexChanged({$script:v=$dict[$lang.SelectedIndex];$sub.Text=$v[0];$a.Text=$v[1];$r.Text=$v[2];$clear.Text=$v[3];$d.Text=$v[4];$c.Text=$v[5];$open.Text=$v[6];$merge.Text=@("Sloučit vybrané","Merge selected","Zusammenführen","Połącz wybrane","Zlúčiť vybrané")[$lang.SelectedIndex];$fm.Text=@('FOMOD / Archiv','FOMOD / Archive','FOMOD / Archiv','FOMOD / Archiwum','FOMOD / Archív')[$lang.SelectedIndex]});$lang.SelectedIndex=0
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$script:temps=@();$script:items=@{};$script:flags=@{}
function tr($cz,$en,$de,$pl,$sk){return @($cz,$en,$de,$pl,$sk)[$lang.SelectedIndex]}
function tmpdir { $p=Join-Path ([IO.Path]::GetTempPath()) ('OSkin7-'+[guid]::NewGuid().ToString('N'));[void][IO.Directory]::CreateDirectory($p);$script:temps+= $p;return $p }
function safePath($root,$rel){
 $base=[IO.Path]::GetFullPath($root).TrimEnd('\');$r=([string]$rel).Replace('/','\');if($r -eq '.'){$r=''};$segments=@($r.Split('\') | Where-Object {$_});$unsafe=@($segments | Where-Object {$_ -eq '.' -or $_ -eq '..' -or $_ -match '[<>:"|?*\x00-\x1f]' -or $_.EndsWith('.') -or $_.EndsWith(' ') -or $_ -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])($|\.)'});if([IO.Path]::IsPathRooted($r) -or $r.Contains(':') -or $unsafe.Count){throw "Unsafe path: $rel"};if(!$r){return $base};$p=[IO.Path]::GetFullPath((Join-Path $base $r));if($p -ne $base -and !$p.StartsWith($base+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Unsafe path: $rel"};return $p
}
function relative($root,$path){return $path.Substring($root.TrimEnd('\').Length).TrimStart('\')}
function readxml($file){$x=New-Object Xml.XmlDocument;$x.XmlResolver=$null;$settings=New-Object Xml.XmlReaderSettings;$settings.DtdProcessing='Prohibit';$reader=[Xml.XmlReader]::Create($file,$settings);try{$x.Load($reader)}finally{$reader.Dispose()};return ,$x}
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
function metadata($root,$fallback){$m=@{Name=$fallback;Author='';Version='';Website='';Source=$fallback;Options=@()};$f=Join-Path $root 'fomod\info.xml';if(Test-Path -LiteralPath $f){$x=readxml $f;foreach($k in @('Name','Author','Version','Website')){$node=$x.SelectSingleNode("/fomod/$k");if($node -and $node.InnerText){$m[$k]=$node.InnerText.Trim()}}};$ini=Join-Path $root 'meta.ini';if(Test-Path -LiteralPath $ini){foreach($line in Get-Content -LiteralPath $ini){if($line -match '^modid\s*=\s*([1-9][0-9]*)\s*$' -and !$m.Website){$m.Website='https://www.nexusmods.com/skyrimspecialedition/mods/'+$Matches[1]};if($line -match '^version\s*=\s*(.+)$' -and !$m.Version){$m.Version=$Matches[1].Trim()}}};return $m}
function textureRoot($root){
 if(Test-Path -LiteralPath (Join-Path $root 'textures') -PathType Container){return $root}
 if(Test-Path -LiteralPath (Join-Path $root 'Data\textures') -PathType Container){return (Join-Path $root 'Data')}
 $leaf=Split-Path $root -Leaf
 if($leaf -ieq 'textures'){return (Split-Path $root -Parent)}
 $c=@(Get-ChildItem -LiteralPath $root -Directory -Force | Where-Object {Test-Path -LiteralPath (Join-Path $_.FullName 'textures') -PathType Container})
 if($c.Count -eq 1){return $c[0].FullName}
 if($c.Count -gt 1){throw 'Multiple texture variants. Select one installed variant.'}
 # Nonstandard loose distributions with an explicit recognizable root.
 $known=@('actors','!UBE','female','male','mouth','femaleorc','woodelffemale','darkelffemale','highelffemale','argonianfemale','khajiitfemale','argonianmale','khajiitmale','bretonfemale','bretonmale','imperialfemale','imperialmale','redguardfemale','redguardmale','nordfemale','nordmale','woodelfmale','darkelfmale','highelfmale','femaleorc','maleorc','snowelffemale','snowelfmale','OSkin')
 $dirs=@(Get-ChildItem -LiteralPath $root -Directory -Force | Where-Object {$_.Name -in $known})
 if($leaf -in $known -or $dirs.Count){
   $stage=tmpdir;$tex=Join-Path $stage 'textures';[void][IO.Directory]::CreateDirectory($tex)
   if($leaf -in $known){$dirs=@(Get-Item -LiteralPath $root)}
   foreach($dir in $dirs){foreach($file in getfiles $dir.FullName){if($file.Extension -ine '.dds'){continue};$dst=safePath (Join-Path $tex $dir.Name) (relative $dir.FullName $file.FullName);[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst));Copy-Item -LiteralPath $file.FullName -Destination $dst}}
   return $stage
 }
 $loose=@(Get-ChildItem -LiteralPath $root -File -Filter '*.dds');if($loose.Count){
   $mapped=@();foreach($file in $loose){$p=canonicalSkinPath71 $file.Name;if(!$p.Known){throw "Unknown loose texture path: $($file.Name). Select the installed mod folder."};$mapped+=[pscustomobject]@{File=$file;Path=$p.Path}}
   $stage=tmpdir;$tex=Join-Path $stage 'textures';foreach($item in $mapped){$dst=safePath $tex $item.Path;[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst));Copy-Item -LiteralPath $item.File.FullName -Destination $dst};return $stage
 }
 throw 'Cannot determine a single installed textures root. Select the installed mod directory in MO2.'
}
function ordered($parent,$tag){if(!$parent){return};$nodes=@($parent.SelectNodes($tag));switch($parent.GetAttribute('order')){'Ascending'{$nodes | Sort-Object { $_.GetAttribute('name') }}'Descending'{$nodes | Sort-Object { $_.GetAttribute('name') } -Descending}default{$nodes}}}
function deps($node){if(!$node){return $true};$values=@();foreach($n in $node.ChildNodes){if($n.NodeType -ne [Xml.XmlNodeType]::Element){continue};switch($n.LocalName){'dependencies'{$values+= (deps $n)}'flagDependency'{$k=$n.GetAttribute('flag');$val='';if($script:flags.ContainsKey($k)){$val=[string]$script:flags[$k]};$values+= ($val -ceq $n.GetAttribute('value'))}'fileDependency'{$values+=(resolveFileDependency $n)}'gameDependency'{$values+=(resolveGameDependency $n)}default{throw "Unsupported external dependency: $($n.LocalName). Install using MO2 first."}}};if($node.GetAttribute('operator') -eq 'Or'){return ($values -contains $true)};return !($values -contains $false)}
function pluginType($p){$d=$p.SelectSingleNode('typeDescriptor');if(!$d){return 'Optional'};$t=$d.SelectSingleNode('type');if($t){return $t.GetAttribute('name')};$d=$d.SelectSingleNode('dependencyType');if(!$d){throw 'Unsupported typeDescriptor'};foreach($pattern in $d.SelectNodes('patterns/pattern')){if(deps ($pattern.SelectSingleNode('dependencies'))){return $pattern.SelectSingleNode('type').GetAttribute('name')}};return $d.SelectSingleNode('defaultType').GetAttribute('name')}
function selectGroup($root,$step,$group,$plugins,$types){
 $w=New-Object Windows.Forms.Form;$w.Text=$step.GetAttribute('name')+' - '+$group.GetAttribute('name');$w.ClientSize=New-Object Drawing.Size(820,500);$w.StartPosition='CenterParent';$w.MinimizeBox=$false;$w.MaximizeBox=$false;$w.FormBorderStyle='FixedDialog';$w.Font=New-Object Drawing.Font('Segoe UI',10)
 $list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(12,12,390,410);$list.CheckOnClick=$true;$list.HorizontalScrollbar=$true;$w.Controls.Add($list)
 $desc=New-Object Windows.Forms.TextBox;$desc.Multiline=$true;$desc.ReadOnly=$true;$desc.ScrollBars='Vertical';$desc.SetBounds(415,12,390,125);$w.Controls.Add($desc)
 $pic=New-Object Windows.Forms.PictureBox;$pic.SizeMode='Zoom';$pic.SetBounds(415,145,390,275);$w.Controls.Add($pic)
 $ok=New-Object Windows.Forms.Button;$ok.Text='OK';$ok.SetBounds(590,448,100,36);$w.Controls.Add($ok);$cancel=New-Object Windows.Forms.Button;$cancel.Text=tr 'Zrušit' 'Cancel' 'Abbrechen' 'Anuluj' 'Zrušiť';$cancel.SetBounds(700,448,105,36);$cancel.DialogResult='Cancel';$w.Controls.Add($cancel);$w.CancelButton=$cancel
 $type=$group.GetAttribute('type');if($type -notin @('SelectAny','SelectAll','SelectExactlyOne','SelectAtMostOne','SelectAtLeastOne')){throw "Unsupported group: $type"};$single=$type -in @('SelectExactlyOne','SelectAtMostOne');$has=$false
 for($i=0;$i -lt $plugins.Count;$i++){ $kind=$types[$i];if($kind -notin @('Required','Recommended','Optional','NotUsable','CouldBeUsable')){throw "Unsupported option type: $kind"};$checked=($type -eq 'SelectAll' -or $kind -eq 'Required' -or ($kind -eq 'Recommended' -and (!$single -or !$has)));if($kind -eq 'NotUsable'){$checked=$false};[void]$list.Items.Add(($plugins[$i].GetAttribute('name')+' ['+$kind+']'),$checked);if($checked){$has=$true} }
 $list.Add_SelectedIndexChanged({$i=$list.SelectedIndex;if($i -lt 0){return};$p=$plugins[$i];$d=$p.SelectSingleNode('description');$desc.Text=if($d){$d.InnerText}else{''};if($pic.Image){$pic.Image.Dispose();$pic.Image=$null};$im=$p.SelectSingleNode('image');if($im){try{$path=safePath $root ($im.GetAttribute('path'));if(Test-Path -LiteralPath $path -PathType Leaf){$image=[Drawing.Image]::FromFile($path);try{$pic.Image=New-Object Drawing.Bitmap($image)}finally{$image.Dispose()}}}catch{}}})
 $ok.Add_Click({$n=$list.CheckedIndices.Count;$valid=!(($type -eq 'SelectExactlyOne' -and $n -ne 1) -or ($type -eq 'SelectAtMostOne' -and $n -gt 1) -or ($type -eq 'SelectAtLeastOne' -and $n -lt 1) -or ($type -eq 'SelectAll' -and $n -ne $plugins.Count));for($i=0;$i -lt $plugins.Count;$i++){if(($types[$i] -eq 'Required' -and !$list.GetItemChecked($i)) -or ($types[$i] -eq 'NotUsable' -and $list.GetItemChecked($i))){$valid=$false}};if(!$valid){[void][Windows.Forms.MessageBox]::Show("Invalid selection: $type / Required / NotUsable");return};$w.DialogResult='OK';$w.Close()})
 try{if($plugins.Count){$list.SelectedIndex=0};if($w.ShowDialog($f) -ne 'OK'){throw 'Cancelled'};return @($list.CheckedIndices | ForEach-Object {[int]$_})}finally{if($pic.Image){$pic.Image.Dispose()};$w.Dispose()}
}
function installFomod($root,$cfg,$dest,$meta){
 $xml=readxml $cfg;$script:flags=@{};$files=@($xml.SelectNodes('/config/requiredInstallFiles/*'));$dep=$xml.SelectSingleNode('/config/moduleDependencies');if($dep -and !(deps $dep)){throw 'Module dependencies not satisfied'}
 foreach($step in ordered ($xml.SelectSingleNode('/config/installSteps')) 'installStep'){
  if(!(deps ($step.SelectSingleNode('visible')))){continue};foreach($group in ordered ($step.SelectSingleNode('optionalFileGroups')) 'group'){
   $plugins=@(ordered ($group.SelectSingleNode('plugins')) 'plugin');if(!$plugins.Count){continue};$types=@($plugins | ForEach-Object {pluginType $_});$chosen=@(selectGroup $root $step $group $plugins $types)
   for($i=0;$i -lt $plugins.Count;$i++){ $p=$plugins[$i];$selected=$chosen -contains $i;if($selected){$meta.Options+= ($step.GetAttribute('name')+' / '+$group.GetAttribute('name')+' / '+$p.GetAttribute('name'));foreach($flag in $p.SelectNodes('conditionFlags/flag')){$script:flags[$flag.GetAttribute('name')]=$flag.InnerText}};foreach($node in $p.SelectNodes('files/*')){if($selected -or $node.GetAttribute('alwaysInstall') -eq 'true' -or ($node.GetAttribute('installIfUsable') -eq 'true' -and $types[$i] -ne 'NotUsable')){$files+= $node}} }
  }
 }
 foreach($pattern in $xml.SelectNodes('/config/conditionalFileInstalls/patterns/pattern')){if(deps ($pattern.SelectSingleNode('dependencies'))){$files+=@($pattern.SelectNodes('files/*'))}}
 $ordered=@();for($i=0;$i -lt $files.Count;$i++){$ordered+= [pscustomobject]@{Node=$files[$i];Priority=[int]$files[$i].GetAttribute('priority');Index=$i}}
 foreach($rec in ($ordered | Sort-Object Priority,Index)){$node=$rec.Node;$source=$node.GetAttribute('source');$targetRel=if($node.HasAttribute('destination')){$node.GetAttribute('destination')}else{$source};$src=safePath $root $source;$target=safePath $dest $targetRel
  if($node.LocalName -eq 'folder'){foreach($item in getfiles $src){if($item.Extension -ine '.dds'){continue};$out=safePath $target (relative $src $item.FullName);[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($out));Copy-Item -LiteralPath $item.FullName -Destination $out -Force}}
  elseif($node.LocalName -eq 'file'){if([IO.Path]::GetExtension($src) -ine '.dds'){continue};if(!$targetRel -or $targetRel.EndsWith('\') -or $targetRel.EndsWith('/')){$target=safePath $target ([IO.Path]::GetFileName($src))};[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target));Copy-Item -LiteralPath $src -Destination $target -Force}
  else{throw "Unsupported file mapping: $($node.LocalName)"}
 }
}
function addItem($root,$meta){$root=textureRoot $root;$key=$root;if($script:items.ContainsKey($key)){return};$script:items[$key]=[pscustomobject]@{Root=$root;Meta=$meta};[void]$l.Items.Add($key);if($script:search6){refreshCatalog}}
function importRoot($root,$source){$cfg=@(getfiles $root | Where-Object {$_.Name -ieq 'ModuleConfig.xml' -and $_.Directory.Name -ieq 'fomod'});if($cfg.Count -gt 1){throw 'Multiple FOMOD roots; select one separately.'};if($cfg.Count -eq 1){$base=$cfg[0].Directory.Parent.FullName;$m=metadata $base $source;$m.Source=$source;$dest=Join-Path (tmpdir) (cleanName $m.Name);[void][IO.Directory]::CreateDirectory($dest);installFomod $base $cfg[0].FullName $dest $m;addItem $dest $m}else{$bsa=@(getfiles $root | Where-Object {$_.Extension -ieq '.bsa'});if($bsa.Count -eq 1 -and !(Test-Path -LiteralPath (Join-Path $root 'textures')) -and !(@(getfiles $root | Where-Object {$_.Extension -ieq '.dds'} | Select-Object -First 1).Count)){$expanded=tmpdir;extractBsa $bsa[0].FullName $expanded;addItem $expanded (metadata $root $source);return};$base=textureRoot $root;$m=metadata $base $source;addItem $base $m}}
function importArchive($file){$root=tmpdir;$ext=[IO.Path]::GetExtension($file);if($ext -ieq '.bsa'){extractBsa $file $root}elseif($ext -ieq '.zip'){$z=[IO.Compression.ZipFile]::OpenRead($file);try{checkZip $z $root;foreach($e in $z.Entries){$path=safePath $root $e.FullName;if(!$e.Name){[void][IO.Directory]::CreateDirectory($path);continue};[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path));[IO.Compression.ZipFileExtensions]::ExtractToFile($e,$path,$false)}}finally{$z.Dispose()}}elseif($ext -in @('.7z','.rar')){$seven=Join-Path $env:ProgramFiles '7-Zip\7z.exe';if(!(Test-Path -LiteralPath $seven)){throw 'Install 7-Zip for RAR/7z.'};& $seven x '-y' "-o$root" $file | Out-Null;if($LASTEXITCODE -ne 0){throw '7-Zip extraction failed'}}else{throw 'Unsupported archive'};importRoot $root ([IO.Path]::GetFileNameWithoutExtension($file))}
function addskin($path){try{if(Test-Path -LiteralPath $path -PathType Leaf){importArchive $path}else{# Prefer installed mod directories even when they retain fomod metadata.
  if(Test-Path -LiteralPath (Join-Path $path 'textures') -PathType Container){$m=metadata $path (Split-Path $path -Leaf);$m.Name=Split-Path $path -Leaf;addItem $path $m}else{importRoot $path (Split-Path $path -Leaf)}
 }}catch{$log.AppendText("$path : $_"+[Environment]::NewLine)}}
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
 $log.AppendText("OK: $zip | $count DDS"+[Environment]::NewLine);foreach($warn in $warnings){$log.AppendText("WARN: $warn"+[Environment]::NewLine)}
}
$a.Add_Click({$p=New-Object Windows.Forms.FolderBrowserDialog;$p.Description=$v[7];if($p.ShowDialog() -eq 'OK'){addskin $p.SelectedPath}})
$fm.Add_Click({$p=New-Object Windows.Forms.OpenFileDialog;$p.Filter='Archives (*.zip;*.7z;*.rar;*.bsa)|*.zip;*.7z;*.rar;*.bsa';$p.Multiselect=$true;if($p.ShowDialog() -eq 'OK'){foreach($file in $p.FileNames){addskin $file}}})
$l.Add_DragEnter({if($_.Data.GetDataPresent([Windows.Forms.DataFormats]::FileDrop)){$_.Effect='Copy'}})
$l.Add_DragDrop({foreach($path in $_.Data.GetData([Windows.Forms.DataFormats]::FileDrop)){addskin $path}})
$r.Add_Click({foreach($item in @($l.SelectedItems)){$script:items.Remove([string]$item);$l.Items.Remove($item)};if($script:search6){refreshCatalog}})
$clear.Add_Click({$l.Items.Clear();$script:items.Clear();if($script:search6){refreshCatalog}})
$d.Add_Click({$p=New-Object Windows.Forms.FolderBrowserDialog;if($p.ShowDialog() -eq 'OK'){$t.Text=$p.SelectedPath}})
$open.Add_Click({if(Test-Path -LiteralPath $t.Text){Invoke-Item -LiteralPath $t.Text}})
$c.Add_Click({try{startExportJob}catch{err $_}})
$merge.Add_Click({try{$selected=@($l.SelectedItems);if($selected.Count -lt 2){throw 'Select two or more compatible sources (e.g. UBE body and head).'};Add-Type -AssemblyName Microsoft.VisualBasic;$name=[Microsoft.VisualBasic.Interaction]::InputBox((tr 'Název společného balíčku' 'Combined pack name' 'Gemeinsamer Paketname' 'Nazwa wspólnego pakietu' 'Názov spoločného balíka'),'OSkin Studio','Combined skin');if(!$name){return};$entries=@($selected | ForEach-Object {$script:items[[string]$_]});exportPack $entries $name $t.Text $true}catch{$log.AppendText("Merge: $_"+[Environment]::NewLine)}})
$f.Add_FormClosed({foreach($tmp in $script:temps){Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue}})
# Ultimate tools: all source textures remain read-only.
$settingsPath=Join-Path $env:LOCALAPPDATA 'OSkinStudio\settings.json'
$script:settings=@{mods='';texconv='';language=0;bsarch='';profile='';gameData='';theme='dark';output=''}
try{if(Test-Path -LiteralPath $settingsPath){$q=Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json;foreach($k in @('mods','texconv','language','bsarch','profile','gameData','theme','output')){if($null -ne $q.$k){$script:settings[$k]=$q.$k}}}}catch{}
function saveSettings {try{[void][IO.Directory]::CreateDirectory((Split-Path $settingsPath -Parent));atomicText $settingsPath ($script:settings | ConvertTo-Json)}catch{$log.AppendText("Settings: $_"+[Environment]::NewLine)}}
function localText($cz,$en,$de,$pl,$sk){tr $cz $en $de $pl $sk}
function say($msg){$log.AppendText(([string]$msg)+[Environment]::NewLine)}
function err($msg){say $msg;[void][Windows.Forms.MessageBox]::Show([string]$msg,'OSkin Studio')}
function selectedEntries { $keys=@($l.SelectedItems);if(!$keys.Count){$keys=@($l.Items)};foreach($key in $keys){$script:items[[string]$key]} }
function chooseOne { $x=@(selectedEntries);if($x.Count -ne 1){throw (tr 'Vyber jeden skin.' 'Select one skin.' 'Einen Skin wählen.' 'Wybierz jedną skórkę.' 'Vyber jeden skin.')};return $x[0] }
function pickFolder($caption,$initial){$dlg=New-Object Windows.Forms.FolderBrowserDialog;$dlg.Description=$caption;if($initial -and (Test-Path -LiteralPath $initial)){$dlg.SelectedPath=$initial};try{if($dlg.ShowDialog($f) -eq 'OK'){return $dlg.SelectedPath}}finally{$dlg.Dispose()}}
function pickFile($filter){$dlg=New-Object Windows.Forms.OpenFileDialog;$dlg.Filter=$filter;try{if($dlg.ShowDialog($f) -eq 'OK'){return $dlg.FileName}}finally{$dlg.Dispose()}}
function ask($prompt,$value){Add-Type -AssemblyName Microsoft.VisualBasic;return [Microsoft.VisualBasic.Interaction]::InputBox($prompt,'OSkin Studio',$value)}
function findMods {
 $found=New-Object 'System.Collections.Generic.List[string]'
 if($script:settings.mods -and (Test-Path -LiteralPath $script:settings.mods -PathType Container)){$found.Add($script:settings.mods)}
 $roots=@((Join-Path $env:LOCALAPPDATA 'ModOrganizer'))
 foreach($root in $roots){if(!(Test-Path -LiteralPath $root)){continue};foreach($dir in Get-ChildItem -LiteralPath $root -Directory){$ini=Join-Path $dir.FullName 'ModOrganizer.ini';$base=$dir.FullName;$mod=$null;if(Test-Path -LiteralPath $ini){foreach($line in Get-Content -LiteralPath $ini){if($line -match '^base_directory=(.*)$'){$base=$Matches[1].Trim('"').Replace('/','\')}elseif($line -match '^mod_directory=(.*)$'){$mod=$Matches[1].Trim('"').Replace('/','\')}}};if(!$mod){$mod=Join-Path $base 'mods'}else{$mod=$mod.Replace('%BASE_DIR%',$base);if(![IO.Path]::IsPathRooted($mod)){$mod=Join-Path $base $mod}};if((Test-Path -LiteralPath $mod -PathType Container) -and !$found.Contains($mod)){$found.Add($mod)}}}
 return $found.ToArray()
}
function chooseMods {
 $c=@(findMods);$initial=if($c.Count){$c[0]}else{''}
 $folder=pickFolder (tr 'Vyber složku mods instance MO2' 'Choose the MO2 instance mods directory' 'MO2-Mods-Ordner wählen' 'Wybierz folder mods MO2' 'Vyber priečinok mods MO2') $initial
 if($folder){if($script:settings.mods -ne $folder){$script:settings.profile='';$script:settings.gameData=''};$script:settings.mods=$folder;saveSettings};return $folder
}
function scanMO2 {
 $root=chooseMods;if(!$root){return};$n=0
 foreach($dir in Get-ChildItem -LiteralPath $root -Directory){try{$tex=Join-Path $dir.FullName 'textures';if(!(Test-Path -LiteralPath $tex -PathType Container)){continue};$known=@('OSkin','!UBE','actors\character\female','actors\character\male','actors\character\femaleorc','actors\character\mouth','actors\character\darkelffemale','female','male');$candidate=$false;foreach($k in $known){if(Test-Path -LiteralPath (Join-Path $tex $k) -PathType Container){$candidate=$true;break}};if(!$candidate){continue};$hit=getfiles $tex | Where-Object {$_.Extension -ieq '.dds' -and ($_.Name -match '(?i)(body|head|hand|feet|mouth|teeth|goamear)' -or $_.FullName -match '(?i)\\(OSkin|!UBE)\\')} | Select-Object -First 1;if(!$hit){continue};$before=$script:items.Count;addskin $dir.FullName;if($script:items.Count -gt $before){$n++}}catch{say "$($dir.Name): $_"}}
 say ("MO2: "+$n+" "+(tr 'nových kandidátů' 'new candidates' 'neue Kandidaten' 'nowych kandydatów' 'nových kandidátov'))
}
# Header reader only reads 148 bytes; estimates all mip levels for usual 2D DDS.
function ddsInfo($path){
 $s=[IO.File]::OpenRead($path);try{$b=New-Object byte[] 148;$n=$s.Read($b,0,148);if($n -lt 128 -or [Text.Encoding]::ASCII.GetString($b,0,4) -ne 'DDS ' -or [BitConverter]::ToUInt32($b,4) -ne 124 -or [BitConverter]::ToUInt32($b,76) -ne 32){throw 'Invalid DDS header'};$h=[int][BitConverter]::ToUInt32($b,12);$w=[int][BitConverter]::ToUInt32($b,16);$m=[Math]::Max(1,[int][BitConverter]::ToUInt32($b,28));if($w -lt 1 -or $h -lt 1 -or $w -gt 32768 -or $h -gt 32768 -or $m -gt 16){throw 'Invalid DDS dimensions/mips'};$four=[Text.Encoding]::ASCII.GetString($b,84,4).Trim([char]0);$bits=[int][BitConverter]::ToUInt32($b,88);$block=0;$fmt=$four;$offset=128;$array=1;$caps=[BitConverter]::ToUInt32($b,112);$is2D=($caps -band 0x200200) -eq 0
 if($four -eq 'DX10'){if($n -lt 148){throw 'Missing DX10 header'};$offset=148;$dx=[BitConverter]::ToUInt32($b,128);$fmt="DXGI $dx";$dim=[BitConverter]::ToUInt32($b,132);$array=[BitConverter]::ToUInt32($b,140);$is2D=$is2D -and $dim -eq 3 -and $array -eq 1 -and ([BitConverter]::ToUInt32($b,136) -band 4) -eq 0;switch($dx){{$_ -in 70,71,72,79,80,81}{$block=8;break}{$_ -in 73,74,75,76,77,78,82,83,84,94,95,96,97,98,99}{$block=16;break}{$_ -in 28,29,87,88,91,93}{$bits=32;break}default{$bits=0}}}
 elseif($four -in @('DXT1','ATI1','BC4U','BC4S')){$block=8}elseif($four -in @('DXT2','DXT3','DXT4','DXT5','ATI2','BC5U','BC5S')){$block=16}elseif(!$four){$fmt="RGB $bits"}else{$bits=0}
 $bytes=0L;$mw=$w;$mh=$h;if($is2D -and ($block -or $bits -in @(8,16,24,32,64,128))){for($i=0;$i -lt $m;$i++){if($block){$bytes += [long][Math]::Ceiling($mw/4.0)*[long][Math]::Ceiling($mh/4.0)*$block}else{$bytes += [long][Math]::Ceiling($mw*$bits/8.0)*$mh};$mw=[Math]::Max(1,[int][Math]::Floor($mw/2));$mh=[Math]::Max(1,[int][Math]::Floor($mh/2))};if($s.Length -lt $offset+$bytes){throw 'Truncated DDS payload'}}
 return [pscustomobject]@{Width=$w;Height=$h;Mips=$m;Format=$fmt;Bytes=$bytes;FileBytes=$s.Length;Is2D=$is2D}
 }finally{$s.Dispose()}
}
function entryDDS($entry){getfiles (Join-Path $entry.Root 'textures') | Where-Object {$_.Extension -ieq '.dds'}}
function textureClass($file){$n=$file.Name;if($n -match '(?i)_(msn|n)\.dds$'){return 'normal'};if($n -match '(?i)_sk\.dds$'){return 'subsurface'};if($n -match '(?i)_s\.dds$'){return 'specular'};return 'diffuse/other'}
function validateSkins {
 $entries=@(selectedEntries);if(!$entries.Count){throw 'No skins selected'};$report=New-Object 'System.Collections.Generic.List[string]';$sum=0L
 foreach($entry in $entries){$files=@(entryDDS $entry);$report.Add("=== $($entry.Meta.Name) | $($files.Count) DDS ===");$hasBody=$false;$hasHead=$false;$hasHands=$false
 foreach($file in $files){try{$i=ddsInfo $file.FullName;$sum+=$i.Bytes;if(!$i.Is2D){$report.Add("WARN non-2D: $($file.Name)")};if($i.Bytes -eq 0){$report.Add("WARN unknown layout: $($file.Name)")};if($i.Width -gt 4096 -or $i.Height -gt 4096){$report.Add("VRAM: $($file.Name) $($i.Width)x$($i.Height)")}}catch{$report.Add("ERROR $($file.FullName): $_")};if($file.Name -match '(?i)body'){$hasBody=$true};if($file.Name -match '(?i)head'){$hasHead=$true};if($file.Name -match '(?i)hand'){$hasHands=$true}}
 if(!$files.Count){$report.Add('ERROR: no DDS')};if($hasBody -and !$hasHead){$report.Add('WARN: body present, head absent (partial pack may be intentional)')};if($hasBody -and !$hasHands){$report.Add('WARN: body present, hands absent (partial pack may be intentional)')}
 };$report.Add(('Estimated known DDS payload: {0:N1} MiB' -f ($sum/1MB)));showReport 'DDS Validator' ($report -join [Environment]::NewLine)
}
function showReport($title,$value){$w=New-Object Windows.Forms.Form;$w.Text=$title;$w.Size=New-Object Drawing.Size(900,600);$w.StartPosition='CenterParent';$box=New-Object Windows.Forms.TextBox;$box.Multiline=$true;$box.ReadOnly=$true;$box.ScrollBars='Both';$box.WordWrap=$false;$box.Dock='Fill';$box.Text=$value;$w.Controls.Add($box);$save=New-Object Windows.Forms.Button;$save.Text=tr 'Uložit protokol' 'Save report' 'Bericht speichern' 'Zapisz raport' 'Uložiť protokol';$save.Dock='Bottom';$save.Add_Click({$sd=New-Object Windows.Forms.SaveFileDialog;$sd.Filter='Text (*.txt)|*.txt';if($sd.ShowDialog($w) -eq 'OK'){writeUtf8 $sd.FileName $box.Text};$sd.Dispose()});$w.Controls.Add($save);try{[void]$w.ShowDialog($f)}finally{$w.Dispose()}}
function duplicates {
 $seen=@{};$out=New-Object 'System.Collections.Generic.List[string]';$count=0;$bytes=0L
 foreach($entry in @(selectedEntries)){foreach($file in entryDDS $entry){$hash=(Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash;if($seen.ContainsKey($hash)){$out.Add("$($file.FullName) = $($seen[$hash])");$count++;$bytes+=$file.Length}else{$seen[$hash]=$file.FullName}}}
 showReport 'Duplicate Finder' (("Duplicates: $count | {0:N1} MiB (nothing deleted)" -f ($bytes/1MB))+[Environment]::NewLine+($out -join [Environment]::NewLine))
}
function getTexconv {
 if($script:settings.texconv -and (Test-Path -LiteralPath $script:settings.texconv -PathType Leaf)){return $script:settings.texconv}
 $cmd=Get-Command texconv.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1;if($cmd){return $cmd.Source}
 $p=pickFile 'Microsoft texconv.exe|texconv.exe';if(!$p){throw 'texconv.exe required: https://github.com/microsoft/DirectXTex/releases'};$script:settings.texconv=$p;saveSettings;return $p
}
function makePreview($file,$picture){
 $native=nativePreview $file.FullName;if($native){if($picture.Image){$picture.Image.Dispose()};$picture.Image=$native;return};$exe=getTexconv;$dir=tmpdir;& $exe '-nologo' '-w' '512' '-h' '512' '-m' '1' '-ft' 'png' '-o' $dir $file.FullName | Out-Null;if($LASTEXITCODE -ne 0){throw 'texconv preview failed'};$png=Get-ChildItem -LiteralPath $dir -File -Filter '*.png' | Select-Object -First 1;if(!$png){throw 'Preview output missing'};$im=[Drawing.Image]::FromFile($png.FullName);try{if($picture.Image){$picture.Image.Dispose()};$picture.Image=New-Object Drawing.Bitmap($im)}finally{$im.Dispose()}
}
function skinManager {
 $entries=@(selectedEntries);if(!$entries.Count){throw 'No skins selected'}
 $w=New-Object Windows.Forms.Form;$w.Text='Skin Manager / DDS';$w.ClientSize=New-Object Drawing.Size(1000,620);$w.StartPosition='CenterParent';$w.Font=New-Object Drawing.Font('Segoe UI',10)
 $combo=New-Object Windows.Forms.ComboBox;$combo.DropDownStyle='DropDownList';$combo.SetBounds(12,12,660,28);foreach($e in $entries){[void]$combo.Items.Add($e.Meta.Name)};$w.Controls.Add($combo)
 $list=New-Object Windows.Forms.ListBox;$list.HorizontalScrollbar=$true;$list.SetBounds(12,52,660,470);$w.Controls.Add($list)
 $pic=New-Object Windows.Forms.PictureBox;$pic.SizeMode='Zoom';$pic.BackColor=[Drawing.Color]::FromArgb(28,33,43);$pic.SetBounds(688,52,300,300);$w.Controls.Add($pic)
 $details=New-Object Windows.Forms.TextBox;$details.Multiline=$true;$details.ReadOnly=$true;$details.SetBounds(688,365,300,155);$w.Controls.Add($details)
 $preview=New-Object Windows.Forms.Button;$preview.Text=tr 'Náhled DDS' 'Preview DDS' 'DDS-Vorschau' 'Podgląd DDS' 'Náhľad DDS';$preview.SetBounds(688,12,150,30);$w.Controls.Add($preview)
 $metaBtn=New-Object Windows.Forms.Button;$metaBtn.Text='Metadata';$metaBtn.SetBounds(850,12,138,30);$w.Controls.Add($metaBtn)
 $script:managerFiles=@()
 $combo.Add_SelectedIndexChanged({$e=$entries[$combo.SelectedIndex];$list.Items.Clear();$script:managerFiles=@(entryDDS $e);foreach($d in $script:managerFiles){[void]$list.Items.Add((relative (Join-Path $e.Root 'textures') $d.FullName))};$details.Text="$($e.Meta.Name)`r`n$($e.Meta.Author)`r`n$($e.Meta.Version)`r`n$($e.Meta.Website)`r`n$($script:managerFiles.Count) DDS";if($pic.Image){$pic.Image.Dispose();$pic.Image=$null}})
 $list.Add_SelectedIndexChanged({if($list.SelectedIndex -lt 0){return};$file=$script:managerFiles[$list.SelectedIndex];if($pic.Image){$pic.Image.Dispose();$pic.Image=$null};try{$i=ddsInfo $file.FullName;$details.Text="$($file.Name)`r`n$($i.Width)x$($i.Height) | $($i.Format)`r`nMipmaps: $($i.Mips)`r`n$(textureClass $file)`r`nVRAM est.: "+('{0:N2} MiB' -f ($i.Bytes/1MB))}catch{$details.Text=[string]$_}})
 $preview.Add_Click({if($list.SelectedIndex -lt 0){return};try{makePreview $script:managerFiles[$list.SelectedIndex] $pic}catch{$details.Text=[string]$_}})
 $metaBtn.Add_Click({try{editMeta $entries[$combo.SelectedIndex];$combo.Items[$combo.SelectedIndex]=$entries[$combo.SelectedIndex].Meta.Name}catch{err $_}})
 $combo.SelectedIndex=0;try{[void]$w.ShowDialog($f)}finally{if($pic.Image){$pic.Image.Dispose()};$w.Dispose();$script:managerFiles=@()}
}
function editMeta($entry){
 $w=New-Object Windows.Forms.Form;$w.Text='FOMOD / Nexus Metadata';$w.ClientSize=New-Object Drawing.Size(660,320);$w.StartPosition='CenterParent';$fields=@{}
 $keys=@('Name','Author','Version','Website','Description','Image');$labels=@((tr 'Název' 'Name' 'Name' 'Nazwa' 'Názov'),(tr 'Autor' 'Author' 'Autor' 'Autor' 'Autor'),(tr 'Verze' 'Version' 'Version' 'Wersja' 'Verzia'),'Nexus URL',(tr 'Popis' 'Description' 'Beschreibung' 'Opis' 'Popis'),(tr 'Obrázek' 'Image' 'Bild' 'Obraz' 'Obrázok'))
 for($i=0;$i -lt $keys.Count;$i++){$y=12+$i*40;$lab=New-Object Windows.Forms.Label;$lab.Text=$labels[$i];$lab.SetBounds(12,$y+4,105,24);$w.Controls.Add($lab);$tb=New-Object Windows.Forms.TextBox;$tb.SetBounds(120,$y,440,28);$tb.Text=[string]$entry.Meta[$keys[$i]];$w.Controls.Add($tb);$fields[$keys[$i]]=$tb}
 $browse=New-Object Windows.Forms.Button;$browse.Text='...';$browse.SetBounds(570,212,70,30);$browse.Add_Click({$p=pickFile 'Images (*.png;*.jpg;*.jpeg)|*.png;*.jpg;*.jpeg';if($p){$fields.Image.Text=$p}});$w.Controls.Add($browse)
 $ok=New-Object Windows.Forms.Button;$ok.Text='OK';$ok.SetBounds(540,265,100,35);$ok.DialogResult='OK';$w.Controls.Add($ok);$w.AcceptButton=$ok
 try{if($w.ShowDialog($f) -eq 'OK'){[void](cleanName $fields.Name.Text);foreach($k in $keys){$entry.Meta[$k]=$fields[$k].Text.Trim()};if($script:search6){refreshCatalog}}}finally{$w.Dispose()}
}
# Export all named rules as a separate MO2-ready ZIP; never modify OSkin's primary config.
function packNames {
 $names=@{}
 foreach($e in @($script:items.Values)){
  $source=Join-Path $e.Root 'textures';$defaultName=cleanName (($e.Meta.Name -replace '^OSkin(?: Pack)? - ','').Trim())
  foreach($d in entryDDS $e){$rel=stripTextureWrapper71 (relative $source $d.FullName);$pn=$defaultName;if($rel -match '^OSkin\\([^\\]+)\\(.+)$'){$pn=cleanName $Matches[1];$rel=$Matches[2]};$ube=$rel -match '(^|\\)!UBE(\\|$)';$name=packNameFor $pn $ube;$names[$name]=$true}
 }
 foreach($linked in $script:linkedNames7.Keys){$names[$linked]=$true};return @($names.Keys | Sort-Object)
}
function saveRules($rules,$name){
 $name=cleanName $name;$base=tmpdir;$dir=Join-Path $base 'SKSE\Plugins\OSkin\oskin_includes';[void][IO.Directory]::CreateDirectory($dir);$json=([ordered]@{skinRules=$rules} | ConvertTo-Json -Depth 12);[void]($json | ConvertFrom-Json);writeUtf8 (Join-Path $dir ($name+'.json')) $json
 [void][IO.Directory]::CreateDirectory($t.Text);$out=Join-Path $t.Text ('OSkin Rules - '+$name+'.zip');if(Test-Path -LiteralPath $out){throw "Already exists: $out"};$partial=Join-Path $t.Text ('.OSkin-'+[guid]::NewGuid()+'.tmp');try{[IO.Compression.ZipFile]::CreateFromDirectory($base,$partial);[IO.File]::Move($partial,$out)}finally{if(Test-Path -LiteralPath $partial){Remove-Item -LiteralPath $partial -Force}};say "OK: $out";showReport 'OSkin JSON' $json
}
function ruleEditor($mix){
 $w=New-Object Windows.Forms.Form;$w.Text=if($mix){'Texture Mixer / OSkin rules'}else{'Race Manager / OSkin rules'};$w.ClientSize=New-Object Drawing.Size(790,660);$w.StartPosition='CenterParent';$w.Font=New-Object Drawing.Font('Segoe UI',10)
 $controls=@{};$names=@(packNames)
 function field($key,$labelText,$y,$default,$options){$lab=New-Object Windows.Forms.Label;$lab.Text=$labelText;$lab.SetBounds(14,$y+4,185,26);$w.Controls.Add($lab);if($null -ne $options){$ctrl=New-Object Windows.Forms.ComboBox;$ctrl.DropDownStyle='DropDown';foreach($x in $options){[void]$ctrl.Items.Add($x)}}else{$ctrl=New-Object Windows.Forms.TextBox};$ctrl.Text=$default;$ctrl.SetBounds(205,$y,560,28);$w.Controls.Add($ctrl);$controls[$key]=$ctrl}
 field 'name' (tr 'Název pravidla' 'Rule name' 'Regelname' 'Nazwa reguły' 'Názov pravidla') 12 'My skin rule' $null
 field 'race' (tr 'Rasy (čárka odděluje)' 'Races (comma separated)' 'Rassen (Komma)' 'Rasy (przecinek)' 'Rasy (čiarka)') 50 '' @('','NordRace','ImperialRace','BretonRace','RedguardRace','HighElfRace','DarkElfRace','WoodElfRace','OrcRace','ArgonianRace','KhajiitRace','ElderRace')
 field 'sex' (tr 'Pohlaví' 'Sex' 'Geschlecht' 'Płeć' 'Pohlavie') 88 '' @('','female','male')
 field 'weight' (tr 'Váha min,max' 'Weight min,max' 'Gewicht min,max' 'Waga min,max' 'Váha min,max') 126 '0,100' $null
 field 'chance' (tr 'Šance %' 'Chance %' 'Chance %' 'Szansa %' 'Šanca %') 164 '100' $null
 field 'npc' 'NPC plugin:FormID' 202 '' $null
 if($mix){$parts=@('diffuse','normal','subsurface','specular','head','headNormal','teeth','ears');for($i=0;$i -lt $parts.Count;$i++){field $parts[$i] $parts[$i] (244+$i*40) '' (@('')+$names)}}else{field 'skin' (tr 'Skiny (odděl středníkem)' 'Skins (semicolon separated)' 'Skins (Semikolon)' 'Skórki (średnik)' 'Skiny (bodkočiarka)') 244 '' (@('','*')+$names);field 'part' 'Parts' 282 '' @('','diffuse','normal','subsurface','specular','head','headNormal','teeth','ears');field 'default' (tr 'Výchozí skin hry' 'Keep game skin' 'Spielskin behalten' 'Skórka gry' 'Predvolený skin') 320 'false' @('false','true')}
 $ok=New-Object Windows.Forms.Button;$ok.Text=tr 'Exportovat pravidla' 'Export rules' 'Regeln exportieren' 'Eksportuj reguły' 'Exportovať pravidlá';$ok.SetBounds(525,600,240,40);$w.Controls.Add($ok)
 $ok.Add_Click({try{
  $name=$controls.name.Text.Trim();if(!$name){throw 'Rule name required'};$base=[ordered]@{};$race=@($controls.race.Text.Split(',') | ForEach-Object {$_.Trim()} | Where-Object {$_});if($race.Count){$base.race=$race};$sex=$controls.sex.Text.Trim();if($sex){if($sex -notin @('female','male')){throw 'Invalid sex'};$base.sex=$sex};$weight=@($controls.weight.Text.Split(',') | ForEach-Object {[int]$_.Trim()});if($weight.Count -ne 2 -or $weight[0] -lt 0 -or $weight[1] -gt 100 -or $weight[0] -gt $weight[1]){throw 'Weight must be min,max from 0 to 100'};if($weight[0] -ne 0 -or $weight[1] -ne 100){$base.weight=$weight};$chance=[int]$controls.chance.Text;if($chance -lt 0 -or $chance -gt 100){throw 'Chance must be 0..100'};if($chance -ne 100){$base.chance=$chance}
  $npc=$controls.npc.Text.Trim();if($npc){if($npc -notmatch '^([^:]+\.(?:esm|esp|esl)):([0-9A-Fa-f]{1,8})$'){throw 'Use Plugin.esp:00012345'};$base.npcFormID=@{};$base.npcFormID[$Matches[1]]=@($Matches[2].PadLeft(8,'0'))}
  $rules=[ordered]@{}
  if($mix){foreach($part in $parts){$skin=$controls[$part].Text.Trim();if(!$skin){continue};$rule=[ordered]@{};foreach($k in $base.Keys){$rule[$k]=$base[$k]};$rule.parts=@($part);$rule.skins=@($skin);$rules[$name+' - '+$part]=$rule}}else{$rule=$base;$part=$controls.part.Text.Trim();if($part){if($part -notin @('diffuse','normal','subsurface','specular','head','headNormal','teeth','ears','femaleGenitals','maleGenitals')){throw 'Invalid part'};$rule.parts=@($part)};if($controls.default.Text -eq 'true'){$rule.gameSkin=$true}else{$skins=@($controls.skin.Text.Split(';') | ForEach-Object {$_.Trim()} | Where-Object {$_});if(!$skins.Count){throw 'Skin name required'};$rule.skins=$skins};$rules[$name]=$rule}
  if(!$rules.Count){throw 'No layers selected'};saveRules $rules $name;$w.Close()
 }catch{err $_}})
 try{[void]$w.ShowDialog($f)}finally{$w.Dispose()}
}
function optimizeSkins {
 $entry=chooseOne;$size=ask (tr 'Maximální rozměr 1024 / 2048 / 4096 nebo P / B / Q' 'Maximum dimension 1024 / 2048 / 4096 or P / B / Q' 'Maximale Größe 1024 / 2048 / 4096 oder P / B / Q' 'Maksymalny rozmiar 1024 / 2048 / 4096 lub P / B / Q' 'Maximálny rozmer 1024 / 2048 / 4096 alebo P / B / Q') '2048';if(!$size){return};if($size -notin @('1024','2048','4096','P','B','Q')){throw 'Invalid size'};$preset=$size.ToUpperInvariant();$labelSize=if($preset -in @('P','B','Q')){$preset}else{([int]$size/1024).ToString()+'K'};$limit=2048;$exe=getTexconv;$stage=tmpdir;$dest=Join-Path $stage 'textures';[void][IO.Directory]::CreateDirectory($dest);$source=Join-Path $entry.Root 'textures';$n=0;$before=0L;$after=0L
 foreach($file in entryDDS $entry){$limit=textureLimit $preset $file;$i=ddsInfo $file.FullName;$before+=$file.Length;$rel=relative $source $file.FullName;if($rel -match '^OSkin\\([^\\]+)\\(.+)$'){$oldPack=$Matches[1];$rest=$Matches[2];$newPack=cleanName ($oldPack+' - '+$labelSize);$rel='OSkin\'+$newPack+'\'+$rest};$out=safePath $dest $rel;[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent));$max=[Math]::Max($i.Width,$i.Height);if($max -le $limit -or !$i.Is2D -or !$i.Bytes){Copy-Item -LiteralPath $file.FullName -Destination $out}else{$ratio=$limit/[double]$max;$nw=[Math]::Max(1,[int][Math]::Round($i.Width*$ratio));$nh=[Math]::Max(1,[int][Math]::Round($i.Height*$ratio));$temp=tmpdir;& $exe '-nologo' '-w' "$nw" '-h' "$nh" '-m' '0' '-o' $temp $file.FullName | Out-Null;if($LASTEXITCODE -ne 0){throw "texconv failed: $($file.Name)"};$converted=Get-ChildItem -LiteralPath $temp -File -Filter '*.dds' | Select-Object -First 1;if(!$converted){throw 'Missing DDS output'};$check=ddsInfo $converted.FullName;if($check.Width -ne $nw -or $check.Height -ne $nh -or $check.Format -ne $i.Format){throw "Output format/dimensions changed unexpectedly: $($file.Name)"};Copy-Item -LiteralPath $converted.FullName -Destination $out;$n++};$after+=(Get-Item -LiteralPath $out).Length}
 $m=@{};foreach($k in $entry.Meta.Keys){$m[$k]=$entry.Meta[$k]};$m.Name+=" - "+$labelSize;$m.Options=@($m.Options)+@("Resized via texconv preset $labelSize; original files unchanged");addItem $stage $m;say ("Optimized copy: $n resized | {0:N1} -> {1:N1} MiB disk DDS" -f ($before/1MB),($after/1MB))
}
function createFomod {
 $entries=@(selectedEntries);if(!$entries.Count){throw 'Select skin sources'}
 $name=ask (tr 'Název instalačního balíčku' 'Installer package name' 'Installername' 'Nazwa instalatora' 'Názov inštalátora') 'OSkin Collection';if(!$name){return};$name=cleanName $name
 $mode=ask (tr '1 = vyber jednu variantu, 2 = vyber více' '1 = choose one variant, 2 = choose multiple' '1 = eine Variante, 2 = mehrere' '1 = jedna, 2 = wiele opcji' '1 = jedna varianta, 2 = viac') '2';if($mode -notin @('1','2')){throw 'Choose 1 or 2'};$groupType=if($mode -eq '1'){'SelectExactlyOne'}else{'SelectAtLeastOne'}
 $base=tmpdir;$fmDir=Join-Path $base 'fomod';[void][IO.Directory]::CreateDirectory($fmDir);$fragments=@();$credits=@();$variantNames=@{};$usedPackNames=@{};$i=0
 foreach($entry in $entries){
  $i++;$nm=cleanName (($entry.Meta.Name -replace '^OSkin(?: Pack)? - ','').Trim());if($variantNames.ContainsKey($nm)){throw "Duplicate variant name: $nm. Rename metadata first."};$variantNames[$nm]=$true;$work=tmpdir;exportPack @($entry) $nm $work $false
  $z=Get-ChildItem -LiteralPath $work -File -Filter '*.zip' | Select-Object -First 1;if(!$z){throw 'Variant ZIP missing'};$id=$i.ToString('000');$dst=Join-Path $base ('variants\'+$id);[void][IO.Directory]::CreateDirectory($dst)
  $zip=[IO.Compression.ZipFile]::OpenRead($z.FullName);try{foreach($e in $zip.Entries){if(!$e.Name -or ($e.FullName.Replace('\','/') -notmatch '^(textures/|OSkin-Conversion\.txt$)')){continue};$target=safePath $dst $e.FullName;[void][IO.Directory]::CreateDirectory((Split-Path $target -Parent));[IO.Compression.ZipFileExtensions]::ExtractToFile($e,$target,$false)}}finally{$zip.Dispose()}
  $variantPackRoot=Join-Path $dst 'textures\OSkin';if($mode -eq '2'){foreach($packDir in Get-ChildItem -LiteralPath $variantPackRoot -Directory){if($usedPackNames.ContainsKey($packDir.Name)){throw "Multiple variants share OSkin pack name: $($packDir.Name). Use single-choice FOMOD."};$usedPackNames[$packDir.Name]=$true}}
  $nmEsc=xmlEscape $nm;$desc=xmlEscape ("Unofficial OSkin NG conversion. "+$entry.Meta.Description+" | Original author: "+$entry.Meta.Author+" | Source: "+$entry.Meta.Website);$image=''
  if($entry.Meta.Image -and (Test-Path -LiteralPath $entry.Meta.Image -PathType Leaf)){$ext=[IO.Path]::GetExtension($entry.Meta.Image).ToLowerInvariant();if($ext -in @('.png','.jpg','.jpeg')){$ir='fomod\preview-'+$id+$ext;Copy-Item -LiteralPath $entry.Meta.Image -Destination (Join-Path $base $ir);$image='<image path="'+$ir+'"/>'}}
  $type=if($i -eq 1){'Recommended'}else{'Optional'};$fragments+= "<plugin name=`"$nmEsc`"><description>$desc</description>$image<files><folder source=`"variants\$id\textures`" destination=`"textures`" priority=`"0`"/><file source=`"variants\$id\OSkin-Conversion.txt`" destination=`"OSkin-Conversion-$id.txt`"/></files><typeDescriptor><type name=`"$type`"/></typeDescriptor></plugin>"
  $credits+= "$nm | $($entry.Meta.Author) | $($entry.Meta.Version) | $($entry.Meta.Website)"
 }
 $title=xmlEscape ('OSkin Pack - '+$name);$desc=xmlEscape ("Unofficial conversion for OSkin NG 1.3.0. Original textures remain the property of their respective creators. "+($credits -join ' | '));$authors=xmlEscape ((@($entries | ForEach-Object {$_.Meta.Author} | Where-Object {$_} | Select-Object -Unique)) -join '; ');if(!$authors){$authors='Original authors not supplied'}
 $config='<?xml version="1.0" encoding="utf-8"?><config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://qconsulting.ca/fo3/ModConfig5.0.xsd"><moduleName>'+$title+'</moduleName><installSteps order="Explicit"><installStep name="OSkin NG"><optionalFileGroups order="Explicit"><group name="Skin variants" type="'+$groupType+'"><plugins order="Explicit">'+($fragments -join '')+'</plugins></group></optionalFileGroups></installStep></installSteps></config>'
 $info='<?xml version="1.0" encoding="utf-8"?><fomod><Name>'+$title+'</Name><Author>'+$authors+'</Author><Version>7.3.1-conversion</Version><Description>'+$desc+'</Description></fomod>'
 [void]([xml]$config);[void]([xml]$info);writeUtf8 (Join-Path $fmDir 'ModuleConfig.xml') $config;writeUtf8 (Join-Path $fmDir 'info.xml') $info
 [void][IO.Directory]::CreateDirectory($t.Text);$out=Join-Path $t.Text ('OSkin Collection - '+$name+'.zip');if(Test-Path -LiteralPath $out){throw 'Output already exists'};$partial=Join-Path $t.Text ('.OSkin-'+[guid]::NewGuid()+'.tmp');try{writePackZip71 $base $partial;[IO.File]::Move($partial,$out)}finally{if(Test-Path -LiteralPath $partial){Remove-Item -LiteralPath $partial -Force}};say "OK: $out"
}
function installMO2 {
 $file=pickFile 'OSkin ZIP (*.zip)|*.zip';if(!$file){return};$mods=chooseMods;if(!$mods){return};$name=cleanName ([IO.Path]::GetFileNameWithoutExtension($file));$target=Join-Path $mods $name;if(Test-Path -LiteralPath $target){throw "Mod already exists: $target"}
 $root=tmpdir;$z=[IO.Compression.ZipFile]::OpenRead($file);try{
  $entries=@($z.Entries | Where-Object {$_.Name});if(@($entries | Where-Object {$_.FullName.Replace('\','/') -match '^variants/'}).Count){throw 'Multi-variant FOMOD: install in MO2 to choose variants.'}
  $payload=@($entries | Where-Object {$_.FullName.Replace('\','/') -match '^(?:payload/)?(?:textures/OSkin/[^/]+/.+\.dds|SKSE/Plugins/OSkin/oskin_packs/[^/]+\.json)$'});$rules=@($entries | Where-Object {$_.FullName.Replace('\','/') -match '^SKSE/Plugins/OSkin/oskin_includes/[^/]+\.json$'})
  if(!$payload.Count -and !$rules.Count){throw 'Not a supported OSkin Studio output ZIP'}
  foreach($e in $payload+$rules){$rel=$e.FullName.Replace('\','/') -replace '^payload/','';if($rel -match '^SKSE/'){ $sr=New-Object IO.StreamReader($e.Open());try{[void]($sr.ReadToEnd() | ConvertFrom-Json)}finally{$sr.Dispose()}};$out=safePath $root $rel;[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent));[IO.Compression.ZipFileExtensions]::ExtractToFile($e,$out,$false)}
  $readme=$entries | Where-Object {$_.FullName -eq 'OSkin-Conversion.txt'} | Select-Object -First 1;if($readme){[IO.Compression.ZipFileExtensions]::ExtractToFile($readme,(Join-Path $root 'OSkin-Conversion.txt'),$false)}
 }finally{$z.Dispose()}
 # Stage on target volume and publish only after successful copy; never overwrite existing mod.
 $staging=Join-Path $mods ('.OSkin-install-'+[guid]::NewGuid());try{[void][IO.Directory]::CreateDirectory($staging);foreach($fileInfo in getfiles $root){$out=safePath $staging (relative $root $fileInfo.FullName);[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent));Copy-Item -LiteralPath $fileInfo.FullName -Destination $out};[IO.Directory]::Move($staging,$target)}finally{if(Test-Path -LiteralPath $staging){Remove-Item -LiteralPath $staging -Recurse -Force}}
 say ("OK: "+$target);[void][Windows.Forms.MessageBox]::Show((tr 'Hotovo. Obnov seznam MO2 a mod aktivuj.' 'Done. Refresh MO2 and enable the mod.' 'Fertig. MO2 aktualisieren und Mod aktivieren.' 'Gotowe. Odśwież MO2 i aktywuj mod.' 'Hotovo. Obnov zoznam MO2 a aktivuj mod.'),'MO2')
}
# Professional: persistent catalog, profile-aware dependencies, preview and background export.
$catalogDir=Join-Path $env:LOCALAPPDATA 'OSkinStudio\Catalog'
$catalogFile=Join-Path $catalogDir 'catalog.json'
$script:catalogReadFailed=$false
$script:job6=$null
function atomicText($path,$value){[void][IO.Directory]::CreateDirectory((Split-Path $path -Parent));$temp=$path+'.'+[guid]::NewGuid().ToString('N')+'.tmp';try{writeUtf8 $temp $value;if(Test-Path -LiteralPath $path){[IO.File]::Replace($temp,$path,$null)}else{[IO.File]::Move($temp,$path)}}finally{if(Test-Path -LiteralPath $temp){Remove-Item -LiteralPath $temp -Force}}}
function checkZip($zip,$root){
 $seen=@{};$bytes=0L;$n=0
 foreach($entry in $zip.Entries){$path=safePath $root $entry.FullName;$n++;if($n -gt 100000){throw 'ZIP entry limit exceeded'};if(!$entry.Name){continue};if($seen.ContainsKey($path)){throw "Duplicate ZIP path: $($entry.FullName)"};$seen[$path]=$true;$bytes+=$entry.Length;if($bytes -gt 60GB){throw 'ZIP expanded size exceeds 60 GiB safety limit'}}
 $drive=New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($root));if($bytes -gt $drive.AvailableFreeSpace){throw 'Insufficient space to extract ZIP'}
}
function extractBsa($file,$root){
 $exe=$script:settings.bsarch;if(!$exe -or !(Test-Path -LiteralPath $exe -PathType Leaf)){$cmd=Get-Command BSArch.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1;if($cmd){$exe=$cmd.Source}else{$exe=pickFile 'BSArch.exe|BSArch.exe'};if(!$exe){throw 'BSArch.exe required for BSA import'};$script:settings.bsarch=$exe;saveSettings}
 & $exe 'unpack' $file $root | Out-Null;if($LASTEXITCODE -ne 0){throw 'BSArch extraction failed'};if(!(@(getfiles $root | Where-Object {$_.Extension -ieq '.dds'}).Count)){throw 'BSA has no loose DDS textures'}
}
function persistCatalog($includeTemporary){
 if($script:catalogReadFailed){if(!$includeTemporary){say 'Catalog unchanged: reading failed.';return};throw 'Catalog could not be read. Back up or repair catalog.json before saving.'}
 [void][IO.Directory]::CreateDirectory($catalogDir);$records=@()
 foreach($entry in @($script:items.Values)){
  $root=$entry.Root;$temp=$false;foreach($p in $script:temps){if($root -eq $p -or $root.StartsWith($p.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){$temp=$true;break}}
  if($temp){if(!$includeTemporary){continue};$target=Join-Path $catalogDir ([guid]::NewGuid().ToString('N'));$dst=Join-Path $target 'textures';[void][IO.Directory]::CreateDirectory($dst);try{foreach($file in entryDDS $entry){$out=safePath $dst (relative (Join-Path $root 'textures') $file.FullName);[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent));Copy-Item -LiteralPath $file.FullName -Destination $out}}catch{Remove-Item -LiteralPath $target -Recurse -Force -ErrorAction SilentlyContinue;throw};$script:items.Remove($root);$entry.Root=$target;$script:items[$target]=$entry;$root=$target}
  if(Test-Path -LiteralPath (Join-Path $root 'textures') -PathType Container){$records+= [pscustomobject]@{Root=$root;Meta=$entry.Meta}}
 }
 atomicText $catalogFile (ConvertTo-Json -InputObject @($records) -Depth 8);if($includeTemporary){refreshCatalog;say "Catalog: $($records.Count) saved"}
}
function loadCatalog {
 if(!(Test-Path -LiteralPath $catalogFile)){return};try{$records=@(Get-Content -LiteralPath $catalogFile -Raw -Encoding UTF8 | ConvertFrom-Json);foreach($rec in $records){if(!$rec -or !(Test-Path -LiteralPath (Join-Path $rec.Root 'textures') -PathType Container)){continue};$m=@{};foreach($p in $rec.Meta.PSObject.Properties){$m[$p.Name]=$p.Value};$m.Options=@($m.Options);$script:items[$rec.Root]=[pscustomobject]@{Root=$rec.Root;Meta=$m}}}catch{$script:catalogReadFailed=$true;say "Catalog: $_"}
}
function textureLimit($preset,$file){
 if($preset -notin @('P','B','Q')){return [int]$preset};if($preset -eq 'B'){return 2048};if($preset -eq 'P'){if($file.Name -match '(?i)head'){return 2048};return 1024};if($file.Name -match '(?i)hand'){return 2048};return 4096
}
function nativePreview($path){
 # Sample from BC1/2/3 first mip directly using random access, only 128x128 output.
 $info=ddsInfo $path;if(!$info.Is2D){return $null};$fmt=$info.Format;$block=0;$offset=128
 switch($fmt){'DXT1'{$block=8}'DXT3'{$block=16}'DXT5'{$block=16}'DXGI 71'{$block=8;$offset=148;$fmt='DXT1'}'DXGI 72'{$block=8;$offset=148;$fmt='DXT1'}'DXGI 74'{$block=16;$offset=148;$fmt='DXT3'}'DXGI 75'{$block=16;$offset=148;$fmt='DXT3'}'DXGI 77'{$block=16;$offset=148;$fmt='DXT5'}'DXGI 78'{$block=16;$offset=148;$fmt='DXT5'}default{return $null}}
 $factor=[Math]::Min(1.0,128.0/[Math]::Max($info.Width,$info.Height));$width=[Math]::Max(1,[int][Math]::Floor($info.Width*$factor));$height=[Math]::Max(1,[int][Math]::Floor($info.Height*$factor));$bmap=New-Object Drawing.Bitmap($width,$height);$stream=[IO.File]::OpenRead($path);$buf=New-Object byte[] $block;$stride=[long][Math]::Ceiling($info.Width/4.0);$previous=-1L
 try{for($y=0;$y -lt $height;$y++){for($x=0;$x -lt $width;$x++){
  $sx=[int][Math]::Floor($x*$info.Width/[double]$width);$sy=[int][Math]::Floor($y*$info.Height/[double]$height);$idx=([long][Math]::Floor($sy/4.0)*$stride+[long][Math]::Floor($sx/4.0));$pix=($sy%4)*4+($sx%4)
  if($idx -ne $previous){[void]$stream.Seek($offset+$idx*$block,[IO.SeekOrigin]::Begin);if($stream.Read($buf,0,$block) -ne $block){throw 'Truncated DDS block'};$previous=$idx;$o=if($block -eq 8){0}else{8};$c0=[int][BitConverter]::ToUInt16($buf,$o);$c1=[int][BitConverter]::ToUInt16($buf,$o+2);$rgb0=@([int][Math]::Round((($c0 -shr 11) -band 31)*255/31),[int][Math]::Round((($c0 -shr 5) -band 63)*255/63),[int][Math]::Round(($c0 -band 31)*255/31));$rgb1=@([int][Math]::Round((($c1 -shr 11) -band 31)*255/31),[int][Math]::Round((($c1 -shr 5) -band 63)*255/63),[int][Math]::Round(($c1 -band 31)*255/31));$indices=[BitConverter]::ToUInt32($buf,$o+4)}
  $sel=($indices -shr (2*$pix)) -band 3;$alpha=255;$rgb=@(0,0,0);for($k=0;$k -lt 3;$k++){switch($sel){0{$rgb[$k]=$rgb0[$k]}1{$rgb[$k]=$rgb1[$k]}2{if($block -eq 8 -and $c0 -le $c1){$rgb[$k]=[int][Math]::Floor(($rgb0[$k]+$rgb1[$k])/2)}else{$rgb[$k]=[int][Math]::Floor((2*$rgb0[$k]+$rgb1[$k])/3)}}3{if($block -eq 8 -and $c0 -le $c1){$alpha=0;$rgb[$k]=0}else{$rgb[$k]=[int][Math]::Floor(($rgb0[$k]+2*$rgb1[$k])/3)}}}}
  if($fmt -eq 'DXT3'){$alpha=(($buf[[int][Math]::Floor($pix/2.0)] -shr (4*($pix%2))) -band 15)*17}elseif($fmt -eq 'DXT5'){$ab=0L;for($j=0;$j -lt 6;$j++){$ab=$ab -bor ([long]$buf[2+$j] -shl (8*$j))};$aidx=($ab -shr (3*$pix)) -band 7;$a0=[int]$buf[0];$a1=[int]$buf[1];if($aidx -eq 0){$alpha=$a0}elseif($aidx -eq 1){$alpha=$a1}elseif($a0 -gt $a1){$alpha=[int][Math]::Floor(((8-$aidx)*$a0+($aidx-1)*$a1)/7)}elseif($aidx -eq 6){$alpha=0}elseif($aidx -eq 7){$alpha=255}else{$alpha=[int][Math]::Floor(((6-$aidx)*$a0+($aidx-1)*$a1)/5)}}
  $bmap.SetPixel($x,$y,[Drawing.Color]::FromArgb([int]$alpha,[int]$rgb[0],[int]$rgb[1],[int]$rgb[2]))
 }};return $bmap}catch{$bmap.Dispose();throw}finally{$stream.Dispose()}
}
function chooseProfile {
 $c=@(findMods);$initialMods=if($c.Count){$c[0]}else{''}
 $mods=pickFolder (tr 'Vyber složku mods instance MO2' 'Choose the MO2 instance mods directory' 'MO2-Mods-Ordner wählen' 'Wybierz folder mods MO2' 'Vyber priečinok mods MO2') $initialMods
 if(!$mods){return $false}
 $initial=if($script:settings.mods -eq $mods -and $script:settings.profile){$script:settings.profile}else{Join-Path (Split-Path $mods -Parent) 'profiles'}
 $p=pickFolder (tr 'Profil MO2 s modlist.txt a plugins.txt' 'MO2 profile with modlist.txt and plugins.txt' 'MO2-Profil mit modlist.txt und plugins.txt' 'Profil MO2 z modlist.txt i plugins.txt' 'Profil MO2 s modlist.txt a plugins.txt') $initial
 if(!$p){return $false};if(!(Test-Path -LiteralPath (Join-Path $p 'modlist.txt') -PathType Leaf) -or !(Test-Path -LiteralPath (Join-Path $p 'plugins.txt') -PathType Leaf)){throw 'MO2 profile files missing'}
 $data=pickFolder 'Skyrim SE/AE Data' $script:settings.gameData
 if(!$data){return $false};if(!(Test-Path -LiteralPath (Join-Path $data 'Skyrim.esm') -PathType Leaf)){throw 'Choose the Skyrim Data directory containing Skyrim.esm'}
 $script:settings.mods=$mods;$script:settings.profile=$p;$script:settings.gameData=$data;saveSettings;return $true
}
function activeModRoots {
 if(!$script:settings.profile -or !$script:settings.mods){throw 'Select MO2 profile and mods directory first'};$modlist=Join-Path $script:settings.profile 'modlist.txt';if(!(Test-Path -LiteralPath $modlist)){throw 'modlist.txt missing'};foreach($line in Get-Content -LiteralPath $modlist){if($line.StartsWith('+')){$p=safePath $script:settings.mods $line.Substring(1);if(Test-Path -LiteralPath $p -PathType Container){$p}}}
}
function ensureProfile {if(!$script:settings.mods -or !(Test-Path -LiteralPath $script:settings.mods -PathType Container) -or !$script:settings.profile -or !(Test-Path -LiteralPath (Join-Path $script:settings.profile 'modlist.txt') -PathType Leaf) -or !$script:settings.gameData -or !(Test-Path -LiteralPath (Join-Path $script:settings.profile 'plugins.txt')) -or !(Test-Path -LiteralPath $script:settings.gameData)){if(!(chooseProfile)){throw 'Profile selection cancelled'}}}
function resolveFileDependency($node){
 ensureProfile;$file=$node.GetAttribute('file');$want=$node.GetAttribute('state');if(!$file -or $want -notin @('Active','Inactive','Missing')){throw 'Unsupported dependency state'};$present=$false
 foreach($root in @($script:settings.gameData)+@(activeModRoots)){if(Test-Path -LiteralPath (safePath $root $file) -PathType Leaf){$present=$true;break}}
 $pluginNames=@(Get-Content -LiteralPath (Join-Path $script:settings.profile 'plugins.txt') | Where-Object {$_ -match '^\*'} | ForEach-Object {$_.Substring(1).Trim()})
 if($file -match '\.(esm|esp|esl)$'){$active=($pluginNames -contains $file);if($file -in @('Skyrim.esm','Update.esm','Dawnguard.esm','HearthFires.esm','Dragonborn.esm') -and $present){$active=$true};if($active -and !$present){throw "Profile plugin listed but file unavailable: $file"};$state=if($active){'Active'}elseif($present){'Inactive'}else{'Missing'}}
 else{if($want -eq 'Inactive'){throw "Inactive state unsupported for non-plugin: $file"};$state=if($present){'Active'}else{'Missing'}}
 return ($state -eq $want)
}
function resolveGameDependency($node){ensureProfile;$exe=Join-Path (Split-Path $script:settings.gameData -Parent) 'SkyrimSE.exe';if(!(Test-Path -LiteralPath $exe)){throw 'SkyrimSE.exe missing'};$actual=(Get-Item -LiteralPath $exe).VersionInfo.FileVersion -replace '[^0-9.].*$','';$require=$node.GetAttribute('version');try{return ([version]$actual -ge [version]$require)}catch{throw 'Unsupported game version dependency'}}
function profileConflicts {
 if(!(chooseProfile)){return};$seen=@{};$out=New-Object 'System.Collections.Generic.List[string]'
 foreach($root in @(activeModRoots)){if(!(Test-Path -LiteralPath (Join-Path $root 'textures'))){continue};foreach($file in getfiles (Join-Path $root 'textures') | Where-Object {$_.Extension -ieq '.dds' -and $_.FullName -match '(?i)\\(OSkin|!UBE|character)\\'}){$rel=relative $root $file.FullName;if($seen.ContainsKey($rel)){$out.Add("$rel : $($seen[$rel]) <> $(Split-Path $root -Leaf)")}else{$seen[$rel]=Split-Path $root -Leaf}}}
 showReport 'MO2 profile / overlapping texture paths' (($out -join [Environment]::NewLine)+[Environment]::NewLine+'Overlaps may be intentional. No load order was modified.')
}
function diagnoseOSkin {
 $p=pickFile 'OSkin logs (*.log;*.txt)|*.log;*.txt';if(!$p){return};$lines=@(Get-Content -LiteralPath $p -Tail 20000);$matches6=@($lines | Where-Object {$_ -match '(?i)warn|error|fail|missing|invalid|duplicate|not found|unknown|exception'});showReport 'OSkin diagnostics' ("$p`r`nMatches: $($matches6.Count)`r`n"+($matches6 -join [Environment]::NewLine))
}
function nexusImport {
 $entry=chooseOne;$id='';if($entry.Meta.Website -match 'nexusmods\.com/skyrimspecialedition/mods/([0-9]+)'){$id=$Matches[1]};$id=ask 'Nexus Skyrim SE mod ID' $id;if(!$id){return};if($id -notmatch '^[1-9][0-9]{0,9}$'){throw 'Invalid mod ID'}
 $secret=ReadNexusKey;if(!$secret){return};try{[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;$res=Invoke-RestMethod -Uri ("https://api.nexusmods.com/v1/games/skyrimspecialedition/mods/$id.json") -Headers @{apikey=$secret;'Application-Name'='OSkin Studio';'Application-Version'='7.3.1'} -TimeoutSec 20 -ErrorAction Stop;$entry.Meta.Author=[string]$res.author;$entry.Meta.Version=[string]$res.version;$entry.Meta.Description=[string]$res.summary;$entry.Meta.Website="https://www.nexusmods.com/skyrimspecialedition/mods/$id";say "Nexus: $($res.name) | $($res.author)"}catch{throw 'Nexus request failed. Check mod ID, key and connection.'}finally{$secret=$null}
}
function ReadNexusKey {
 $w=New-Object Windows.Forms.Form;$w.Text='Nexus Personal API Key (not saved)';$w.ClientSize=New-Object Drawing.Size(540,115);$w.StartPosition='CenterParent';$tb=New-Object Windows.Forms.TextBox;$tb.UseSystemPasswordChar=$true;$tb.SetBounds(14,12,510,28);$w.Controls.Add($tb);$ok=New-Object Windows.Forms.Button;$ok.Text='OK';$ok.DialogResult='OK';$ok.SetBounds(425,58,100,35);$w.Controls.Add($ok);$w.AcceptButton=$ok;try{if($w.ShowDialog($f) -eq 'OK'){return $tb.Text}}finally{$tb.Clear();$w.Dispose()}
}
function backupSkins {
 $dir=pickFolder (tr 'Výstup zálohy' 'Backup destination' 'Sicherungsziel' 'Folder kopii' 'Cieľ zálohy') $t.Text;if(!$dir){return};$entries=@(selectedEntries);if(!$entries.Count){throw 'Select skin sources'}
 foreach($entry in $entries){$name=cleanName $entry.Meta.Name;$file=Join-Path $dir ($name+'-backup-'+[guid]::NewGuid().ToString('N').Substring(0,8)+'.zip');$root=Join-Path $entry.Root 'textures';$stage=tmpdir;$target=Join-Path $stage 'textures';[void][IO.Directory]::CreateDirectory($target);foreach($item in entryDDS $entry){$out=safePath $target (relative $root $item.FullName);[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent));Copy-Item -LiteralPath $item.FullName -Destination $out};writeUtf8 (Join-Path $stage 'metadata.json') ($entry.Meta | ConvertTo-Json -Depth 8);[IO.Compression.ZipFile]::CreateFromDirectory($stage,$file);say "Backup: $file"}
}
function refreshCatalog {
 $query=if($script:search6){$script:search6.Text.Trim()}else{''};$selected=@($l.SelectedItems);$l.BeginUpdate();try{$l.Items.Clear();foreach($entry in @($script:items.Values | Sort-Object {$_.Meta.Name})){if($query -and !(("$($entry.Meta.Name) $($entry.Root) $($entry.Meta.Author)").IndexOf($query,[StringComparison]::OrdinalIgnoreCase) -ge 0)){continue};$idx=$l.Items.Add($entry.Root);if($selected -contains $entry.Root){$l.SetSelected($idx,$true)}}}finally{$l.EndUpdate()};if($script:count6){$script:count6.Text="$($l.Items.Count) / $($script:items.Count)"}
}
function toggleTheme {
 if($script:settings.theme -eq 'dark'){$script:settings.theme='light'}else{$script:settings.theme='dark'};applyTheme;saveSettings
}
function applyTheme {
 $dark=$script:settings.theme -ne 'light';$bg=if($dark){[Drawing.Color]::FromArgb(20,25,35)}else{[Drawing.Color]::FromArgb(241,245,249)};$fg=if($dark){[Drawing.Color]::White}else{[Drawing.Color]::FromArgb(20,30,45)};$panel=if($dark){[Drawing.Color]::FromArgb(34,43,57)}else{[Drawing.Color]::White};$button=if($dark){[Drawing.Color]::FromArgb(48,61,80)}else{[Drawing.Color]::FromArgb(219,231,245)}
 $f.BackColor=$bg;$f.ForeColor=$fg;$scroll6.BackColor=$bg;foreach($ctrl in @($f.Controls)+@($scroll6.Controls)){if($ctrl -is [Windows.Forms.Button]){$ctrl.BackColor=$button;$ctrl.ForeColor=$fg}elseif($ctrl -is [Windows.Forms.ListBox] -or $ctrl -is [Windows.Forms.TextBox]){$ctrl.BackColor=$panel;$ctrl.ForeColor=$fg}elseif($ctrl -is [Windows.Forms.Label]){$ctrl.ForeColor=$fg}}
 $c.BackColor=[Drawing.Color]::FromArgb(15,117,115);$c.ForeColor=[Drawing.Color]::White;$l.Invalidate()
}
function jobControls($busy){
 foreach($control in @($a,$r,$clear,$fm,$merge,$d,$t,$c,$l,$script:search6)+@($side)){$control.Enabled=!$busy}
 $script:cancel6.Enabled=$busy
}
function startExportJob {
 if($script:job6){throw 'Export already running'};$entries=@(selectedEntries);if(!$entries.Count){throw 'No skins selected'};if([string]::IsNullOrWhiteSpace($t.Text)){throw 'Choose an output folder'};$outDir=[IO.Path]::GetFullPath($t.Text);[void][IO.Directory]::CreateDirectory($outDir);$job=Join-Path $outDir ('.OSkin-job-'+[guid]::NewGuid().ToString('N'));[void][IO.Directory]::CreateDirectory($job);$script:temps+=$job
 $process=$null
 try{
  $staged=Join-Path $job 'output';[void][IO.Directory]::CreateDirectory($staged);$data=Join-Path $job 'request.json';writeUtf8 $data (ConvertTo-Json -InputObject @($entries) -Depth 10)
  $worker=Join-Path $script:appDir 'ExportWorker.ps1'
  if(!(Test-Path -LiteralPath $worker -PathType Leaf)){throw 'ExportWorker.ps1 is missing. Extract the complete release archive.'}
  $psi=New-Object Diagnostics.ProcessStartInfo;$psi.FileName=Join-Path $PSHOME 'powershell.exe';$psi.Arguments='-NoProfile -NonInteractive -File "'+$worker+'" -job "'+$job+'"';$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardError=$true;$process=[Diagnostics.Process]::Start($psi);$stderrTask=$process.StandardError.ReadToEndAsync()
  $script:job6=[pscustomobject]@{Process=$process;Dir=$job;Out=$outDir;Cancelled=$false;ErrorTask=$stderrTask};$bar.Maximum=$entries.Count;$bar.Value=0;$log.Clear();jobControls $true;$script:timer6.Start()
 }catch{if($process){try{if(!$process.HasExited){$process.Kill();$process.WaitForExit(3000)|Out-Null}}catch{};try{$process.Dispose()}catch{}};$script:job6=$null;$script:timer6.Stop();jobControls $false;Remove-Item -LiteralPath $job -Recurse -Force -ErrorAction SilentlyContinue;throw}
}
function finishExportJob {
 $j=$script:job6;if(!$j){return};$script:timer6.Stop();try{
  $progress=Join-Path $j.Dir 'progress.log';if(Test-Path -LiteralPath $progress){try{$log.Text=[IO.File]::ReadAllText($progress)}catch{}}
  if($j.Cancelled){say (tr 'Převod zrušen.' 'Export cancelled.' 'Export abgebrochen.' 'Anulowano.' 'Prevod zrušený.')}
  elseif($j.Process.ExitCode -in @(0,2)){
   $result=Join-Path $j.Dir 'result.json';if(!(Test-Path -LiteralPath $result)){throw 'Worker result missing; no archives published'}
   $status=Get-Content -LiteralPath $result -Raw | ConvertFrom-Json
   $published=0;$publishFailed=0
   foreach($file in Get-ChildItem -LiteralPath (Join-Path $j.Dir 'output') -File -Filter '*.zip'){
    $target=Join-Path $j.Out $file.Name
    if(Test-Path -LiteralPath $target){$publishFailed++;say "ERROR: Exists: $target";continue}
    try{[IO.File]::Move($file.FullName,$target);$published++;say "OK: $target"}catch{$publishFailed++;say "ERROR: $_"}
   }
   $bad=[int]$status.failed+$publishFailed
   if($bad -eq 0 -and $published -eq [int]$status.attempted){say ($v[9] + ": $published / $($status.attempted)") }
   else{say ((tr 'Neúplný převod' 'Partial/failed export' 'Unvollständiger Export' 'Niepełny eksport' 'Neúplný prevod') + ": $published / $($status.attempted), errors: $bad")}
  }else{say "Worker exit: $($j.Process.ExitCode)";if($j.ErrorTask -and $j.ErrorTask.IsCompleted){$details=$j.ErrorTask.Result;if($details){say $details}}}
 }catch{say "ERROR: $_"}finally{$j.Process.Dispose();Remove-Item -LiteralPath $j.Dir -Recurse -Force -ErrorAction SilentlyContinue;$script:job6=$null;jobControls $false}
}
function tickExportJob {
 $j=$script:job6;if(!$j){return};try{$p=Join-Path $j.Dir 'progress.count';if(Test-Path -LiteralPath $p){$n=0;if([int]::TryParse([IO.File]::ReadAllText($p),[ref]$n)){$bar.Value=[Math]::Min($bar.Maximum,[Math]::Max(0,$n))}};$p=Join-Path $j.Dir 'progress.log';if(Test-Path -LiteralPath $p){$log.Text=[IO.File]::ReadAllText($p);$log.SelectionStart=$log.TextLength;$log.ScrollToCaret()}}catch{};if($j.Process.HasExited){finishExportJob}
}
function cancelExportJob {if($script:job6){$script:job6.Cancelled=$true;try{if(!$script:job6.Process.HasExited){$script:job6.Process.Kill()}}catch{say "Cancel: $_"}}}

function reportCompatibility7 {
 $lines=@()
 foreach($entry in @(selectedEntries)){
  $root=Join-Path $entry.Root 'textures';$rels=@(entryDDS $entry | ForEach-Object {relative $root $_.FullName});$kind=compatibilityKind7 $entry $rels
  $lines+= "$($entry.Meta.Name): $($rels.Count) DDS"
  if($kind.RSV){$lines+= (tr 'RSV: nepřevádět automaticky. Použij Linked Packs nebo Plug & Play.' 'RSV: do not auto-convert. Use Linked Packs or Plug & Play.' 'RSV: nicht automatisch konvertieren. Linked Packs oder Plug & Play.' 'RSV: nie konwertuj automatycznie. Linked Packs lub Plug & Play.' 'RSV: neprevádzať automaticky. Linked Packs alebo Plug & Play.')}
  if($kind.BnP){$lines+='BnP: FOMOD / one installed race look per pack'}
  if($kind.Race){$lines+="Race-specific paths: $($kind.Race) | Race normal wizard"}
  if($kind.UBE){$lines+="UBE: $($kind.UBE) DDS | separate pack; merge matching body + head sources"}
  if($rels.Count -gt $kind.UBE){$lines+='Standard / custom DDS: '+($rels.Count-$kind.UBE)}
  if(@($rels | Where-Object {$_ -match '(?i)COTR|Charmers'}).Count){$lines+='COtR: custom heads; keep separate, no UV conversion'}
  if(@($rels | Where-Object {$_ -match '(?i)khajiit|argonian'}).Count){$lines+='Beast race: preserve original paths'}
  $lines+=''
 }
 $lines+='https://www.nexusmods.com/skyrimspecialedition/mods/199146';$lines+='https://www.nexusmods.com/skyrimspecialedition/articles/12655'
 showReport 'OSkin NG 1.3.0 / Compatibility' ($lines -join [Environment]::NewLine)
}
function raceNormal7 {
 $entry=chooseOne;$root=Join-Path $entry.Root 'textures'
 $files=@(entryDDS $entry);$rels=@($files | ForEach-Object {relative $root $_.FullName});checkSpecial7 $entry $rels
 if(@($rels | Where-Object {$_ -match '(?i)^OSkin\\|(^|\\)!UBE(\\|$)|COTR|Charmers'}).Count){throw 'Use one conventional installed skin variant, not UBE, COtR or an already converted pack.'}
 $candidates=@()
 for($i=0;$i -lt $files.Count;$i++){
  if($rels[$i] -match '(?i)(^|\\)(femaleorc|maleorc|(?:wood|dark|high)elf(?:female|male)|(?:female|male)(?:wood|dark|high)elf)\\(female|male)head(?:orc)?_msn\.dds$'){
   $candidates += [pscustomobject]@{Rel=$rels[$i];File=$files[$i];Sex=$Matches[3].ToLowerInvariant()}
  }
 }
 if(!$candidates.Count){throw 'No supported human/elf/orc race-specific head normal found.'}
 $options=@();for($i=0;$i -lt $candidates.Count;$i++){$options+="$($i+1): $($candidates[$i].Rel)"}
 $choice=ask ((tr 'Vyber mapu hlavy pro všechny lidské/elfí/orkské rasy (číslo). Pouze odpovídající tělo a UV.' 'Select head normal for all human/elf/orc races (number). Matching body and UV only.' 'Kopf-Normalmap für Menschen/Elfen/Orks wählen (Nummer). Passende Körper-UV nötig.' 'Wybierz normalną mapę głowy dla ludzi/elfów/orków (numer). Wymagane zgodne UV.' 'Vyber mapu hlavy pre ľudí/elfov/orkov (číslo). Len zhodné UV.')+"`n"+($options -join "`n")) '1'
 if(!$choice){return};$idx=0;if(![int]::TryParse($choice,[ref]$idx) -or $idx -lt 1 -or $idx -gt $candidates.Count){throw 'Invalid map number'}
 $chosen=$candidates[$idx-1];$sex=$chosen.Sex
 $name=ask (tr 'Název nové rasové varianty' 'New race variant name' 'Name der Rassenvariante' 'Nazwa wariantu rasowego' 'Názov rasového variantu') ($entry.Meta.Name+' - '+(Split-Path (Split-Path $chosen.Rel -Parent) -Leaf)+' Universal')
 if(!$name){return};$name=cleanName $name
 $stage=tmpdir;$tex=Join-Path $stage 'textures';[void][IO.Directory]::CreateDirectory($tex)
 $exclude=@($candidates | Where-Object {$_.Sex -eq $sex} | ForEach-Object {$_.Rel})
 foreach($file in $files){
  $rel=relative $root $file.FullName
  if($rel -in $exclude -or $rel -match ('(?i)(^|\\)'+$sex+'\\'+$sex+'head_msn\.dds$')){continue}
  $dst=safePath $tex $rel;[void][IO.Directory]::CreateDirectory((Split-Path $dst -Parent));Copy-Item -LiteralPath $file.FullName -Destination $dst
 }
 $dst=safePath $tex ("actors\character\$sex\"+$sex+'head_msn.dds');[void][IO.Directory]::CreateDirectory((Split-Path $dst -Parent));Copy-Item -LiteralPath $chosen.File.FullName -Destination $dst
 $meta=@{};foreach($k in $entry.Meta.Keys){$meta[$k]=$entry.Meta[$k]};$meta.Name=$name;$meta.Options=@($meta.Options)+@("Race normal: $($chosen.Rel) -> actors/character/$sex/${sex}head_msn.dds; other $sex conventional race head normals omitted; no UV conversion")
 addItem $stage $meta;refreshCatalog;say "Race variant added: $name"
}
function linkedPack7 {
 # Source must be an installed, active mod or game Data. Never link an extracted temporary archive.
 $entries=@(selectedEntries);if(!$entries.Count){throw 'Select installed skin sources'}
 ensureProfile
 $active=@(@(activeModRoots)+@($script:settings.gameData) | ForEach-Object {[IO.Path]::GetFullPath($_).TrimEnd('\')})
 $roots=@();$suggest=@();$credits=@()
 foreach($entry in $entries){
  $full=[IO.Path]::GetFullPath($entry.Root).TrimEnd('\')
  if($full -notin $active){throw "Not an active MO2 mod/Data root: $full. Install and enable the original mod first."}
  $root=Join-Path $full 'textures';$roots+=$root;$credits+="Source: $($entry.Meta.Name) | $($entry.Meta.Author) | $($entry.Meta.Website)"
  foreach($d in entryDDS $entry){$rel=relative $root $d.FullName;if($rel -match '(?i)(^|\\)!UBE(\\|$)'){continue};$folder=Split-Path $rel -Parent;if($folder -and $folder -notin $suggest){$suggest+=$folder}}
 }
 if(!$suggest.Count){throw 'No installed loose conventional DDS folders. UBE uses dedicated copied packs.'}
 $name=ask (tr 'Název Linked Packu' 'Linked pack name' 'Linked-Pack-Name' 'Nazwa Linked Pack' 'Názov Linked Packu') ($entries[0].Meta.Name+' Linked')
 if(!$name){return};$name=gamePackName72 $name
 $folders=ask ((tr 'Cesty pod Data/Textures, oddělené středníkem. První má prioritu.' 'Paths under Data/Textures separated by semicolons. First wins.' 'Pfade unter Data/Textures mit Semikolon. Erster gewinnt.' 'Ścieżki pod Data/Textures oddziel średnikiem. Pierwsza wygrywa.' 'Cesty pod Data/Textures oddelené bodkočiarkou. Prvá má prioritu.')+"`n"+(($suggest | Select-Object -First 12) -join "`n")) $suggest[0]
 if(!$folders){return}
 $folderList=@($folders.Split(';') | ForEach-Object {$_.Trim().Replace('\','/')} | Where-Object {$_} | Select-Object -Unique)
 if(!$folderList.Count){throw 'No folders'}
 foreach($folder in $folderList){
  if($folder -match '(?i)(^|/)!UBE(/|$)|^textures/'){throw 'Use paths relative to Data/Textures; keep UBE separate.'}
  $found=$false;foreach($root in $roots){$path=safePath $root $folder;if((Test-Path -LiteralPath $path -PathType Container) -and @(getfiles $path | Where-Object {$_.Extension -ieq '.dds'} | Select-Object -First 1).Count){$found=$true}}
  if(!$found){throw "No loose DDS in selected installed sources: $folder"}
 }
 $key=ask (tr 'Cílový keyFolder (female, male, mouth nebo - pro původní strukturu)' 'Target keyFolder (female, male, mouth or - for original structure)' 'Ziel-keyFolder (female, male, mouth oder - für Originalstruktur)' 'Docelowy keyFolder (female, male, mouth lub - dla oryginalnej struktury)' 'Cieľový keyFolder (female, male, mouth alebo - pre pôvodnú štruktúru)') 'female'
 if(!$key){return};$spec=[ordered]@{folder=$folderList}
 if($key -ne '-') {if($key -notmatch '^[a-zA-Z0-9_]+$'){throw 'Invalid keyFolder'};$spec.keyFolder=$key}
 $variant=ask (tr 'Slovo varianty k odebrání z názvů souborů (- = žádné)' 'Variant word to strip from filenames (- = none)' 'Variantenwort aus Dateinamen entfernen (- = keines)' 'Usuń słowo wariantu z nazw plików (- = brak)' 'Slovo variantu na odstránenie z názvov (- = žiadne)') '-'
 if(!$variant){return};if($variant -ne '-'){if($variant -notmatch '^[a-zA-Z0-9_]+$'){throw 'Invalid variant'};$spec.variant=$variant}
 $map=ask (tr 'Volitelné keys jako JSON: {"MyBody.dds":"female/femalebody_1.dds"}; prázdný cíl soubor vynechá.' 'Optional keys JSON: {"MyBody.dds":"female/femalebody_1.dds"}; empty target excludes file.' 'Optionale keys als JSON; leeres Ziel schließt Datei aus.' 'Opcjonalne keys jako JSON; pusty cel pomija plik.' 'Voliteľné keys ako JSON; prázdny cieľ vynechá súbor.') '{}'
 if(!$map){return};if(!$map.Trim().StartsWith('{') -or !$map.Trim().EndsWith('}')){throw 'keys must be a JSON object'}
 $obj=ConvertFrom-Json -InputObject $map;$keys=[ordered]@{}
 foreach($p in $obj.PSObject.Properties){
  if($p.Name -notmatch '(?i)\.dds$' -or $p.Value -isnot [string] -or ($p.Value -and $p.Value -notmatch '(?i)\.dds$')){throw 'keys requires DDS filename -> DDS path or empty string'}
  [void](safePath $roots[0] $p.Name);if($p.Value){[void](safePath $roots[0] $p.Value)}
  $keys[$p.Name]=$p.Value.Replace('\','/')
 }
 if($keys.Count){$spec.keys=$keys}
 $json=ConvertTo-Json -InputObject $spec -Depth 10;[void](ConvertFrom-Json -InputObject $json)
 $base=tmpdir;$dir=Join-Path $base 'SKSE\Plugins\OSkin\oskin_packs';[void][IO.Directory]::CreateDirectory($dir);writeUtf8 (Join-Path $dir ($name+'.json')) $json
 $fm=Join-Path $base 'fomod';[void][IO.Directory]::CreateDirectory($fm);$title=xmlEscape ('OSkin Linked Pack - '+$name)
 $desc=xmlEscape ("Unofficial OSkin NG 1.3.0 linked pack. Original active mods and loose textures required. No texture copies. "+($credits -join ' | '))
 $config='<?xml version="1.0" encoding="utf-8"?><config><moduleName>'+$title+'</moduleName><requiredInstallFiles><folder source="SKSE" destination="SKSE"/><file source="OSkin-Conversion.txt" destination="OSkin-Conversion.txt"/></requiredInstallFiles></config>'
 $info='<?xml version="1.0" encoding="utf-8"?><fomod><Name>'+$title+'</Name><Author>OSkin Studio conversion; original authors credited in report</Author><Version>7.3.1-conversion</Version><Description>'+$desc+'</Description></fomod>'
 [void]([xml]$config);[void]([xml]$info);writeUtf8 (Join-Path $fm 'ModuleConfig.xml') $config;writeUtf8 (Join-Path $fm 'info.xml') $info
 writeUtf8 (Join-Path $base 'OSkin-Conversion.txt') ((@('OSkin Studio V7 / Linked Pack / OSkin NG 1.3.0','Keep source mods enabled. Only loose textures are supported. First folder wins. No UV conversion.','https://www.nexusmods.com/skyrimspecialedition/articles/12655')+$credits+@($json)) -join "`r`n")
 if(!$t.Text.Trim()){throw 'Select output directory'};[void][IO.Directory]::CreateDirectory($t.Text);$out=Join-Path $t.Text ('OSkin Linked Pack - '+$name+'.zip');if(Test-Path -LiteralPath $out){throw 'Output already exists'}
 $part=$out+'.'+[guid]::NewGuid().ToString('N')+'.tmp';try{writePackZip71 $base $part;[IO.File]::Move($part,$out)}finally{if(Test-Path -LiteralPath $part){Remove-Item -LiteralPath $part -Force}}
 $script:linkedNames7[$name]=$true;say "OK: $out";showReport 'Linked Pack JSON' $json
}
function rsvGuide7 {
 $guide=tr 'BnP RSV: nainstalujte odpovídající tělo, BnP Skin a BnP RSV Patch normálně. Poté OSkin NG 1.3.0 a OSkin - BnP RSV Plug and Play. Starý RSV-SPID a jeho patche vypněte podle návodu integrace. Nepřevádějte BnP RSV automaticky. Pro vlastní RSV konfigurace použijte Linked Packs a ponechte původní textury aktivní.' 'BnP RSV: install matching body, BnP Skin and BnP RSV Patch normally. Then OSkin NG 1.3.0 and OSkin - BnP RSV Plug and Play. Disable old RSV-SPID and its patches as directed by the integration. Do not auto-convert BnP RSV. For custom RSV setups use Linked Packs and keep source textures active.' 'BnP RSV: Körper, BnP Skin und BnP RSV Patch normal installieren. Danach OSkin NG 1.3.0 und Plug and Play. Altes RSV-SPID nach Anleitung deaktivieren. Nicht automatisch konvertieren; eigene RSV-Packs verlinken.' 'BnP RSV: zainstaluj ciało, BnP Skin i BnP RSV Patch normalnie. Potem OSkin NG 1.3.0 i Plug and Play. Wyłącz stary RSV-SPID zgodnie z instrukcją. Nie konwertuj automatycznie; użyj Linked Packs.' 'BnP RSV: nainštalujte telo, BnP Skin a BnP RSV Patch normálne. Potom OSkin NG 1.3.0 a Plug and Play. Starý RSV-SPID vypnite podľa návodu. Neprevádzajte automaticky; použite Linked Packs.'
 showReport 'BnP RSV / Plug & Play' ($guide+"`r`n`r`nhttps://www.nexusmods.com/skyrimspecialedition/mods/203575")
}
$script:linkedNames7=@{}

function about73 {
 $msg=tr 'Neoficiální nástroj pro převod skinů pro Skyrim SE/AE. Není součástí OSkin NG ani jeho oficiální distribuce. Veřejná beta; otestujte výstup ve hře.' 'Unofficial skin conversion utility for Skyrim SE/AE. Not part of OSkin NG or its official distribution. Public beta; test the output in-game.' 'Inoffizielles Werkzeug für Skyrim SE/AE. Nicht Teil von OSkin NG oder seiner offiziellen Distribution. Öffentliche Beta; Ausgabe im Spiel testen.' 'Nieoficjalne narzędzie konwersji dla Skyrim SE/AE. Nie jest częścią OSkin NG. Publiczna beta; sprawdź wynik w grze.' 'Neoficiálny nástroj pre Skyrim SE/AE. Nie je súčasťou OSkin NG ani jeho oficiálnej distribúcie. Verejná beta; otestujte výstup v hre.'
 showReport 'OSkin Studio 7.3.1 / Public Beta' ($msg+"`r`n`r`nOSkin NG 1.3.0 — Aietos`r`nhttps://www.nexusmods.com/skyrimspecialedition/mods/199146`r`nOriginal texture authors retain their rights.")
}
$script:buttonIcons73=@(0..21 | ForEach-Object {Join-Path $script:assetDir ('sidebar-{0:00}.png' -f $_)})
$side=@()
$sideTexts=@(
 ,@('Kompatibilita skinů','Skin compatibility','Skin-Kompatibilität','Zgodność skórek','Kompatibilita skinov')
 ,@('Linked Packs / JSON','Linked Packs / JSON','Linked Packs / JSON','Linked Packs / JSON','Linked Packs / JSON')
 ,@('BnP / rasové normaly','BnP / race normals','BnP / Rassen-Normalmaps','BnP / mapy rasowe','BnP / rasové normaly')
 ,@('RSV / postup instalace','RSV / installation guide','RSV / Installationshilfe','RSV / instalacja','RSV / postup inštalácie')
 ,@('Vyhledat skiny v MO2','Scan MO2 skins','MO2-Skins suchen','Skanuj skórki MO2','Vyhľadať skiny MO2')
 ,@('Skin Manager / DDS','Skin Manager / DDS','Skin Manager / DDS','Skin Manager / DDS','Skin Manager / DDS')
 ,@('Kontrola textur','Texture Validator','Texturprüfung','Sprawdź tekstury','Kontrola textúr')
 ,@('Najít duplicity','Duplicate Finder','Duplikate suchen','Znajdź duplikaty','Nájsť duplicity')
 ,@('Metadata / Nexus','Metadata / Nexus','Metadaten / Nexus','Metadane / Nexus','Metadáta / Nexus')
 ,@('FOMOD Creator MAX','FOMOD Creator MAX','FOMOD Creator MAX','FOMOD Creator MAX','FOMOD Creator MAX')
 ,@('Rasy / distribuce','Race / distribution','Rassen / Verteilung','Rasy / dystrybucja','Rasy / distribúcia')
 ,@('Míchání vrstev','Texture Mixer','Textur-Mixer','Mieszanie warstw','Miešanie vrstiev')
 ,@('Optimalizace VRAM','VRAM Optimizer','VRAM-Optimierung','Optymalizacja VRAM','Optimalizácia VRAM')
 ,@('Instalovat do MO2','Install into MO2','In MO2 installieren','Zainstaluj w MO2','Inštalovať do MO2')
 ,@('Nastavení nástrojů','Tool settings','Werkzeugeinstellungen','Ustawienia narzędzi','Nastavenia nástrojov')
 ,@('Uložit knihovnu','Save library','Bibliothek speichern','Zapisz bibliotekę','Uložiť knižnicu')
 ,@('Diagnostika OSkin','OSkin diagnostics','OSkin-Diagnose','Diagnostyka OSkin','Diagnostika OSkin')
 ,@('MO2 profil / konflikty','MO2 profile / conflicts','MO2-Profil / Konflikte','Profil MO2 / konflikty','MO2 profil / konflikty')
 ,@('Nexus API','Nexus API','Nexus API','Nexus API','Nexus API')
 ,@('Záloha skinů','Backup skins','Skins sichern','Kopia skórek','Záloha skinov')
 ,@('Světlý / tmavý režim','Light / dark mode','Hell / Dunkel','Jasny / ciemny','Svetlý / tmavý režim')
 ,@('O programu','About','Über das Programm','O programie','O programe')
)
$handlers=@(
 {reportCompatibility7},{linkedPack7},{raceNormal7},{rsvGuide7},
 {scanMO2},{skinManager},{validateSkins},{duplicates},{editMeta (chooseOne)},{createFomod},{ruleEditor $false},{ruleEditor $true},{optimizeSkins},{installMO2},{[void](chooseMods);$p=pickFile 'Microsoft texconv.exe|texconv.exe';if($p){$script:settings.texconv=$p;saveSettings}}, {persistCatalog $true},{diagnoseOSkin},{profileConflicts},{nexusImport},{backupSkins},{toggleTheme},{about73}
)
$cap=label 'COMPATIBILITY / TOOLS' 845 68 250 28;$cap.Font=New-Object Drawing.Font('Segoe UI',12,[Drawing.FontStyle]::Bold)
for($i=0;$i -lt $handlers.Count;$i++){$b=btn 845 (105+$i*46) 240;$b.Text=$sideTexts[$i][$lang.SelectedIndex];$b.Tag=$handlers[$i];try{$b.Image=bitmap73 $script:buttonIcons73[$i];$b.ImageAlign='MiddleLeft';$b.TextAlign='MiddleLeft';$b.TextImageRelation='ImageBeforeText';$b.Padding=[Windows.Forms.Padding]::new(8,0,4,0)}catch{};$b.Add_Click({param($sender,$event)try{& $sender.Tag}catch{err $_}});$side+= $b}
$lang.Add_SelectedIndexChanged({for($i=0;$i -lt $side.Count;$i++){$side[$i].Text=$sideTexts[$i][$lang.SelectedIndex]};$script:settings.language=$lang.SelectedIndex;saveSettings})
if([int]$script:settings.language -ge 0 -and [int]$script:settings.language -lt 5){$lang.SelectedIndex=[int]$script:settings.language}

# Responsive sidebar, filter and visible cancellation.
$scroll6=New-Object Windows.Forms.Panel;$scroll6.AutoScroll=$true;$f.Controls.Add($scroll6)
for($i=0;$i -lt $side.Count;$i++){$scroll6.Controls.Add($side[$i]);$side[$i].SetBounds(0,$i*42,222,36);$side[$i].Anchor='Top,Left,Right'}
$script:search6=New-Object Windows.Forms.TextBox;$f.Controls.Add($script:search6)
$searchLabel6=label '' 25 147 140 24
$script:count6=label '0 / 0' 735 147 80 24
$script:cancel6=btn 25 0 125;$script:cancel6.Enabled=$false
$script:timer6=New-Object Windows.Forms.Timer;$script:timer6.Interval=350;$script:timer6.Add_Tick({tickExportJob})
$cancel6.Add_Click({cancelExportJob})
function localizePro {
 $searchLabel6.Text=tr 'Vyhledat skin' 'Find skin' 'Skin suchen' 'Szukaj skórki' 'Vyhľadať skin'
 $cancel6.Text=tr 'Zrušit převod' 'Cancel export' 'Abbrechen' 'Anuluj eksport' 'Zrušiť prevod'
}
function layoutPro {
 $width=$f.ClientSize.Width;$height=$f.ClientSize.Height;$main=$width-290;$left=25;$w=$main-$left-10
 $brand73.SetBounds(22,14,48,48);$head.SetBounds(82,18,[Math]::Min(500,$width-365),40);$lang.SetBounds($width-265,24,235,30);$sub.SetBounds(25,68,$w,28);$cap.SetBounds($main+15,68,250,28)
 $gap=8;$buttonWidth=[int][Math]::Floor(($w-4*$gap)/5);$controls=@($a,$r,$clear,$fm,$merge);for($i=0;$i -lt $controls.Count;$i++){$controls[$i].SetBounds($left+$i*($buttonWidth+$gap),105,$buttonWidth,36)}
 $searchLabel6.SetBounds($left,151,145,24);$search6.SetBounds($left+150,148,$w-235,28);$count6.SetBounds($main-75,151,70,25)
 $dY=$height-265;$l.SetBounds($left,185,$w,[Math]::Max(80,$dY-195));$d.SetBounds($left,$dY,170,36);$t.SetBounds($left+180,$dY+4,$w-180,28)
 $c.SetBounds($left,$dY+49,$w-300,36);$open.SetBounds($main-285,$dY+49,150,36);$cancel6.SetBounds($main-125,$dY+49,115,36)
 $bar.SetBounds($left,$dY+98,$w,12);$log.SetBounds($left,$dY+120,$w,$height-($dY+120)-20)
 $scroll6.SetBounds($main+15,105,250,$height-125)
}
$search6.Add_TextChanged({refreshCatalog})
$l.DrawMode='OwnerDrawFixed';$l.ItemHeight=40
$l.Add_DrawItem({
 param([object]$sender,[System.Windows.Forms.DrawItemEventArgs]$event)
 if($null -eq $event -or $event.Index -lt 0 -or $event.Index -ge $sender.Items.Count){return}
 $key=[string]$sender.Items[$event.Index]
 try{
  $event.DrawBackground()
  $entry=$script:items[$key]
  $title=$key
  if($entry -and $entry.Meta.Name){$title=[string]$entry.Meta.Name}
  $selected=($event.State -band [Windows.Forms.DrawItemState]::Selected) -ne 0
  $color=if($selected){[Drawing.SystemColors]::HighlightText}else{$sender.ForeColor}
  # Calculate each coordinate as a scalar before invoking the typed constructor.
  $bx=[int]$event.Bounds.X;$by=[int]$event.Bounds.Y;$bw=[int]$event.Bounds.Width
  $x=[int]($bx + 8);$y1=[int]($by + 3);$y2=[int]($by + 21)
  $width=[int][Math]::Max(1,($bw - 16))
  $rect1=[Drawing.Rectangle]::new($x,$y1,$width,20)
  $rect2=[Drawing.Rectangle]::new($x,$y2,$width,17)
  $flags=[Windows.Forms.TextFormatFlags]([Windows.Forms.TextFormatFlags]::EndEllipsis -bor [Windows.Forms.TextFormatFlags]::SingleLine)
  [Windows.Forms.TextRenderer]::DrawText($event.Graphics,$title,$sender.Font,$rect1,$color,$flags)
  [Windows.Forms.TextRenderer]::DrawText($event.Graphics,$key,$sender.Font,$rect2,$color,$flags)
  $event.DrawFocusRectangle()
 }catch{
  # An unexpected rendering error must not escape the WinForms paint event.
  try{$event.DrawBackground();[Windows.Forms.TextRenderer]::DrawText($event.Graphics,$key,$sender.Font,$event.Bounds,$event.ForeColor,[Windows.Forms.TextFormatFlags]::EndEllipsis);$event.DrawFocusRectangle()}catch{}
 }
})
$f.Add_Resize({layoutPro})
$lang.Add_SelectedIndexChanged({localizePro})
$f.Add_FormClosing({param($sender,$event)if($script:job6){cancelExportJob;try{$script:job6.Process.WaitForExit(3000)|Out-Null}catch{};if(!$script:job6.Process.HasExited){$event.Cancel=$true;return};finishExportJob};try{$script:settings.output=$t.Text;saveSettings;persistCatalog $false}catch{say "Catalog save: $_"}})
loadCatalog;refreshCatalog;if($script:settings.output){$t.Text=$script:settings.output};localizePro;applyTheme;layoutPro

try{[void]$f.ShowDialog()}finally{foreach($b in $side){if($b.Image){$b.Image.Dispose()}};if($brand73.Image){$brand73.Image.Dispose()};if($script:icon73){$script:icon73.Dispose()}}
