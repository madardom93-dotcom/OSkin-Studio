# 7.3.1 — Nexus review candidate

- Replaced inherited binary launcher with complete small C# source and standard Microsoft compiler build command.
- Export worker now executes as a visible, separate script, not a decoded payload.
- Removed execution-policy override from worker launch.
- Externalized 22 sidebar PNGs, logo and application icon without changing the interface artwork.
- Updated version metadata and FOMOD reporting; preserved conversion functions.
- Added UTF-8 BOM for Windows PowerShell 5.1 language handling.
- Added worker standard-error capture for failed jobs.
- Added Windows syntax / synthetic conversion regression test and CI build recipe.
- Windows runtime, compiled launcher and game tests pending.

# 7.3.0 — Public Beta

Original app icon, sidebar icons, About screen, product and FOMOD metadata. Retained V7.2 Unicode path handling and V7.1 explicit FOMOD destination paths.
