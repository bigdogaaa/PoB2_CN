// Per-user Windows x64 payload extractor, run from the installer's temporary directory.
using System;
using System.IO;
using System.IO.Compression;
using System.Text;

class InstallPoB2
{
    [STAThread]
    static int Main(string[] args)
    {
        if (args.Length != 1) return 2;
        try
        {
            string root = Path.GetFullPath(args[0]).TrimEnd('\\');
            string zip = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "app.zip");
            using (var package = ZipFile.OpenRead(zip))
            {
                foreach (var entry in package.Entries)
                {
                    string file = Path.GetFullPath(Path.Combine(root, entry.FullName));
                    if (!file.StartsWith(root + "\\", StringComparison.OrdinalIgnoreCase)
                        || entry.FullName.Contains(":")) throw new InvalidDataException(entry.FullName);
                    Directory.CreateDirectory(Path.GetDirectoryName(file));
                    entry.ExtractToFile(file, true);
                    if (new FileInfo(file).Length != entry.Length) throw new IOException(file);
                }
            }
            Directory.CreateDirectory(Path.Combine(root, "Builds"));
            string target = Path.Combine(root, "Path of Building 2 CN.exe");
            if (!File.Exists(target)) throw new FileNotFoundException(target);
            string menu = Environment.GetFolderPath(Environment.SpecialFolder.Programs);
            Directory.CreateDirectory(menu);
            string link = Path.Combine(menu, "PoB2 CN.lnk");
            dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell", true));
            dynamic shortcut = shell.CreateShortcut(link);
            shortcut.TargetPath = target;
            shortcut.WorkingDirectory = root;
            shortcut.IconLocation = target + ",0";
            shortcut.Save();
            if (!File.Exists(link)) throw new IOException(link);
            return 0;
        }
        catch (Exception error)
        {
            try { File.WriteAllText(Path.Combine(Path.GetTempPath(), "PoB2-CN-install-error.txt"), error.Message, Encoding.UTF8); }
            catch (IOException) { }
            return 3;
        }
    }
}
