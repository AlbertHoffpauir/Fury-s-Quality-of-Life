// Fury's QoL Addon Toolset, the .exe.
// Checks addon files against the rules and lists what to fix, with a fix list to paste into an AI assistant.
// It only reads addon files: it never changes them and never runs them. It never goes online.
//
// Files it writes: its own folder %LOCALAPPDATA%\Fury's Addon Checker (settings and log), a fix list where you
// save one, and the results file for the game in AddOns\FurysQualityOfLifeChecker\Data\Results.lua when that
// addon is installed.
//
//   -AddOns <folder>    open on this AddOns folder (or one addon's own folder)
//   -SelfTest <folder>  for troubleshooting: opens the window, checks the ticked addons (or the first one),
//                       saves a log, the fix list and a picture of the window into <folder>, and closes.
//                       It writes nothing for the game and changes no setting.
using System;
using System.IO;
using System.Windows.Forms;

namespace FurysAddonChecker
{
    static class Program
    {
        public const string Title = "Fury's QoL Addon Toolset";

        [STAThread]
        static int Main(string[] args)
        {
            string addOns = "", selfTest = "";
            for (int i = 0; i + 1 < args.Length; i += 2)
            {
                if (string.Equals(args[i], "-AddOns", StringComparison.OrdinalIgnoreCase)) addOns = args[i + 1];
                else if (string.Equals(args[i], "-SelfTest", StringComparison.OrdinalIgnoreCase)) selfTest = args[i + 1];
            }
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            try
            {
                if (selfTest != "") selfTest = Path.GetFullPath(selfTest);
                using (var window = new MainWindow(addOns, selfTest))
                {
                    Application.Run(window);
                    return window.Testing && window.Problems > 0 ? 1 : 0;
                }
            }
            catch (Exception e)
            {
                if (selfTest == "") MessageBox.Show(Title + " couldn't start.\n\n" + e.Message, Title);
                else File.WriteAllText(Path.Combine(selfTest, "selftest-crash.txt"), e.ToString());
                return 1;
            }
        }
    }
}
