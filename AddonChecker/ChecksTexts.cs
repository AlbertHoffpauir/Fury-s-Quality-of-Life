// Fury's QoL Addon Toolset: texts players read, for addons with language files.
// Part of the Checker class in FurysAddonCheckerEngine.cs.
namespace FurysAddonChecker
{
    using System;
    using System.Collections.Generic;
    using System.IO;
    using System.Text;
    using System.Text.RegularExpressions;

    public sealed partial class Checker
    {
        readonly Dictionary<string, string[]> xmlLines = new Dictionary<string, string[]>(StringComparer.Ordinal);

        void Texts()
        {
            var english = new Dictionary<string, Tok>(StringComparer.Ordinal);
            foreach (LuaFile f in addon.Lua)
            {
                if (!f.Language || f.Library) continue;
                Dictionary<string, Tok> texts = TextsOf(f);
                foreach (Tok t in texts.Values) LoneBar(f, t);
                string lang = LanguageOf(f.Rel);
                if (lang == null || lang == "en") foreach (var kv in texts) english[kv.Key] = kv.Value;
            }
            foreach (LuaFile f in addon.Lua)
            {
                string lang = LanguageOf(f.Rel);
                if (f.Library || lang == null || lang == "en") continue;
                var different = new List<string>();
                foreach (var kv in TextsOf(f))
                {
                    Tok en;
                    if (english.TryGetValue(kv.Key, out en) && Blanks(en.Text) != Blanks(kv.Value.Text)) different.Add(kv.Key);
                }
                if (different.Count == 0) continue;
                different.Sort(StringComparer.Ordinal);
                foreach (string id in different) Add("language-blank-differs", f.Rel, TextsOf(f)[id].Line, id, id, f.Rel);
            }
            if (addon.LanguagePatterns.Count == 0) return;
            foreach (LuaFile f in addon.Lua) if (!f.Language && !f.Library) FixedLua(f);
            foreach (string rel in addon.Xml) FixedXml(rel);
        }

        // id -> its text: ID = "text" and ["ID"] = "text" in a table, or a text call with the id first.
        static Dictionary<string, Tok> TextsOf(LuaFile f)
        {
            var texts = new Dictionary<string, Tok>(StringComparer.Ordinal);
            List<Tok> c = f.Code;
            for (int i = 0; i + 4 < c.Count; i++)
            {
                if (c[i].Kind == Tok.Name && IdShape.IsMatch(c[i].Text) && c[i + 1].Text == "=" && c[i + 2].Kind == Tok.Str && c[i + 3].Text != "..") texts[c[i].Text] = c[i + 2];
                else if (c[i].Text == "[" && c[i + 1].Kind == Tok.Str && c[i + 2].Text == "]" && c[i + 3].Text == "=" && c[i + 4].Kind == Tok.Str
                    && (i + 5 >= c.Count || c[i + 5].Text != "..")) texts[Inside(c[i + 1].Text)] = c[i + 4];
                else if (c[i].Kind == Tok.Name && StringIdCall.IsMatch(c[i].Text) && c[i + 1].Text == "(" && c[i + 3].Text == "," && c[i + 4].Kind == Tok.Str
                    && (i + 5 >= c.Count || c[i + 5].Text != "..")) texts[c[i + 2].Kind == Tok.Str ? Inside(c[i + 2].Text) : c[i + 2].Text] = c[i + 4];
            }
            return texts;
        }

        // The blanks a text fills in: which <<n>>, and the %s, %d in their order.
        static string Blanks(string text)
        {
            var numbers = new SortedDictionary<string, bool>(StringComparer.Ordinal);
            foreach (Match m in Regex.Matches(text, @"<<[A-Za-z]*:?(\d)")) numbers[m.Groups[1].Value] = true;
            var sb = new StringBuilder(string.Join(" ", new List<string>(numbers.Keys).ToArray()));
            foreach (Match m in Regex.Matches(text, @"%(%|(?:\d\$)?[-+0#]*\d*(?:\.\d+)?([sdifuxXgqc]))")) if (m.Groups[2].Success) sb.Append(" %").Append(m.Groups[2].Value);
            return sb.ToString();
        }

        // A name stays the same everywhere: the addon's own title, or words every language file keeps as they are.
        bool IsName(string text)
        {
            if (text.StartsWith("@") || Regex.Replace(report.Title, @"\|c[0-9a-fA-F]{6}|\|r", "").Contains(text)) return true;
            int languages = 0;
            foreach (LuaFile f in addon.Lua)
            {
                string lang = LanguageOf(f.Rel);
                if (f.Library || lang == null || lang == "en") continue;
                languages++;
                bool kept = false;
                foreach (Tok t in TextsOf(f).Values) if (t.Text.Contains(text)) { kept = true; break; }
                if (!kept) return false;
            }
            return languages > 0;
        }

        // A control whose text the Lua files put in themselves; what the XML says is never seen then.
        bool FilledByLua(string[] lines, int at, bool shownWhenEmpty)
        {
            Match m = Regex.Match(lines[at], @"\bname=""(?:\$\(\w+\))?(\w+)""");
            if (!m.Success) return false;
            string name = m.Groups[1].Value, call = shownWhenEmpty ? "SetDefaultText(" : "SetText(";
            // Every search box is named "Box" or "Edit", so the Lua line must name the control around it too.
            string around = shownWhenEmpty && m.Value.Contains("$(parent)") ? NameAround(lines, at) : "";
            foreach (LuaFile f in addon.Lua)
            {
                if (!f.Text.Contains(call)) continue;
                foreach (string l in f.Lines) if (l.Contains(call) && l.Contains(around) && Regex.IsMatch(l, name + @"\b")) return true;
            }
            return false;
        }

        // The own name of the control that holds this line: the nearest one above with less indent.
        static string NameAround(string[] lines, int at)
        {
            int indent = lines[at].Length - lines[at].TrimStart().Length;
            for (int i = at - 1; i >= 0; i--)
            {
                string line = lines[i];
                if (line.Trim().Length == 0 || line.Length - line.TrimStart().Length >= indent) continue;
                Match m = Regex.Match(line, @"<\w+[^>]*\bname=""(?:\$\(\w+\))?(\w+)""");
                if (m.Success) return m.Groups[1].Value;
            }
            return "";
        }

        static readonly Regex Letters = new Regex("[a-z]{3}", RegexOptions.Compiled);

        void FixedLua(LuaFile f)
        {
            List<Tok> c = f.Code;
            for (int i = 1; i + 3 < c.Count; i++)
            {
                if (c[i].Text != "SetText" || c[i - 1].Text != ":" || c[i + 1].Text != "(" || c[i + 2].Kind != Tok.Str) continue;
                string shown = Regex.Replace(Inside(c[i + 2].Text), @"\|t.*?\|t|\|c[0-9a-fA-F]{6}|\|r|%\w", "");
                if (c[i + 3].Text == ")" && Letters.IsMatch(shown) && !IsName(shown)) Add("text-not-translated", f.Rel, c[i].Line, LineOf(f, c[i].Line), Inside(c[i + 2].Text));
            }
        }

        static readonly Regex XmlText = new Regex(@"\b(?:text|defaultText)=""([^""]*)""", RegexOptions.Compiled);
        static readonly Regex XmlScript = new Regex(@"(?:Tooltip|Tip|SetText)\w*\([^""\n]*""([A-Z][a-z]*:?[ ][^""\n]*)""", RegexOptions.Compiled);

        void FixedXml(string rel)
        {
            string[] lines = File.ReadAllText(Path.Combine(addon.Dir, rel), Encoding.UTF8).Replace("\r\n", "\n").Split('\n');
            xmlLines[rel] = lines;
            for (int n = 1; n <= lines.Length; n++)
            {
                foreach (Regex rx in new[] { XmlText, XmlScript })
                {
                    foreach (Match m in rx.Matches(lines[n - 1]))
                    {
                        string s = m.Groups[1].Value;
                        if (s.StartsWith("SI_") || s.StartsWith("$(") || !Letters.IsMatch(s) || IsName(s)) continue;
                        if (rx == XmlText && FilledByLua(lines, n - 1, m.Value.StartsWith("default"))) continue;
                        Add("text-not-translated", rel, n, lines[n - 1], s);
                    }
                }
            }
        }
    }
}
