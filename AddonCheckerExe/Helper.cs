// What the window needs besides the checks: rules, settings, the addon list and the files it writes.
// The same as FurysAddonCheckerEngine.ps1 in the script version, with the same settings file and results file.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;

namespace FurysAddonChecker
{
    // One finding as the window's list shows it.
    sealed class Row
    {
        public string Level, LevelText, File, Rule, Found, Fix, Why, AddonFolder, Path;
        public int Rank, Line;
    }

    sealed class AddonEntry
    {
        public string Name, Folder;
    }

    // The rules and the game's names, ready for a check.
    sealed class Setup
    {
        public Catalog Catalog;
        public GameData Game;
        public string UserRules;

        // "Rules 1.0.0 for game version 101051. Your own rules file: none found."
        public string Line()
        {
            string own = UserRules == null ? "none found" : Path.GetFileName(UserRules);
            return string.Format("Rules {0} for game version {1}. Your own rules file: {2}.", Catalog.Version, Game.Api, own);
        }
    }

    sealed class CheckResult
    {
        public readonly List<AddonReport> Reports = new List<AddonReport>();
        public Setup Setup;
        public DateTime Checked;
        public int Asked;

        public bool Stopped { get { return Reports.Count < Asked; } }
        public Catalog Catalog { get { return Setup.Catalog; } }

        public int Count(string level)
        {
            return Reports.Sum(r => r.Findings.Count(f => f.Level == level));
        }

        public string FixList()
        {
            return Output.FixList(Reports, Helper.Version, Catalog, Checked, null);
        }
    }

    // The window's remembered choices.
    sealed class Settings
    {
        public string Folder = "";
        public List<string> Ticked = new List<string>();
        public List<string> ChecksOff = new List<string>();
        public bool Watch, Maximized;
        public int Width, Height;

        static string FilePath { get { return Path.Combine(Helper.DataFolder, "settings.json"); } }

        // Missing or broken = the defaults.
        public static Settings Read()
        {
            var s = new Settings();
            try
            {
                if (!File.Exists(FilePath)) return s;
                var d = Json.Parse(File.ReadAllText(FilePath, Encoding.UTF8)) as Dictionary<string, object>;
                if (d == null) return s;
                s.Folder = Json.Text(d, "folder", "") ?? "";
                s.Ticked = Json.List(d, "ticked").OfType<string>().ToList();
                s.ChecksOff = Json.List(d, "checksOff").OfType<string>().ToList();
                s.Watch = Flag(d, "watch");
                s.Maximized = Flag(d, "maximized");
                s.Width = Number(d, "width");
                s.Height = Number(d, "height");
            }
            catch (Exception) { return new Settings(); }
            return s;
        }

        static bool Flag(Dictionary<string, object> d, string key)
        {
            object v;
            return d.TryGetValue(key, out v) && v is bool && (bool)v;
        }

        static int Number(Dictionary<string, object> d, string key)
        {
            object v;
            return d.TryGetValue(key, out v) && v is IConvertible && !(v is string) ? Convert.ToInt32(v) : 0;
        }

        public void Save()
        {
            var lines = new[]
            {
                "  \"folder\": " + Json.Quote(Folder),
                "  \"ticked\": " + List(Ticked),
                "  \"checksOff\": " + List(ChecksOff),
                "  \"watch\": " + (Watch ? "true" : "false"),
                "  \"width\": " + Width,
                "  \"height\": " + Height,
                "  \"maximized\": " + (Maximized ? "true" : "false")
            };
            Helper.WriteFile(FilePath, "{\r\n" + string.Join(",\r\n", lines) + "\r\n}\r\n");
        }

        static string List(IEnumerable<string> names)
        {
            return "[" + string.Join(", ", names.Select(Json.Quote)) + "]";
        }
    }

    static class Helper
    {
        public static readonly string Version = Assembly.GetExecutingAssembly().GetName().Version.ToString(3);
        public static readonly Encoding Utf8 = new UTF8Encoding(false);

        // Where the game reads the results. Nothing is written when that addon is not installed.
        const string GameFolder = "FurysQualityOfLifeChecker";
        const string GameTable = "FurysQualityOfLifeChecker_Results";
        const int RowsPerAddon = 300, RowsInFile = 1500;

        // %LOCALAPPDATA%\Fury's Addon Checker, or the folder in the ADDON_CHECKER_DATA variable (the tests use that).
        public static string DataFolder
        {
            get
            {
                string own = Environment.GetEnvironmentVariable("ADDON_CHECKER_DATA");
                if (!string.IsNullOrEmpty(own)) return own;
                return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Fury's Addon Checker");
            }
        }

        public static string OwnRulesPath { get { return Path.Combine(DataFolder, "my-rules.json"); } }

        public static void WriteFile(string path, string text)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            File.WriteAllText(path, text, Utf8);
        }

        // ---- rules and checks ----

        static TextReader OpenOwn(string name)
        {
            return new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream(name), Encoding.UTF8);
        }

        // The game name lists are big, so they are read once.
        static readonly Lazy<GameData> Game = new Lazy<GameData>(() => GameData.Load(OpenOwn));

        // A user's own rules file: the ADDON_CHECKER_RULES variable, else my-rules.json in the data folder.
        static string FindUserRules()
        {
            string named = Environment.GetEnvironmentVariable("ADDON_CHECKER_RULES");
            if (!string.IsNullOrEmpty(named) && File.Exists(named)) return Path.GetFullPath(named);
            return File.Exists(OwnRulesPath) ? OwnRulesPath : null;
        }

        public static Setup GetSetup(bool useOwnRules)
        {
            string user = useOwnRules ? FindUserRules() : null;
            string rules;
            using (var r = OpenOwn("rules.json")) rules = r.ReadToEnd();
            return new Setup { Catalog = Catalog.LoadText(rules, user), Game = Game.Value, UserRules = user };
        }

        // Runs the checks. goOn is asked between two addons with the number done; false ends the check there.
        public static CheckResult Check(Setup setup, List<string> folders, Func<int, bool> goOn)
        {
            var result = new CheckResult { Setup = setup, Asked = folders.Count };
            var checker = new Checker(setup.Catalog, setup.Game);
            foreach (string folder in folders)
            {
                if (!Directory.Exists(folder)) throw new DirectoryNotFoundException("Not a folder: " + folder);
                result.Reports.Add(checker.Check(folder));
                if (result.Reports.Count < folders.Count && !goOn(result.Reports.Count)) break;
            }
            result.Checked = DateTime.Now;
            return result;
        }

        // One row per finding, in the engine's order (level, file, line).
        public static List<Row> Rows(CheckResult result)
        {
            var rows = new List<Row>();
            bool several = result.Reports.Count > 1;
            foreach (AddonReport r in result.Reports)
            {
                foreach (Finding f in r.Findings) rows.Add(MakeRow(result.Catalog, r, f, several));
            }
            return rows;
        }

        static Row MakeRow(Catalog catalog, AddonReport r, Finding f, bool several)
        {
            RuleInfo info = catalog.Get(f.Rule);
            string levelText;
            if (!catalog.LevelNames.TryGetValue(f.Level, out levelText)) levelText = f.Level;
            bool inFile = !string.IsNullOrEmpty(f.File) && f.File != "(folder)";
            return new Row
            {
                Level = f.Level,
                LevelText = levelText,
                Rank = Checker.LevelRank(f.Level),
                File = Output.FileName(r, f, several),
                Line = f.Line,
                Rule = f.Rule,
                Found = info == null ? "" : Output.Fill(info.Found, f.Args),
                Fix = info == null ? "" : Output.Fill(info.Fix, f.Args),
                Why = info == null ? "" : Output.Fill(info.Why, f.Args),
                AddonFolder = r.Folder,
                Path = inFile ? Path.Combine(r.Folder, f.File.Replace('/', Path.DirectorySeparatorChar)) : r.Folder
            };
        }

        // ---- the results file for the game ----

        public static string GameResultsFile(string addOns)
        {
            return Path.Combine(addOns, GameFolder, "Data", "Results.lua");
        }

        // True when written; false when the in-game part is not installed.
        public static bool WriteGameResults(CheckResult result, string addOns)
        {
            if (!Directory.Exists(Path.Combine(addOns, GameFolder))) return false;
            string text = Output.GameLua(result.Reports, Version, result.Catalog, result.Checked, GameTable, RowsPerAddon, RowsInFile);
            WriteFile(GameResultsFile(addOns), text);
            return true;
        }

        // ---- folders ----

        // The AddOns folder of the live game (or the test server), also when Documents sits in OneDrive. "" when none.
        public static string FindAddOns()
        {
            string home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            var docs = new List<string> { Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), Path.Combine(home, "Documents") };
            if (Directory.Exists(home))
            {
                docs.AddRange(Directory.GetDirectories(home, "OneDrive*").Select(d => Path.Combine(d, "Documents")));
            }
            var all = from d in docs
                      where d != ""
                      from server in new[] { "live", "liveeu", "pts" }
                      select Path.Combine(d, "Elder Scrolls Online", server, "AddOns");
            return all.FirstOrDefault(Directory.Exists) ?? "";
        }

        // Every addon folder in AddOns (a folder with a manifest named like it), A to Z.
        public static List<AddonEntry> Addons(string addOns)
        {
            if (!Directory.Exists(addOns)) return new List<AddonEntry>();
            return new DirectoryInfo(addOns).GetDirectories()
                .Where(d => Manifest.Find(d.FullName) != null)
                .OrderBy(d => d.Name, StringComparer.CurrentCultureIgnoreCase)
                .Select(d => new AddonEntry { Name = d.Name, Folder = d.FullName })
                .ToList();
        }

        // "...\AddOns\MyFirstAddon" for the log.
        public static string ShortPath(string folder)
        {
            string parent = Path.GetDirectoryName(folder);
            if (string.IsNullOrEmpty(parent)) return folder;
            return Path.Combine("...", Path.GetFileName(parent), Path.GetFileName(folder));
        }

        // True when the program Windows opens a file with would run it instead of showing it (a Lua interpreter).
        // The window then opens the file in Notepad: the helper never runs an addon's code.
        public static bool RunsCode(string program)
        {
            if (string.IsNullOrEmpty(program)) return true;
            string name = Regex.Replace(program.Split('\\', '/').Last(), @"\.[^.]*$", "");
            return Regex.IsMatch(name, @"^(w?lua[0-9.]*|luajit.*)$", RegexOptions.IgnoreCase);
        }
    }
}
