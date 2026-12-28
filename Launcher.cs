using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("OSkin Studio")]
[assembly: AssemblyDescription("Independent skin conversion utility for OSkin NG")]
[assembly: AssemblyProduct("OSkin Studio")]
[assembly: AssemblyVersion("7.3.1.0")]
[assembly: AssemblyFileVersion("7.3.1.0")]

internal static class Launcher
{
    [STAThread]
    private static int Main()
    {
        try
        {
            string root = AppDomain.CurrentDomain.BaseDirectory;
            string script = Path.Combine(root, "OSkin-Studio.ps1");
            string worker = Path.Combine(root, "ExportWorker.ps1");
            string assets = Path.Combine(root, "assets");
            if (!File.Exists(script) || !File.Exists(worker) || !Directory.Exists(assets))
                throw new FileNotFoundException("Extract the entire OSkin Studio release before running.");
            string shell = Path.Combine(Environment.SystemDirectory,
                @"WindowsPowerShell\v1.0\powershell.exe");
            if (!File.Exists(shell))
                throw new FileNotFoundException("Windows PowerShell 5.1 is required.");
            var info = new ProcessStartInfo
            {
                FileName = shell,
                Arguments = "-NoLogo -NoProfile -STA -File \"" + script + "\"",
                WorkingDirectory = root,
                UseShellExecute = false,
                CreateNoWindow = false
            };
            using (Process child = Process.Start(info))
            {
                child.WaitForExit();
                if (child.ExitCode != 0)
                    MessageBox.Show("PowerShell exited with code " + child.ExitCode +
                        ". Review the console and Windows script policy.",
                        "OSkin Studio", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return child.ExitCode;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "OSkin Studio", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
