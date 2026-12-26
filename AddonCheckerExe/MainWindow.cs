// The window: the same places, texts and behavior as FurysAddonCheckerWindow.ps1 in the script version.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows.Forms;

namespace FurysAddonChecker
{
    sealed class MainWindow : Form
    {
        const int MaxRows = 2000;
        const AnchorStyles TopWide = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        const AnchorStyles BottomLeft = AnchorStyles.Bottom | AnchorStyles.Left;
        const string CheckTip = "Checks the ticked addons with the ticked checks (F5). It only reads the files.";

        public readonly bool Testing;
        public int Problems;

        readonly string selfTest, startFolder;
        readonly Settings settings = Settings.Read();
        readonly Look look;
        readonly ToolTip tip;
        readonly List<string> logLines = new List<string>();
        readonly List<FileSystemWatcher> watchers = new List<FileSystemWatcher>();
        readonly Timer settle = new Timer { Interval = 2000 };

        TextBox folderBox, logBox;
        Button browse, all, check, copy, save, openFolder;
        CheckedListBox addonList, checksList;
        CheckBox watchTick;
        ListView results;
        Label rulesLine, countMust, countShould, countTidy, dot1, dot2;

        string folder = "", changed = "", rulesProblem = "";
        CheckResult result;
        List<Row> rows = new List<Row>();
        int sortColumn = -1;
        bool sortBack, busy, stopAsked, filling, gameNoteShown, logFileOk;

        public MainWindow(string addOns, string selfTestFolder)
        {
            selfTest = selfTestFolder;
            Testing = selfTest != "";
            startFolder = addOns != "" ? addOns : Directory.Exists(settings.Folder) ? settings.Folder : Helper.FindAddOns();
            look = Look.For(startFolder);
            tip = look.MakeTip();
            BuildWindow();
            BuildLeft();
            BuildResults();
            BuildBottom();
            Wire();
            RestoreSize();
            StartLogFile();
        }

        // ---- the parts, laid out at 1120 x 760; every part keeps its place or grows with the window ----

        T Place<T>(T part, AnchorStyles anchor, string tipText = null) where T : Control
        {
            part.Anchor = anchor;
            if (tipText != null) tip.SetToolTip(part, tipText);
            Controls.Add(part);
            return part;
        }

        void BuildWindow()
        {
            Text = Program.Title + " - Windows helper " + Helper.Version;
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            AutoScaleMode = AutoScaleMode.None;
            ClientSize = new Size(1120, 760);
            MinimumSize = new Size(900, 620);
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = look.Panel;
            ForeColor = look.Text;
            Font = look.Body;
            KeyPreview = true;

            const AnchorStyles topLeft = AnchorStyles.Top | AnchorStyles.Left;
            Place(look.MakeLabel(Program.Title, new Rectangle(20, 10, 480, 40), look.Text, look.Title), topLeft);
            Place(new Panel { Bounds = new Rectangle(20, 54, 1080, 2), BackColor = look.Violet }, TopWide);
            Place(look.MakeLabel("AddOns folder:", new Rectangle(20, 73, 110, 24), look.Sub, look.Body), topLeft);
            folderBox = Place(new TextBox
            {
                Bounds = new Rectangle(132, 70, 848, 25), BackColor = look.Deep, ForeColor = look.Text, BorderStyle = BorderStyle.FixedSingle
            }, TopWide, "The folder the addon list comes from. Type or paste another folder and press Enter, or press Browse...");
            browse = Place(look.MakeButton("Browse...", new Rectangle(990, 65, 110, 34), look.Normal),
                AnchorStyles.Top | AnchorStyles.Right, "Pick your AddOns folder, or one addon's own folder.");
        }

        void BuildLeft()
        {
            const AnchorStyles topLeft = AnchorStyles.Top | AnchorStyles.Left;
            Place(look.MakeLabel("Addons to check:", new Rectangle(20, 112, 160, 24), look.Blue, look.Bold), topLeft);
            all = Place(look.MakeButton("Select all", new Rectangle(190, 106, 100, 28), look.Normal), topLeft,
                "Ticks every addon in the list. When all are ticked, it clears them all.");
            addonList = Place(look.MakeTickList(new Rectangle(20, 138, 270, 170)), topLeft | AnchorStyles.Bottom,
                "Every addon in the folder, A to Z. Tick the ones to check. Your ticks are kept for next time.");
            Place(look.MakeLabel("Checks:", new Rectangle(20, 316, 270, 24), look.Blue, look.Bold), BottomLeft);
            checksList = Place(look.MakeTickList(new Rectangle(20, 342, 270, 186)), BottomLeft,
                "The groups of rules to check. All are ticked at first. Your ticks are kept for next time.");
            rulesLine = Place(look.MakeLabel("", new Rectangle(20, 534, 270, 58), look.Muted, look.Body), BottomLeft);
        }

        void BuildResults()
        {
            var head = Place(new FlowLayoutPanel { Bounds = new Rectangle(310, 112, 790, 24), WrapContents = false, BackColor = look.Panel }, TopWide);
            HeadLabel(head, "Results:", look.Blue, 0);
            countMust = HeadLabel(head, "press Check to see them", look.Muted, 4);
            dot1 = HeadLabel(head, "\u00B7", look.Muted, 4);
            countShould = HeadLabel(head, "", look.Warn, 4);
            dot2 = HeadLabel(head, "\u00B7", look.Muted, 4);
            countTidy = HeadLabel(head, "", look.Tidy, 4);
            dot1.Visible = dot2.Visible = false;

            results = Place(new ListView
            {
                Bounds = new Rectangle(310, 138, 790, 454), View = View.Details, FullRowSelect = true, MultiSelect = false,
                HideSelection = false, ShowItemToolTips = true, BackColor = look.Deep, ForeColor = look.Text, BorderStyle = BorderStyle.FixedSingle
            }, TopWide | AnchorStyles.Bottom);
            results.Columns.Add("Level", 82);
            results.Columns.Add("File", 160);
            results.Columns.Add("Line", 50, HorizontalAlignment.Right);
            results.Columns.Add("Rule", 190);
            results.Columns.Add("What to do", 280);
        }

        Label HeadLabel(Control head, string text, Color color, int left)
        {
            var l = new Label
            {
                Text = text, AutoSize = true, Font = look.Bold, ForeColor = color, Margin = new Padding(left, 0, 0, 0), BackColor = Color.Transparent
            };
            head.Controls.Add(l);
            return l;
        }

        void BuildBottom()
        {
            check = Place(look.MakeButton("Check", new Rectangle(20, 606, 120, 34), look.Main), BottomLeft, CheckTip);
            copy = Place(look.MakeButton("Copy fix list", new Rectangle(148, 606, 140, 34), look.Normal), BottomLeft,
                "Copies the fix list: every finding with what to do, tabs between the columns. Paste it into your AI assistant or a text file.");
            save = Place(look.MakeButton("Save fix list...", new Rectangle(296, 606, 150, 34), look.Normal), BottomLeft,
                "Saves the fix list as a text file.");
            openFolder = Place(look.MakeButton("Open addon folder", new Rectangle(454, 606, 170, 34), look.Normal), BottomLeft,
                "Opens the folder of the addon in the selected row, or your AddOns folder when no row is selected.");
            watchTick = new CheckBox { Text = "Check again when a file changes", AutoSize = true, ForeColor = look.Sub, Font = look.Body, Top = 613 };
            watchTick.Left = 1100 - watchTick.PreferredSize.Width;
            Place(watchTick, AnchorStyles.Bottom | AnchorStyles.Right,
                "While ticked, the ticked addons are checked again 2 seconds after one of their files is saved. Handy while you work on the code.");
            logBox = Place(new TextBox
            {
                Bounds = new Rectangle(20, 650, 1080, 96), Multiline = true, ScrollBars = ScrollBars.Vertical, ReadOnly = true,
                BackColor = look.Deep, ForeColor = look.Sub, BorderStyle = BorderStyle.FixedSingle
            }, BottomLeft | AnchorStyles.Right);
        }

        void Wire()
        {
            browse.Click += (s, e) => Guard(BrowseForFolder);
            folderBox.KeyDown += (s, e) =>
            {
                if (e.KeyCode != Keys.Enter) return;
                e.SuppressKeyPress = true;
                Guard(() => SetFolder(folderBox.Text));
            };
            folderBox.Leave += (s, e) => Guard(() =>
            {
                string typed = folderBox.Text.Trim();
                if (typed != "" && typed != folder) SetFolder(typed);
            });
            all.Click += (s, e) => Guard(TickAll);
            // A tick changes after this event, so the work waits for the next turn of the window.
            addonList.ItemCheck += (s, e) => Later(() => { NameAllButton(); SetWatchers(); SaveChoices(); });
            checksList.ItemCheck += (s, e) => Later(SaveChoices);
            results.Resize += (s, e) => FitLastColumn();
            results.ColumnClick += (s, e) => Guard(() => { PickSort(e.Column); ShowRows(); });
            results.DoubleClick += (s, e) => Guard(() => OpenRow(SelectedRow));
            results.KeyDown += (s, e) =>
            {
                if (e.KeyCode != Keys.Enter) return;
                e.Handled = true;
                Guard(() => OpenRow(SelectedRow));
            };
            check.Click += (s, e) => { if (busy) AskStop(); else Guard(() => RunCheck(false, "")); };
            copy.Click += (s, e) => Guard(CopyFixList);
            save.Click += (s, e) => Guard(SaveFixList);
            openFolder.Click += (s, e) => Guard(OpenAddonFolder);
            watchTick.CheckedChanged += (s, e) => Guard(() =>
            {
                SetWatchers();
                Log(watchTick.Checked
                    ? "Watching the ticked addons: they are checked again 2 seconds after a file changes."
                    : "Stopped watching for changes.");
            });
            settle.Tick += (s, e) => Guard(CheckChanged);
            KeyDown += (s, e) =>
            {
                if (e.KeyCode != Keys.F5) return;
                e.Handled = true;
                Guard(() => RunCheck(false, ""));
            };
            Shown += (s, e) => Guard(Open);
            FormClosing += (s, e) =>
            {
                stopAsked = true;
                SaveChoices();
                settle.Stop();
                DropWatchers();
            };
        }

        void Later(Action work)
        {
            if (!filling) BeginInvoke(new Action(() => Guard(work)));
        }

        // The size from last time, if it still fits on the screen.
        void RestoreSize()
        {
            Rectangle area = Screen.PrimaryScreen.WorkingArea;
            bool saved = settings.Width >= MinimumSize.Width && settings.Height >= MinimumSize.Height;
            Size = new Size(Math.Min(saved ? settings.Width : Width, area.Width), Math.Min(saved ? settings.Height : Height, area.Height));
            if (settings.Maximized && !Testing) WindowState = FormWindowState.Maximized;
        }

        // The last column takes what the others leave.
        void FitLastColumn()
        {
            int last = results.Columns.Count - 1;
            if (last < 0) return;
            int used = 0;
            for (int i = 0; i < last; i++) used += results.Columns[i].Width;
            results.Columns[last].Width = Math.Max(120, results.ClientSize.Width - used - 4);
        }

        // ---- opening ----

        void Open()
        {
            FitLastColumn();
            Setup setup;
            Cursor = Cursors.WaitCursor;
            try { setup = GetSetup(); }
            finally { Cursor = Cursors.Default; }
            FillChecks(setup.Catalog);
            ShowRulesLine(setup);
            foreach (string p in setup.Catalog.Problems) Log("Your rules file: " + p);
            if (startFolder != "") SetFolder(startFolder);
            else Log("Your AddOns folder wasn't found. Press Browse... and pick it (Documents\\Elder Scrolls Online\\live\\AddOns).");
            Log(addonList.CheckedItems.Count == 0 ? "Tick the addons to check, then press Check." : "Press Check to check the ticked addons.");
            ActiveControl = check;
            if (Testing) RunSelfTest();
        }

        // Checks, saves a log, the fix list and a picture, and closes.
        void RunSelfTest()
        {
            Directory.CreateDirectory(selfTest);
            Guard(() =>
            {
                Log(string.Format("SELF TEST: helper {0}, {1} addons listed, {2} ticked, {3} check groups",
                    Helper.Version, addonList.Items.Count, addonList.CheckedItems.Count, checksList.Items.Count));
                if (addonList.CheckedItems.Count == 0 && addonList.Items.Count > 0) addonList.SetItemChecked(0, true);
                RunCheck(true, "");
                Log("SELF TEST: " + results.Items.Count + " rows in the list");
                if (result != null) Helper.WriteFile(Path.Combine(selfTest, "selftest-fixlist.txt"), result.FixList());
                Application.DoEvents();
                using (var picture = new Bitmap(Width, Height))
                {
                    DrawToBitmap(picture, new Rectangle(0, 0, Width, Height));
                    picture.Save(Path.Combine(selfTest, "selftest-window.png"), ImageFormat.Png);
                }
            });
            File.WriteAllLines(Path.Combine(selfTest, "selftest-log.txt"), logLines);
            Close();
        }

        // ---- log, messages, guard ----

        static string LogFile { get { return Path.Combine(Helper.DataFolder, "log.txt"); } }

        // Every line also goes into log.txt in the helper's own folder. The file keeps its newest 500 lines once
        // it passes 200 KB.
        void StartLogFile()
        {
            if (Testing) return;
            try
            {
                Directory.CreateDirectory(Helper.DataFolder);
                if (File.Exists(LogFile) && new FileInfo(LogFile).Length > 204800)
                {
                    string[] old = File.ReadAllLines(LogFile);
                    File.WriteAllLines(LogFile, old.Skip(Math.Max(0, old.Length - 500)));
                }
                logFileOk = true;
            }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }

        void Log(string text)
        {
            DateTime now = DateTime.Now;
            string stamped = now.ToString("HH:mm:ss") + "  " + text;
            logLines.Add(stamped);
            logBox.AppendText(stamped + "\r\n");
            if (!logFileOk) return;
            try { File.AppendAllText(LogFile, now.ToString("yyyy-MM-dd ") + stamped + "\r\n", Helper.Utf8); }
            catch (Exception) { logFileOk = false; }
        }

        // A problem or a hint is shown in a message as well: a line in the box at the bottom is easy to miss.
        void Say(string text, MessageBoxIcon icon)
        {
            Log(text);
            if (!Testing) MessageBox.Show(this, text, Program.Title, MessageBoxButtons.OK, icon);
        }

        void Info(string text) { Say(text, MessageBoxIcon.Information); }

        // Runs one button's work. If anything goes wrong the reason is shown and logged instead of being lost.
        void Guard(Action work)
        {
            try { work(); }
            catch (Exception e)
            {
                Problems++;
                busy = false;
                Cursor = Cursors.Default;
                check.Enabled = true;
                Say("Something went wrong: " + e.Message, MessageBoxIcon.Warning);
            }
        }

        // ---- rules ----

        // A mistake in the user's own rules file is shown once (again when it changes), and the checks run without
        // that file until it is fixed.
        Setup GetSetup()
        {
            try
            {
                Setup setup = Helper.GetSetup(true);
                rulesProblem = "";
                return setup;
            }
            catch (Exception e)
            {
                if (e.Message != rulesProblem)
                {
                    rulesProblem = e.Message;
                    Say("Your own rules file has a mistake, so the checks run without it until it is fixed: " + e.Message, MessageBoxIcon.Warning);
                }
                return Helper.GetSetup(false);
            }
        }

        void ShowRulesLine(Setup setup)
        {
            rulesLine.Text = setup.Line();
            tip.SetToolTip(rulesLine, setup.UserRules != null
                ? "Your own rules file: " + setup.UserRules
                : "Your own rules file is looked for here: " + Helper.OwnRulesPath + ". The README says what it can hold.");
        }

        // ---- the lists on the left ----

        void BrowseForFolder()
        {
            using (var dlg = new FolderBrowserDialog())
            {
                dlg.Description = "Pick your AddOns folder (Documents\\Elder Scrolls Online\\live\\AddOns), or one addon's own folder.";
                dlg.ShowNewFolderButton = false;
                if (Directory.Exists(folder)) dlg.SelectedPath = folder;
                if (dlg.ShowDialog(this) == DialogResult.OK) SetFolder(dlg.SelectedPath);
            }
        }

        // One addon's own folder works too: the list then comes from the folder around it, with that addon ticked.
        void SetFolder(string path)
        {
            path = path.Trim().Trim('"').Trim();
            if (path == "") return;
            if (!Directory.Exists(path))
            {
                Info("This folder is not there: " + path);
                folderBox.Text = folder;
                return;
            }
            path = Path.GetFullPath(path);
            if (path.Length > 3) path = path.TrimEnd('\\');
            string tickThis = "";
            string parent = Path.GetDirectoryName(path);
            if (!string.IsNullOrEmpty(parent) && Manifest.Find(path) != null)
            {
                tickThis = Path.GetFileName(path);
                path = parent;
            }
            folder = path;
            folderBox.Text = path;
            FillAddons(tickThis);
            SetWatchers();
            SaveChoices();
        }

        void FillAddons(string alsoTick)
        {
            var ticked = new HashSet<string>(
                addonList.Items.Count > 0 ? addonList.CheckedItems.Cast<string>() : settings.Ticked, StringComparer.OrdinalIgnoreCase);
            ticked.Add(alsoTick);
            List<AddonEntry> addons = Helper.Addons(folder);
            Fill(addonList, addons.Select(a => a.Name), ticked.Contains);
            NameAllButton();
            if (addons.Count == 0) Log("No addons in " + folder + ". Press Browse... and pick your AddOns folder.");
        }

        // The check groups, A to Z. A group is ticked unless it was unticked before.
        void FillChecks(Catalog catalog)
        {
            List<string> groups = catalog.Groups.OrderBy(g => g, StringComparer.CurrentCultureIgnoreCase).ToList();
            if (groups.SequenceEqual(checksList.Items.Cast<string>())) return;
            var off = new HashSet<string>(checksList.Items.Count > 0 ? Unticked(checksList) : settings.ChecksOff);
            Fill(checksList, groups, g => !off.Contains(g));
        }

        void Fill(CheckedListBox list, IEnumerable<string> names, Func<string, bool> ticked)
        {
            filling = true;
            list.BeginUpdate();
            try
            {
                list.Items.Clear();
                foreach (string name in names) list.Items.Add(name, ticked(name));
            }
            finally
            {
                list.EndUpdate();
                filling = false;
            }
        }

        static List<string> Unticked(CheckedListBox list)
        {
            return list.Items.Cast<string>().Where((name, i) => !list.GetItemChecked(i)).ToList();
        }

        void NameAllButton()
        {
            bool full = addonList.Items.Count > 0 && addonList.CheckedItems.Count == addonList.Items.Count;
            all.Text = full ? "Clear all" : "Select all";
        }

        void TickAll()
        {
            bool on = addonList.CheckedItems.Count < addonList.Items.Count;
            filling = true;
            addonList.BeginUpdate();
            try { for (int i = 0; i < addonList.Items.Count; i++) addonList.SetItemChecked(i, on); }
            finally
            {
                addonList.EndUpdate();
                filling = false;
            }
            NameAllButton();
            SetWatchers();
            SaveChoices();
        }

        List<string> TickedFolders()
        {
            return addonList.CheckedItems.Cast<string>().Select(name => Path.Combine(folder, name)).ToList();
        }

        // Keeps the choices for next time (never in a self test).
        void SaveChoices()
        {
            if (Testing) return;
            settings.Folder = folder;
            if (addonList.Items.Count > 0) settings.Ticked = addonList.CheckedItems.Cast<string>().ToList();
            if (checksList.Items.Count > 0) settings.ChecksOff = Unticked(checksList);
            Rectangle bounds = WindowState == FormWindowState.Normal ? Bounds : RestoreBounds;
            settings.Maximized = WindowState == FormWindowState.Maximized;
            settings.Width = bounds.Width;
            settings.Height = bounds.Height;
            try { settings.Save(); }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }

        // ---- the results list ----

        Row SelectedRow { get { return results.SelectedItems.Count == 0 ? null : (Row)results.SelectedItems[0].Tag; } }

        void ShowCounts()
        {
            countMust.Text = result.Count("must") + " must fix";
            countMust.ForeColor = look.Bad;
            countShould.Text = result.Count("should") + " should fix";
            countTidy.Text = result.Count("tidy") + " tidy";
            dot1.Visible = dot2.Visible = true;
        }

        void ShowRows()
        {
            results.BeginUpdate();
            try
            {
                results.Items.Clear();
                results.Items.AddRange(rows.Take(MaxRows).Select(MakeItem).ToArray());
            }
            finally { results.EndUpdate(); }
            FitLastColumn();
        }

        ListViewItem MakeItem(Row row, int n)
        {
            Color back = n % 2 == 1 ? look.Panel : look.Deep;
            var item = new ListViewItem(row.LevelText)
            {
                UseItemStyleForSubItems = false, BackColor = back, ForeColor = look.Level(row.Level), Font = look.Bold, Tag = row,
                ToolTipText = Look.Wrap(row.Found, 90) + "\r\n\r\nWhy: " + Look.Wrap(row.Why, 85) + "\r\n\r\nDouble-click to open the file."
            };
            foreach (string text in new[] { row.File, row.Line > 0 ? row.Line.ToString() : "", row.Rule, row.Fix })
            {
                item.SubItems.Add(text, look.Text, back, look.Body);
            }
            return item;
        }

        // Click a header to sort by it; click it again to turn the order around.
        void PickSort(int column)
        {
            sortBack = column == sortColumn && !sortBack;
            sortColumn = column;
            SortRows();
        }

        void SortRows()
        {
            StringComparer words = StringComparer.CurrentCultureIgnoreCase;
            IOrderedEnumerable<Row> sorted;
            switch (sortColumn)
            {
                case 0: sorted = rows.OrderBy(r => r.Rank).ThenBy(r => r.File, words).ThenBy(r => r.Line); break;
                case 1: sorted = rows.OrderBy(r => r.File, words).ThenBy(r => r.Line).ThenBy(r => r.Rank); break;
                case 2: sorted = rows.OrderBy(r => r.Line).ThenBy(r => r.File, words).ThenBy(r => r.Rank); break;
                case 3: sorted = rows.OrderBy(r => r.Rule, words).ThenBy(r => r.File, words).ThenBy(r => r.Line); break;
                case 4: sorted = rows.OrderBy(r => r.Fix, words).ThenBy(r => r.File, words).ThenBy(r => r.Line); break;
                default: return;
            }
            rows = sorted.ToList();
            if (sortBack) rows.Reverse();
        }

        // Opens a file from the list in the program Windows uses for it, unless that program would run the file
        // (a Lua interpreter, say). Then, and when nothing is set, in Notepad. The helper never runs addon code.
        void OpenRow(Row row)
        {
            if (row == null) return;
            if (Directory.Exists(row.Path)) { ShowFolder(row.Path); return; }
            if (!File.Exists(row.Path)) { Info("This file is not there any more: " + row.Path); return; }
            if (!Helper.RunsCode(Win.OpenWith(Path.GetExtension(row.Path)))) Process.Start(row.Path);
            else Process.Start("notepad.exe", "\"" + row.Path + "\"");
        }

        static void ShowFolder(string path) { Process.Start("explorer.exe", "\"" + path + "\""); }

        void OpenAddonFolder()
        {
            string target = SelectedRow != null ? SelectedRow.AddonFolder : folder;
            if (Directory.Exists(target)) ShowFolder(target);
            else Info("Pick your AddOns folder first: press Browse...");
        }

        // ---- Check ----

        // What is missing before a check can run, or "" when it can.
        string Missing()
        {
            if (folder == "") return "Pick your AddOns folder first: press Browse...";
            if (addonList.CheckedItems.Count == 0) return "Tick at least one addon under \"Addons to check\", then press Check.";
            if (checksList.CheckedItems.Count == 0) return "Tick at least one group under \"Checks\", then press Check.";
            return "";
        }

        void RunCheck(bool quiet, string reason)
        {
            if (busy) return;
            string missing = Missing();
            if (missing != "")
            {
                if (!quiet) Info(missing);
                return;
            }
            List<string> folders = TickedFolders();
            busy = true;
            stopAsked = false;
            Cursor = Cursors.WaitCursor;
            SetRunning(true, folders.Count);
            try
            {
                if (reason != "") Log(reason);
                Refresh();
                Setup setup = GetSetup();
                if (checksList.CheckedItems.Count < checksList.Items.Count) setup.Catalog.OnlyGroups(checksList.CheckedItems.Cast<string>().ToList());
                result = Helper.Check(setup, folders, done => GoOn(done, folders));
                LogResult();
                ShowCounts();
                FillChecks(result.Catalog);
                ShowRulesLine(setup);
                rows = Helper.Rows(result);
                SortRows();
                ShowRows();
                if (rows.Count > MaxRows) Log(string.Format("The list shows the first {0:N0} of {1:N0} rows. The fix list has all of them.", MaxRows, rows.Count));
                SaveForGame();
                SaveChoices();
            }
            finally
            {
                busy = false;
                Cursor = Cursors.Default;
                SetRunning(false, 0);
            }
        }

        void LogResult()
        {
            foreach (AddonReport r in result.Reports)
            {
                Log(string.Format("Reading {0}: {1:N0} files, {2:N0} lines.", Helper.ShortPath(r.Folder), r.Files, r.Lines));
            }
            string own = result.Setup.UserRules == null ? "none found" : Path.GetFileName(result.Setup.UserRules);
            Log(string.Format("Rules {0}. Your own rules file: {1}.", result.Catalog.Version, own));
            foreach (string p in result.Catalog.Problems) Log("Your rules file: " + p);
            if (result.Stopped) Log(string.Format("Stopped after {0} of {1} addons. The list shows those {0}.", result.Reports.Count, result.Asked));
            Log(string.Format("Found {0} must fix, {1} should fix, {2} tidy.", result.Count("must"), result.Count("should"), result.Count("tidy")));
            foreach (AddonReport r in result.Reports)
            {
                foreach (string note in r.Notes) Log(r.Name + ": " + note);
            }
        }

        void SaveForGame()
        {
            if (Testing) return;
            if (result.Stopped)
            {
                Log("A stopped check saves nothing for the game; the last full check stays there.");
            }
            else if (Helper.WriteGameResults(result, folder))
            {
                Log("Saved for the game. In game, press \"Read new results\" in Quality of Life.");
            }
            else if (!gameNoteShown)
            {
                gameNoteShown = true;
                Log("Not saved for the game: the addon checker part of Quality of Life is not installed in this AddOns folder.");
            }
        }

        // While a check of more than one addon runs, Check turns into Stop and shows how far it is. The parts that
        // would change what is being checked wait until it ends.
        void SetRunning(bool on, int count)
        {
            foreach (Control c in new Control[] { addonList, checksList, all, browse, folderBox, copy, save }) c.Enabled = !on;
            bool canStop = on && count > 1;
            check.Text = canStop ? "Stop (0/" + count + ")" : "Check";
            check.Enabled = canStop || !on;
            tip.SetToolTip(check, canStop ? "Stops the check after the addon being read. The list shows the addons checked so far." : CheckTip);
        }

        // Runs between two addons: shows how far it is and lets the window answer. False when Stop was pressed.
        bool GoOn(int done, List<string> folders)
        {
            if (!stopAsked)
            {
                check.Text = "Stop (" + done + "/" + folders.Count + ")";
                tip.SetToolTip(check, "Reading " + Path.GetFileName(folders[done])
                    + " now. Stops the check after it; the list shows the addons checked so far.");
            }
            Application.DoEvents();
            return !stopAsked;
        }

        void AskStop()
        {
            stopAsked = true;
            check.Text = "Stopping...";
        }

        // ---- the fix list ----

        bool HasResult()
        {
            if (result == null) Info("Press Check first. The fix list is made from the last check.");
            return result != null;
        }

        void CopyFixList()
        {
            if (!HasResult()) return;
            Clipboard.SetText(result.FixList());
            Log(string.Format("Fix list copied: {0:N0} rows. Paste it into your AI assistant or a text file.", rows.Count));
        }

        void SaveFixList()
        {
            if (!HasResult()) return;
            using (var dlg = new SaveFileDialog())
            {
                dlg.Title = "Save the fix list";
                dlg.Filter = "Text file (*.txt)|*.txt|All files (*.*)|*.*";
                dlg.FileName = result.Reports.Count == 1 ? result.Reports[0].Name + " fix list.txt" : "Fix list.txt";
                dlg.InitialDirectory = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
                if (dlg.ShowDialog(this) != DialogResult.OK) return;
                Helper.WriteFile(dlg.FileName, result.FixList());
                Log("Fix list saved to " + dlg.FileName + ".");
            }
        }

        // ---- "Check again when a file changes" ----

        void DropWatchers()
        {
            foreach (FileSystemWatcher w in watchers) w.Dispose();
            watchers.Clear();
        }

        // One watcher per ticked addon. Its events come to this window's own thread (SynchronizingObject).
        void SetWatchers()
        {
            DropWatchers();
            settle.Stop();
            if (!watchTick.Checked) return;
            foreach (string path in TickedFolders().Where(Directory.Exists))
            {
                var w = new FileSystemWatcher(path)
                {
                    IncludeSubdirectories = true, SynchronizingObject = this,
                    NotifyFilter = NotifyFilters.FileName | NotifyFilters.DirectoryName | NotifyFilters.LastWrite | NotifyFilters.Size
                };
                w.Changed += (s, e) => NoteChange(path, e.FullPath);
                w.Created += (s, e) => NoteChange(path, e.FullPath);
                w.Deleted += (s, e) => NoteChange(path, e.FullPath);
                w.Renamed += (s, e) => NoteChange(path, e.FullPath);
                w.EnableRaisingEvents = true;
                watchers.Add(w);
            }
        }

        // Changes are collected for 2 seconds after the last one, so saving several files gives one check.
        void NoteChange(string addon, string path)
        {
            if (string.Equals(path, Helper.GameResultsFile(folder), StringComparison.OrdinalIgnoreCase)) return;
            // Hidden files and folders (.git and the like) are not part of the addon.
            if (Regex.IsMatch(path.Substring(addon.Length), @"(^|[\\/])\.")) return;
            changed = path;
            settle.Stop();
            settle.Start();
        }

        void CheckChanged()
        {
            if (busy) return;
            settle.Stop();
            RunCheck(true, "A file changed: " + Helper.ShortPath(changed) + ". Checking again.");
        }
    }
}
