# OSkin Studio 7.3.1 — Nexus Review / Public Beta

Independent Windows skin-pack preparation utility for Skyrim SE/AE and OSkin NG 1.3.0. Not an official OSkin NG product.

## Source and build

This is a cumulative update of 7.3.0. The complete application consists of the editable GUI script, export worker, artwork, C# launcher, and build command. No inherited native launcher, executable payload extraction, encoded commands, execution-policy override, automatic elevation, or bundled compiled executable is present in this source package.

Requirements: Windows 10/11 x64, Windows PowerShell 5.1 and .NET Framework 4.x. The application does not change Windows script security settings. If scripts are restricted, stop and follow your organization's approved signing or software policy; this package is not signed.

1. Extract the entire archive into one folder outside the game.
2. Run `Run-OSkin-Studio.cmd` to launch the source distribution, if permitted by system policy.
3. To create a Windows executable, run `Build.cmd` from the extracted directory. This uses the installed Microsoft .NET Framework C# compiler, requires no downloads, and creates `OSkin-Studio-7.3.1.exe`. The exe requires the two scripts and assets folder next to it.
4. To run the included test from a Windows PowerShell session, execute `.\tests\Test-Release.ps1`. The test uses synthetic textures only and does not modify Skyrim or MO2.
5. The included GitHub Actions workflow builds and tests on Windows and produces a Windows ZIP. The workflow has not yet been executed.

## Features preserved from 7.3.0

- CBBE/3BA, UNP/BHUNP, UBE and custom skin pack preparation; no UV conversion.
- FOMOD archive output, multiple variants, linked packs, BnP racial normal-map preparation, RSV guidance, texture validation, duplicate discovery, preview and optional resizing.
- MO2 workflow, catalog, diagnostics, metadata, backups and themes.
- English, Czech, German, Polish and Slovak interface; some diagnostic text remains English.

Install OSkin NG separately. For complex FOMODs, first install the source skin using MO2, then convert the installed folder. Keep the matching base skin active. Install the generated FOMOD ZIP in MO2. Use OSkin NG's in-game menu to choose the pack. The target texture path is Data/Textures/OSkin/<pack>/... . Optional 7-Zip, BSArch and Microsoft DirectXTex texconv are not bundled.

## Review and limitations

Only static source comparisons, artwork checks and archive checks have been performed in the Linux preparation environment. The Windows application, compiler output, regression tests and in-game operation have not yet been verified. This is a review candidate, not an already approved Nexus release. The 7.3.0 upload's quarantine reason and VirusTotal detections are unconfirmed.

The 7.3.0 executable was an inherited binary with a Go runtime; this version replaces it with reviewable C# launcher source. It cannot reproduce the quarantined 7.3.0 binary, and no claim is made that the older binary was verified safe.

The GUI calls the Nexus API only on explicit request with a user-supplied key. User settings and catalog remain in %LOCALAPPDATA%/OSkinStudio. Optional external tools run locally when requested. No game assets or third-party skin textures are distributed. Do not redistribute converted skins without original authors' permission.

## Credits and links

- OSkin NG by Aietos: https://www.nexusmods.com/skyrimspecialedition/mods/199146
- Reference: https://www.nexusmods.com/skyrimspecialedition/articles/12655
- OSkin Studio page: https://www.nexusmods.com/skyrimspecialedition/mods/205779
- AI-assisted project development and artwork.
- Source is supplied for inspection and building; publication does not grant additional redistribution permissions for third-party materials.
