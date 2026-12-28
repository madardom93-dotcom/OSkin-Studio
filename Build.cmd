@echo off
setlocal
cd /d "%~dp0"
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" (
  echo .NET Framework 4.x x64 C# compiler not found.
  exit /b 1
)
"%CSC%" /nologo /target:winexe /platform:x64 /optimize+ /win32icon:"assets\OSkin-Studio.ico" /reference:System.Windows.Forms.dll /out:OSkin-Studio-7.3.1.exe Launcher.cs
if errorlevel 1 exit /b 1
echo Build complete. Keep the scripts and assets next to the executable.
