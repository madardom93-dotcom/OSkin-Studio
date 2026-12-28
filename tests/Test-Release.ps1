$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
foreach ($name in @('OSkin-Studio.ps1','ExportWorker.ps1')) {
    $file = Join-Path $root $name
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file,[ref]$tokens,[ref]$errors)
    if ($errors.Count) { throw ($errors | Out-String) }
    $content = Get-Content -LiteralPath $file -Raw
    if ($content -match '(?i)-ExecutionPolicy\s+Bypass|FromBase64String|EncodedCommand') { throw "Unexpected launch/embedding pattern in $name" }
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('OSkin test '+[guid]::NewGuid().ToString('N'))
try {
    $inputRoot = Join-Path $testRoot 'source'
    $job = Join-Path $testRoot 'job'
    $tex = Join-Path $inputRoot 'textures\actors\character\female'
    [void][IO.Directory]::CreateDirectory($tex)
    [void][IO.Directory]::CreateDirectory((Join-Path $job 'output'))
    # Synthetic 1x1 32-bit RGBA DDS (not from any game).
    $bytes = New-Object byte[] 132
    $bytes[0]=68; $bytes[1]=68; $bytes[2]=83; $bytes[3]=32
    function Put32([int]$offset,[uint32]$value) { [Array]::Copy([BitConverter]::GetBytes($value),0,$bytes,$offset,4) }
    Put32 4 124; Put32 8 4111; Put32 12 1; Put32 16 1; Put32 20 4
    Put32 76 32; Put32 80 65; Put32 88 32; Put32 92 255; Put32 96 65280; Put32 100 16711680; Put32 104 4278190080; Put32 108 4096
    $bytes[128]=128; $bytes[129]=128; $bytes[130]=128; $bytes[131]=255
    foreach($name in @('femalebody_1.dds','femalehead.dds')) { [IO.File]::WriteAllBytes((Join-Path $tex $name),$bytes) }
    $unicodeName = 'Test ' + [char]0x017D + 'eny'
    $entry = @{ Root=$inputRoot; Meta=@{Name=$unicodeName;Source='Synthetic fixture';Author='Test';Version='1';Website='';Options=@()} }
    ConvertTo-Json -InputObject @($entry) -Depth 10 | Set-Content -LiteralPath (Join-Path $job 'request.json') -Encoding UTF8
    $worker = Join-Path $root 'ExportWorker.ps1'
    & (Join-Path $PSHOME 'powershell.exe') -NoProfile -NonInteractive -File $worker -job $job
    if ($LASTEXITCODE -ne 0) { throw "Worker exited $LASTEXITCODE" }
    $result = Get-Content -LiteralPath (Join-Path $job 'result.json') -Raw | ConvertFrom-Json
    if ($result.attempted -ne 1 -or $result.failed -ne 0) { throw 'Worker result mismatch' }
    $zips = @(Get-ChildItem -LiteralPath (Join-Path $job 'output') -Filter '*.zip' -File)
    if ($zips.Count -ne 1) { throw 'Expected exactly one FOMOD ZIP' }
    $zip = [IO.Compression.ZipFile]::OpenRead($zips[0].FullName)
    try {
        $dds = @($zip.Entries | Where-Object { $_.FullName -like '*.dds' })
        if ($dds.Count -ne 2) { throw 'Incorrect DDS count' }
        foreach($file in $dds) {
            if ($file.FullName -notmatch '^textures/OSkin/Test Zeny - [0-9a-f]{12}/actors/character/female/(femalebody_1|femalehead)\.dds$') { throw "Incorrect path: $($file.FullName)" }
            $stream=$file.Open(); $memory=New-Object IO.MemoryStream
            try { $stream.CopyTo($memory); if ([Convert]::ToBase64String($memory.ToArray()) -ne [Convert]::ToBase64String($bytes)) { throw 'DDS bytes changed' } }
            finally {$stream.Dispose();$memory.Dispose()}
        }
        foreach($required in @('fomod/ModuleConfig.xml','fomod/info.xml','OSkin-Conversion.txt')) {
            if (!$zip.GetEntry($required)) { throw "Missing $required" }
        }
        $reader = New-Object IO.StreamReader($zip.GetEntry('fomod/ModuleConfig.xml').Open())
        try { [xml]$config = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $mapping = $config.SelectSingleNode('//requiredInstallFiles/folder')
        if ($mapping.source -ne 'textures' -or $mapping.destination -ne 'textures') { throw 'Incorrect FOMOD installation path' }
    } finally { $zip.Dispose() }
    Write-Host 'PASS: syntax, synthetic DDS, Unicode pack naming, archive layout and FOMOD mapping'
} finally { if (Test-Path -LiteralPath $testRoot) { Remove-Item -LiteralPath $testRoot -Recurse -Force } }
