// Fury's QoL Addon Toolset: mistakes that load without an error and go wrong while playing.
// Part of the Checker class in FurysAddonCheckerEngine.cs.
namespace FurysAddonChecker
{
    using System;
    using System.Collections.Generic;
    using System.Text;
    using System.Text.RegularExpressions;

    public sealed partial class Checker
    {
        void Mistakes(LuaFile f, List<Func> functions)
        {
            List<Tok> c = f.Code;
            if (f.Parse == null) return;
            LaterLocals(f);
            SharedSettings(f, functions);
            SameKeys(f, functions);
            EnglishNames(f, functions);
            bool scaled = f.Text.Contains("GetUIGlobalScale") || f.Text.Contains("GetUICustomScale");
            for (int i = 0; i + 3 < c.Count; i++)
            {
                if (c[i].Kind != Tok.Name || c[i + 1].Text != "(") continue;
                string w = c[i].Text, before = i > 0 ? c[i - 1].Text : "";
                if (w == "zo_callLater") TimerId(f, functions, i);
                else if (w == "SetHandler" && before == ":") TextChanged(f, functions, i);
                else if (w == "SetAnchor" && before == ":") Anchors(f, i);
                else if (w == "sub" || w == "zo_strsub") CutLetters(f, functions, i);
                else if (w == "SetText" && before == ":" && c[i + 2].Kind == Tok.Str) LoneBar(f, c[i + 2]);
                else if (w == "GetStringWidth" && before == ":" && !scaled) Add("width-in-pixels", f.Rel, c[i].Line, LineOf(f, c[i].Line));
            }
        }

        // ---- a local of the file used above the line that makes it
        Dictionary<string, int> LaterMade(LuaFile f)
        {
            var made = new Dictionary<string, int>(StringComparer.Ordinal);
            List<Tok> c = f.Code;
            int blocks = 0;
            for (int i = 0; i < c.Count; i++)
            {
                if (c[i].Kind != Tok.Name) continue;
                string w = c[i].Text;
                if (w == "function" || w == "if" || w == "do" || w == "repeat") blocks++;
                else if (w == "end" || w == "until") blocks--;
                if (w != "local" || blocks != 0) continue;
                int j = c[i + 1].Text == "function" ? i + 2 : i + 1;
                while (j < c.Count && c[j].Kind == Tok.Name)
                {
                    if (!made.ContainsKey(c[j].Text)) made[c[j].Text] = j;
                    if (j + 1 >= c.Count || c[j + 1].Text != ",") break;
                    j += 2;
                }
            }
            return made;
        }

        bool UsedTooEarly(Ref r, Dictionary<string, int> made)
        {
            int at;
            return !r.Write && made.TryGetValue(r.Name, out at) && at > r.Tok
                && !defined.Has(r.Name) && !Game.Names.Has(r.Name) && !LuaNames.Has(r.Name) && !Rules.AllowedGlobal(r.Name);
        }

        void LaterLocals(LuaFile f)
        {
            Dictionary<string, int> made = LaterMade(f);
            var told = new Words();
            foreach (Ref r in f.Parse.Refs)
            {
                if (told.Has(r.Name) || !UsedTooEarly(r, made)) continue;
                told.Add(r.Name);
                Add("local-made-later", f.Rel, r.Line, LineOf(f, r.Line), r.Name, Num(f.Code[made[r.Name]].Line));
            }
        }

        // ---- two settings that write the same saved field
        sealed class Write
        {
            public string Field, Root;
            public int Tok;
            public List<string> Labels;   // what names the setting to the player
        }

        // The name = ... of the table a token is in: the same setting may stand in two menus.
        static List<string> LabelOf(List<Tok> c, int at)
        {
            var labels = new List<string>();
            int depth = 0, open = at;
            for (; open > 0; open--)
            {
                if (c[open].Kind != Tok.Op) continue;
                if (c[open].Text == "}" || c[open].Text == ")") depth++;
                else if ((c[open].Text == "{" || c[open].Text == "(") && --depth < 0) break;
            }
            if (open == 0 || c[open].Text != "{") return labels;
            foreach (string part in CallArgs(c, open)) if (part.StartsWith("name=")) labels.Add(part.Substring(5));
            return labels;
        }

        // Arguments that can be a shown name: a text, or a call that gets one.
        static List<string> LabelsIn(List<string> args, int field)
        {
            var labels = new List<string>();
            for (int i = 0; i < args.Count; i++) if (i != field && (args[i].IndexOf('"') >= 0 || args[i].IndexOf('(') > 0)) labels.Add(args[i]);
            return labels;
        }

        static bool SameSetting(Write a, Write b)
        {
            foreach (string label in a.Labels) if (b.Labels.Contains(label)) return true;
            return false;
        }

        // The field a "TARGET = value" writes when value is exactly the name given; null for anything else.
        static Write PlainWrite(List<Tok> c, int at, string value, bool lastIsName)
        {
            var sb = new StringBuilder();
            int start = at;
            for (; at < c.Count && at < start + 24 && !(c[at].Kind == Tok.Op && c[at].Text == "="); at++)
            {
                Tok k = c[at];
                if (k.Kind == Tok.Name && Parser.IsKeyword(k.Text)) return null;
                if (k.Text == "[" && at + 2 < c.Count && c[at + 2].Text == "]")
                {
                    bool named = lastIsName && c[at + 1].Kind == Tok.Name && c[at + 3 < c.Count ? at + 3 : at].Text == "=";
                    if (c[at + 1].Kind != Tok.Str && c[at + 1].Kind != Tok.Number && !named) return null;
                    sb.Append('.').Append(c[at + 1].Kind == Tok.Str ? Inside(c[at + 1].Text) : c[at + 1].Text);
                    at += 2;
                    continue;
                }
                if (k.Kind == Tok.Op && ".:()".IndexOf(k.Text, StringComparison.Ordinal) < 0) return null;
                sb.Append(k.Text);
            }
            if (at + 2 >= c.Count || c[at].Text != "=" || c[at + 1].Text != value || c[start].Kind != Tok.Name) return null;
            Tok next = c[at + 2];
            if (next.Kind != Tok.Name && next.Text != ";") return null;
            if (next.Text == "and" || next.Text == "or" || sb.ToString().LastIndexOf('.') < 0) return null;
            return new Write { Field = sb.ToString(), Root = c[start].Text, Tok = start };
        }

        static string Inside(string quoted)
        {
            return quoted.Length >= 2 && quoted[0] != '[' ? quoted.Substring(1, quoted.Length - 2) : quoted;
        }

        // Which variable a name means at a token: "" for one of the whole file, else its function; null when unsure.
        static string ScopeOf(List<Tok> c, List<Func> functions, string root, int at)
        {
            for (int n = functions.Count - 1; n >= 0; n--)
            {
                Func fn = functions[n];
                if (fn.Start > at || fn.End < at) continue;
                int made = fn.Params.Contains(root) ? 1 : 0;
                for (int i = fn.Start; i < fn.End; i++)
                {
                    if (c[i].Text == "local" || c[i].Text == "for")
                    {
                        for (int j = i + 1; j < fn.End && (c[j].Kind == Tok.Name || c[j].Text == ",") && c[j].Text != "in"; j++) if (c[j].Text == root) made++;
                    }
                }
                if (made > 1) return null;
                if (made == 1) return "@" + Num(fn.Start);
            }
            return "";
        }

        void SharedSettings(LuaFile f, List<Func> functions)
        {
            if (!f.Text.Contains("setFunc")) return;
            List<Tok> c = f.Code;
            var writes = new List<Write>();
            var helpers = new List<KeyValuePair<Func, KeyValuePair<int, string>>>();
            for (int i = 0; i + 6 < c.Count; i++)
            {
                if (c[i].Text != "setFunc" || c[i + 1].Text != "=") continue;
                Func set = Setter(c, functions, i);
                if (set == null) { AddCallWrite(c, functions, i + 2, writes); continue; }
                if (set.Params.Count != 1) continue;
                int close = set.Start;
                while (c[close].Text != ")") close++;
                Write w = PlainWrite(c, close + 1, set.Params[0], true);
                if (w == null) continue;
                string scope = ScopeOf(c, functions, w.Root, i);
                if (scope == null) continue;
                Func helper = HelperOf(c, functions, i, w);
                string field = w.Field.Substring(w.Field.LastIndexOf('.') + 1);
                if (helper != null) helpers.Add(new KeyValuePair<Func, KeyValuePair<int, string>>(helper,
                    new KeyValuePair<int, string>(helper.Params.IndexOf(field), scope + w.Field.Substring(0, w.Field.LastIndexOf('.')))));
                else if (!VariableIndex(c, close + 1)) writes.Add(new Write { Field = scope + w.Field, Tok = i, Labels = LabelOf(c, i) });
            }
            foreach (var h in helpers) HelperWrites(c, h.Key, h.Value.Key, h.Value.Value, writes);
            writes.Sort((a, b) => a.Tok.CompareTo(b.Tok));
            var first = new Dictionary<string, Write>(StringComparer.Ordinal);
            foreach (Write w in writes)
            {
                int line = c[w.Tok].Line;
                Write at;
                if (!first.TryGetValue(w.Field, out at)) { first[w.Field] = w; continue; }
                if (SameSetting(at, w)) continue;
                Add("setting-shared-field", f.Rel, line, LineOf(f, line), Regex.Replace(w.Field, @"^@\d+", ""), Num(c[at.Tok].Line));
            }
        }

        // What setFunc = runs: a function written there, or one made above it that can be seen from there.
        static Func Setter(List<Tok> c, List<Func> functions, int at)
        {
            bool named = c[at + 2].Kind == Tok.Name && (c[at + 3].Text == "," || c[at + 3].Text == "}");
            Func found = null;
            foreach (Func fn in functions)
            {
                if (fn.Start == at + 2) return fn;
                if (named && fn.Name == c[at + 2].Text && fn.End < at && SeenFrom(functions, fn, at)) found = fn;
            }
            return found;
        }

        static bool SeenFrom(List<Func> functions, Func made, int at)
        {
            foreach (Func around in functions) if (around.Start < made.Start && around.End > made.End && around.End < at) return false;
            return true;
        }

        // setFunc = Helper(saved, "field")
        static void AddCallWrite(List<Tok> c, List<Func> functions, int at, List<Write> writes)
        {
            int open = at;
            while (open < c.Count && (c[open].Kind == Tok.Name || c[open].Text == ".")) open++;
            if (open == at || open + 4 >= c.Count || c[open].Text != "(") return;
            int close = Closing(c, open, "(", ")");
            if (close < 0 || c[close - 1].Kind != Tok.Str || c[close - 2].Text != ",") return;
            var target = new StringBuilder();
            for (int j = open + 1; j < close - 2; j++)
            {
                if (c[j].Kind != Tok.Name && c[j].Text != ".") return;
                target.Append(c[j].Text);
            }
            string scope = ScopeOf(c, functions, c[open + 1].Text, at);
            if (scope != null && target.Length > 0) writes.Add(new Write { Field = scope + target + "." + Inside(c[close - 1].Text), Tok = at, Labels = LabelOf(c, at - 1) });
        }

        static bool VariableIndex(List<Tok> c, int at)
        {
            for (; at + 1 < c.Count && c[at].Text != "="; at++) if (c[at].Text == "[" && c[at + 1].Kind == Tok.Name) return true;
            return false;
        }

        // The function around a setFunc that gets the field's name as a parameter: saved[field] = value.
        static Func HelperOf(List<Tok> c, List<Func> functions, int at, Write w)
        {
            if (!VariableIndex(c, w.Tok)) return null;
            string field = w.Field.Substring(w.Field.LastIndexOf('.') + 1);
            Func inner = null;
            foreach (Func fn in functions) if (fn.Start < at && fn.End > at) inner = fn;
            return inner != null && inner.Name.Length > 0 && inner.Params.Contains(field) ? inner : null;
        }

        static void HelperWrites(List<Tok> c, Func helper, int index, string saved, List<Write> writes)
        {
            string name = helper.Name.Substring(helper.Name.LastIndexOfAny(new[] { '.', ':' }) + 1);
            for (int i = 1; i + 2 < c.Count; i++)
            {
                if (c[i].Kind != Tok.Name || c[i].Text != name || c[i + 1].Text != "(" || (i > helper.Start && i < helper.End)) continue;
                List<string> args = CallArgs(c, i + 1);
                if (index >= args.Count || args[index].Length < 3 || args[index][0] != '"' || args[index].IndexOf('"', 1) != args[index].Length - 1) continue;
                writes.Add(new Write { Field = saved + "." + Inside(args[index]), Tok = i, Labels = LabelsIn(args, index) });
            }
        }

        // ---- pairs() over a ZO_SavedVars object, which only passes reads on
        void PairsOverSaved()
        {
            var everywhere = new Words();
            var here = new Dictionary<LuaFile, Words>();
            var functions = new Dictionary<LuaFile, List<Func>>();
            foreach (LuaFile f in addon.Lua)
            {
                here[f] = new Words();
                functions[f] = f.Text.Contains("ZO_SavedVars") ? Functions(f) : null;
                List<Tok> c = f.Code;
                for (int i = 2; i + 2 < c.Count; i++)
                {
                    if (c[i].Text != "ZO_SavedVars" || c[i + 1].Text != ":" || !c[i + 2].Text.StartsWith("New") || c[i - 1].Text != "=") continue;
                    string name = NameBefore(c, i - 2);
                    if (name.IndexOf('.') > 0 && !f.Locals.Has(name.Split('.')[0])) everywhere.Add(name);
                    else if (name.Length > 0) here[f].Add(ScopeOf(c, functions[f], name.Split('.')[0], i) + name);
                }
            }
            foreach (LuaFile f in addon.Lua)
            {
                if (f.Library) continue;
                List<Tok> c = f.Code;
                for (int i = 0; i + 3 < c.Count; i++)
                {
                    if ((c[i].Text != "pairs" && c[i].Text != "next") || c[i + 1].Text != "(") continue;
                    int close = Closing(c, i + 1, "(", ")");
                    string name = close > 0 ? NameBefore(c, close - 1) : "";
                    if (name.Length == 0 || close != i + 2 + name.Split('.').Length * 2 - 1) continue;
                    bool mine = functions[f] != null && here[f].Has(ScopeOf(c, functions[f], name.Split('.')[0], i) + name);
                    if (mine || everywhere.Has(name)) Add("pairs-over-saved", f.Rel, c[i].Line, LineOf(f, c[i].Line), name);
                }
            }
        }

        // ---- a name given twice in one table, or a text id made twice in one file
        sealed class Keys
        {
            public int Function;
            public Dictionary<string, int> Seen;   // null inside ( ) and [ ]
        }

        void SameKeys(LuaFile f, List<Func> functions)
        {
            List<Tok> c = f.Code;
            var owner = new int[c.Count];
            foreach (Func fn in functions) for (int i = fn.Start; i <= fn.End; i++) owner[i] = fn.Start + 1;
            var open = new List<Keys>();
            var ids = new Dictionary<string, int>(StringComparer.Ordinal);
            for (int i = 0; i + 3 < c.Count; i++)
            {
                Tok k = c[i];
                if (k.Kind == Tok.Op && "([{".Contains(k.Text))
                {
                    Keys around = open.Count > 0 ? open[open.Count - 1] : null;
                    if (k.Text == "[" && around != null && c[i + 1].Kind == Tok.Str && c[i + 2].Text == "]" && IsKey(c, i, i + 3, around, owner))
                        Twice(f, around.Seen, Inside(c[i + 1].Text), k.Line);
                    open.Add(new Keys { Function = owner[i], Seen = k.Text == "{" ? new Dictionary<string, int>(StringComparer.Ordinal) : null });
                }
                else if (k.Kind == Tok.Op && ")]}".Contains(k.Text) && open.Count > 0) open.RemoveAt(open.Count - 1);
                else if (k.Kind == Tok.Name && open.Count > 0 && IsKey(c, i, i + 1, open[open.Count - 1], owner)) Twice(f, open[open.Count - 1].Seen, k.Text, k.Line);
                else if (f.Language && k.Kind == Tok.Name && StringIdCall.IsMatch(k.Text) && c[i + 1].Text == "(" && c[i + 3].Text == ",")
                    Twice(f, ids, c[i + 2].Kind == Tok.Str ? Inside(c[i + 2].Text) : c[i + 2].Text, k.Line);
            }
        }

        static bool IsKey(List<Tok> c, int at, int equals, Keys table, int[] owner)
        {
            if (table.Seen == null || table.Function != owner[at] || c[equals].Kind != Tok.Op || c[equals].Text != "=") return false;
            return c[at - 1].Kind == Tok.Op && (c[at - 1].Text == "{" || c[at - 1].Text == "," || c[at - 1].Text == ";");
        }

        void Twice(LuaFile f, Dictionary<string, int> seen, string key, int line)
        {
            int at;
            if (seen.TryGetValue(key, out at)) Add("same-key-twice", f.Rel, line, LineOf(f, line), key, Num(at));
            else seen[key] = line;
        }

        // ---- zo_callLater hands its timer number to the function
        void TimerId(LuaFile f, List<Func> functions, int i)
        {
            List<Tok> c = f.Code;
            int comma = i + 2;
            while (comma < c.Count && (c[comma].Kind == Tok.Name || c[comma].Text == ".")) comma++;
            if (comma >= c.Count || c[comma].Text != ",") return;
            string name = NameBefore(c, comma - 1);
            Func made = Called(functions, name, i);
            if (made == null || made.Name.Contains(":") || made.Params.Count == 0 || made.Params[0].StartsWith("_")) return;
            Add("timer-id-as-value", f.Rel, c[i].Line, LineOf(f, c[i].Line), name, made.Params[0]);
        }

        // The one function of this file with that name; null when there is none, several, or a parameter hides it.
        static Func Called(List<Func> functions, string name, int at)
        {
            Func found = null;
            foreach (Func fn in functions)
            {
                if (fn.Start < at && fn.End > at && fn.Params.Contains(name)) return null;
                if (name.Length == 0 || fn.Name != name) continue;
                if (found != null) return null;
                found = fn;
            }
            return found;
        }

        // ---- SetText on the edit box whose OnTextChanged is running
        void TextChanged(LuaFile f, List<Func> functions, int i)
        {
            List<Tok> c = f.Code;
            if (c[i + 2].Kind != Tok.Str || Inside(c[i + 2].Text) != "OnTextChanged" || c[i + 3].Text != "," || i + 4 >= c.Count) return;
            Func body = null;
            if (c[i + 4].Text == "function") { foreach (Func fn in functions) if (fn.Start == i + 4) body = fn; }
            else
            {
                int close = Closing(c, i + 1, "(", ")");
                int end = i + 4;
                while (end < close && (c[end].Kind == Tok.Name || c[end].Text == ".")) end++;
                body = Called(functions, NameBefore(c, end - 1), i);
            }
            if (body == null) return;
            for (int j = body.Start; j + 4 < body.End; j++) if (c[j].Text == "GetText" && c[j + 3].Text == "~=") return;   // it settles by itself
            string box = NameBefore(c, i - 2), self = body.Params.Count > 0 ? body.Params[0] : "";
            for (int j = body.Start; j + 2 < body.End; j++)
            {
                if (c[j].Text != "SetText" || c[j + 1].Text != "(" || c[j - 1].Text != ":") continue;
                string on = NameBefore(c, j - 2);
                if (on.Length > 0 && (on == self || on == box)) Add("text-set-while-typing", f.Rel, c[j].Line, LineOf(f, c[j].Line), on);
            }
        }

        // ---- a corner anchor followed by a LEFT or RIGHT one on the same control
        void Anchors(LuaFile f, int i)
        {
            List<Tok> c = f.Code;
            string corner = c[i + 2].Text;
            if (corner != "TOPLEFT" && corner != "TOPRIGHT" && corner != "BOTTOMLEFT" && corner != "BOTTOMRIGHT") return;
            string control = NameBefore(c, i - 2);
            int next = Closing(c, i + 1, "(", ")") + 1;
            if (next < 1 || control.Length == 0) return;
            int call = next + control.Split('.').Length * 2;
            if (call + 2 >= c.Count || c[call].Text != "SetAnchor" || c[call - 1].Text != ":" || NameBefore(c, call - 2) != control) return;
            string side = c[call + 2].Text;
            if ((side != "LEFT" && side != "RIGHT") || CallArgs(c, call + 1).Count > 5) return;   // a sixth argument ties one direction only
            Add("anchor-to-middle", f.Rel, c[call].Line, LineOf(f, c[call].Line), corner, side);
        }

        // A function that reads single bytes finds where a letter ends by itself.
        static bool LooksAtBytes(List<Tok> c, List<Func> functions, int at)
        {
            foreach (Func fn in functions)
            {
                if (fn.Start > at || fn.End < at) continue;
                for (int i = fn.Start; i < fn.End; i++) if (c[i].Text == "byte" && c[i + 1].Text == "(") return true;
            }
            return false;
        }

        // ---- a shown text cut by bytes
        void CutLetters(LuaFile f, List<Func> functions, int i)
        {
            List<Tok> c = f.Code;
            int close = Closing(c, i + 1, "(", ")");
            if (close < 0 || close + 2 >= c.Count) return;
            List<string> args = CallArgs(c, i + 1);
            bool method = i > 0 && c[i - 1].Text == ":";
            int from = method ? 0 : 1;
            if (args.Count != from + 2 || args[from] != "1" || LooksAtBytes(c, functions, i)) return;
            string line = LineOf(f, c[i].Line);
            string tail = c[close + 1].Text == ".." && c[close + 2].Kind == Tok.Str ? Inside(c[close + 2].Text) : "";
            if (tail.StartsWith("...") || tail.StartsWith("\u2026") || line.Contains("ZoUTF8StringLength")) Add("text-cut-by-bytes", f.Rel, c[i].Line, line);
        }

        // ---- a single | in shown text
        static readonly Regex Bar = new Regex(@"^(?:[^|]|\|\||\|[^\s|])*\|(?:\s|$)", RegexOptions.Compiled);

        void LoneBar(LuaFile f, Tok text)
        {
            string s = Inside(text.Text);
            if (s.Length > 0 && Bar.IsMatch(s)) Add("single-bar", f.Rel, text.Line, LineOf(f, text.Line));
        }

        // ---- the game's own names compared with English words
        static readonly Regex GameName = new Regex(@"^(?:Get\w*Name(?:ById|ByIndex)?|GetUnitBuffInfo|GetCompletedQuestInfo)$", RegexOptions.Compiled);
        static readonly Regex PlayerMade = new Regex(@"^Get(?:Unit|Raw|Current|Guild|Friend|Ignored|Display|World|Group|Player|Owner|Mail|Armory|Addon|AddOn)\w*Name(?:ById|ByIndex)?$|DisplayName$", RegexOptions.Compiled);
        static readonly Regex EnglishWord = new Regex(@"^[A-Za-z][a-z]{2,}[A-Za-z' -]*$", RegexOptions.Compiled);
        static readonly Words Wrappers = Parser.MakeWords("zo_strformat zo_strlower zo_strtrim zo_strupper string lower upper");

        void EnglishNames(LuaFile f, List<Func> functions)
        {
            List<Tok> c = f.Code;
            for (int i = 1; i + 2 < c.Count; i++)
            {
                if (c[i].Kind != Tok.Name || c[i + 1].Text != "(" || !GameName.IsMatch(c[i].Text) || PlayerMade.IsMatch(c[i].Text)) continue;
                if (c[i - 1].Text == "." || c[i - 1].Text == ":" || c[i - 1].Text == "function" || !Game.Names.Has(c[i].Text)) continue;
                int after = Closing(c, i + 1, "(", ")") + 1;
                if (after < 1) continue;
                int from = i;
                while (from > 0 && (c[from - 1].Text == "(" || c[from - 1].Text == "," || c[from - 1].Text == "." || c[from - 1].Kind == Tok.Str || Wrappers.Has(c[from - 1].Text))) from--;
                while (after < c.Count && c[after].Text == ")") after++;
                NextToWords(f, after, c[i].Text);
                if (from >= 2 && (c[from - 1].Text == "==" || c[from - 1].Text == "~=") && IsWords(c[from - 2])) English(f, c[from - 2], c[i].Text);
                if (from < 2 || c[from - 1].Text != "=") continue;
                string name = "";
                for (int j = from - 2; j >= 0 && (c[j].Text == "," || (c[j].Kind == Tok.Name && !Parser.IsKeyword(c[j].Text))) && c[j].Line == c[from - 1].Line; j--) name = c[j].Kind == Tok.Name ? c[j].Text : name;
                Func around = null;
                foreach (Func fn in functions) if (fn.Start < i && fn.End > i) around = fn;
                for (int j = after; around != null && name.Length > 0 && j < around.End; j++)
                {
                    if (c[j].Text != name || c[j].Kind != Tok.Name || c[j - 1].Text == "." || c[j - 1].Text == ":") continue;
                    if (c[j + 1].Text == "=" || c[j - 1].Text == "local") break;
                    NextToWords(f, j + 1, c[i].Text);
                }
            }
        }

        static bool IsWords(Tok k) { return k.Kind == Tok.Str && EnglishWord.IsMatch(Inside(k.Text)); }

        void NextToWords(LuaFile f, int at, string call)
        {
            List<Tok> c = f.Code;
            if (at + 1 < c.Count && (c[at].Text == "==" || c[at].Text == "~=") && IsWords(c[at + 1])) English(f, c[at + 1], call);
        }

        void English(LuaFile f, Tok word, string call)
        {
            Add("english-name-test", f.Rel, word.Line, LineOf(f, word.Line), call, Inside(word.Text));
        }
    }
}
