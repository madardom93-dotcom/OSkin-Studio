# OSkin Studio 7.3.1 — kandidát pro kontrolu Nexus

1. Rozbal celý ZIP do běžné složky mimo Skyrim.
2. Skriptovou verzi spusť pomocí Run-OSkin-Studio.cmd, pokud to dovolují pravidla Windows.
3. Pro sestavení EXE spusť Build.cmd. Na Windows 10/11 x64 s .NET Frameworkem 4.x vytvoří OSkin-Studio-7.3.1.exe. Vedle EXE musí zůstat oba PS1 skripty a složka assets.
4. Test je v tests/Test-Release.ps1; spouští se ve Windows PowerShellu 5.1 a používá syntetické textury.
5. Na GitHub nahraj obsah ZIPu včetně .github/workflows/build.yml pro automatický Windows build.

Změny: nový čitelný C# launcher, samostatný exportní skript, obrázky uložené jako PNG, žádné přepisování starého EXE a žádné obcházení pravidel spouštění PowerShellu. Zachován převodní engine a pět jazyků.

Tento balíček není podepsaný ani schválený Nexusem. Pokud Windows skripty blokuje, respektuj nastavení zabezpečení. Linux neumožnil ověřit spuštění Windows ani zde sestavit EXE standardním C# kompilátorem. Test ve hře je stále nutný. Není zaručena kompatibilita každého skinu.
