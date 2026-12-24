// Fury's Addon Checker: every check, in plain C# 5 so Windows PowerShell 5.1 can build it without installs.
// FurysAddonCheckerEngine.ps1 builds this file once and keeps the result in the helper's data folder.
// It only reads addon files. Writing (fix list, results for the game) is done by the PowerShell side.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;

namespace FurysAddonChecker
{
    // Windows only, for the helper's window: the calls that bring it to the front, and the program Windows
    // opens a file type with. Nothing else calls them, and they are never called on other systems.
    public static class Win
    {
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr window);
        [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int how);
        [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr window);
        [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr window, IntPtr process);
        [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
        [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint from, uint to, bool attach);
        [DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
        [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
        static extern uint AssocQueryString(uint flags, uint what, string assoc, string extra, StringBuilder text, ref uint size);

        // The program that opens files with this ending (".lua"), or "" when none is set.
        public static string OpenWith(string ending)
        {
            try
            {
                uint size = 1024;
                var text = new StringBuilder((int)size);
                // 0x400 = ignore unknown types, 2 = the program's file
                return AssocQueryString(0x400, 2, ending, "open", text, ref size) == 0 ? text.ToString() : "";
            }
            catch (Exception) { return ""; }
        }
    }

    // Small JSON reader and writer for the rules files and the results.
    public static class Json
    {
        public static object Parse(string text)
        {
            int i = 0;
            object v = Value(text, ref i);
            Skip(text, ref i);
            if (i < text.Length) throw Fail(text, i, "text after the end");
            return v;
        }

        static Exception Fail(string t, int i, string what)
        {
            int line = 1;
            for (int k = 0; k < i && k < t.Length; k++) if (t[k] == '\n') line++;
            return new FormatException(string.Format("line {0}: {1}", line, what));
        }

        static void Skip(string t, ref int i)
        {
            while (i < t.Length)
            {
                char c = t[i];
                if (c == ' ' || c == '\t' || c == '\r' || c == '\n' || c == '\uFEFF') { i++; continue; }
                if (c == '/' && i + 1 < t.Length && t[i + 1] == '/')
                {
                    while (i < t.Length && t[i] != '\n') i++;
                    continue;
                }
                break;
            }
        }

        static object Value(string t, ref int i)
        {
            Skip(t, ref i);
            if (i >= t.Length) throw Fail(t, i, "unexpected end");
            char c = t[i];
            if (c == '{')
            {
                var obj = new Dictionary<string, object>();
                i++;
                Skip(t, ref i);
                if (i < t.Length && t[i] == '}') { i++; return obj; }
                while (true)
                {
                    Skip(t, ref i);
                    if (i >= t.Length || t[i] != '"') throw Fail(t, i, "a \"name\" was expected");
                    string key = Str(t, ref i);
                    Skip(t, ref i);
                    if (i >= t.Length || t[i] != ':') throw Fail(t, i, "':' was expected");
                    i++;
                    obj[key] = Value(t, ref i);
                    Skip(t, ref i);
                    if (i < t.Length && t[i] == ',') { i++; continue; }
                    if (i < t.Length && t[i] == '}') { i++; return obj; }
                    throw Fail(t, i, "',' or '}' was expected");
                }
            }
            if (c == '[')
            {
                var list = new List<object>();
                i++;
                Skip(t, ref i);
                if (i < t.Length && t[i] == ']') { i++; return list; }
                while (true)
                {
                    list.Add(Value(t, ref i));
                    Skip(t, ref i);
                    if (i < t.Length && t[i] == ',') { i++; continue; }
                    if (i < t.Length && t[i] == ']') { i++; return list; }
                    throw Fail(t, i, "',' or ']' was expected");
                }
            }
            if (c == '"') return Str(t, ref i);
            if (Word(t, i, "true")) { i += 4; return true; }
            if (Word(t, i, "false")) { i += 5; return false; }
            if (Word(t, i, "null")) { i += 4; return null; }
            int s = i;
            while (i < t.Length && "+-0123456789.eE".IndexOf(t[i]) >= 0) i++;
            double d;
            if (i == s || !double.TryParse(t.Substring(s, i - s), NumberStyles.Float, CultureInfo.InvariantCulture, out d))
                throw Fail(t, s, "a value was expected");
            return d;
        }

        static bool Word(string t, int i, string w)
        {
            return string.CompareOrdinal(t, i, w, 0, w.Length) == 0;
        }

        static string Str(string t, ref int i)
        {
            var sb = new StringBuilder();
            i++;
            while (i < t.Length && t[i] != '"')
            {
                char c = t[i++];
                if (c != '\\') { sb.Append(c); continue; }
                if (i >= t.Length) break;
                char e = t[i++];
                switch (e)
                {
                    case 'n': sb.Append('\n'); break;
                    case 'r': sb.Append('\r'); break;
                    case 't': sb.Append('\t'); break;
                    case 'b': sb.Append('\b'); break;
                    case 'f': sb.Append('\f'); break;
                    case 'u':
                        sb.Append((char)int.Parse(t.Substring(i, 4), NumberStyles.HexNumber, CultureInfo.InvariantCulture));
                        i += 4;
                        break;
                    default: sb.Append(e); break;
                }
            }
            if (i >= t.Length) throw Fail(t, i, "unfinished text");
            i++;
            return sb.ToString();
        }

        public static string Quote(string s)
        {
            var sb = new StringBuilder(s.Length + 2);
            sb.Append('"');
            foreach (char c in s)
            {
                if (c == '"') sb.Append("\\\"");
                else if (c == '\\') sb.Append("\\\\");
                else if (c == '\n') sb.Append("\\n");
                else if (c == '\r') sb.Append("\\r");
                else if (c == '\t') sb.Append("\\t");
                else if (c < ' ') sb.Append("\\u").Append(((int)c).ToString("x4"));
                else sb.Append(c);
            }
            sb.Append('"');
            return sb.ToString();
        }

        public static string Text(Dictionary<string, object> d, string key, string fallback)
        {
            object v;
            return d != null && d.TryGetValue(key, out v) && v is string ? (string)v : fallback;
        }

        public static List<object> List(Dictionary<string, object> d, string key)
        {
            object v;
            return d != null && d.TryGetValue(key, out v) && v is List<object> ? (List<object>)v : new List<object>();
        }

        public static Dictionary<string, object> Obj(Dictionary<string, object> d, string key)
        {
            object v;
            return d != null && d.TryGetValue(key, out v) ? v as Dictionary<string, object> : null;
        }
    }

    // A word list used as a set (HashSet needs an extra assembly in Windows PowerShell 5.1).
    public sealed class Words
    {
        readonly Dictionary<string, bool> d = new Dictionary<string, bool>(StringComparer.Ordinal);
        public void Add(string w) { d[w] = true; }
        public bool Has(string w) { return w != null && d.ContainsKey(w); }
        public int Count { get { return d.Count; } }
        public IEnumerable<string> All { get { return d.Keys; } }
        public void AddAll(Words other) { foreach (string w in other.All) d[w] = true; }
    }

    public sealed class Tok
    {
        public const int Name = 0, Number = 1, Str = 2, Comment = 3, Op = 4;
        public int Kind;
        public string Text;
        public int Line;
        public int Col;
        public override string ToString() { return Text; }
    }

    // Lua 5.1 tokens. Text must use \n line ends.
    public static class Lexer
    {
        static readonly Regex NumberShape = new Regex(@"^(0[xX][0-9a-fA-F]+|(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?)$");

        public static List<Tok> Run(string s, out string error, out int errorLine)
        {
            var list = new List<Tok>(s.Length / 5 + 16);
            error = null;
            errorLine = 0;
            int i = 0, n = s.Length, line = 1, lineStart = 0;
            while (i < n)
            {
                char c = s[i];
                if (c == '\n') { line++; i++; lineStart = i; continue; }
                if (c == ' ' || c == '\t' || c == '\r' || c == '\f' || c == '\v') { i++; continue; }
                int start = i, startLine = line, col = i - lineStart, kind = Tok.Op, end;
                if (c == '-' && i + 1 < n && s[i + 1] == '-')
                {
                    kind = Tok.Comment;
                    int level = LongOpen(s, i + 2);
                    if (level >= 0)
                    {
                        end = LongClose(s, i + 4 + level, level);
                        if (end < 0) { Fail(ref error, ref errorLine, "unfinished long comment", startLine); end = n; }
                    }
                    else
                    {
                        end = s.IndexOf('\n', i);
                        if (end < 0) end = n;
                    }
                }
                else if (c == '[' && LongOpen(s, i) >= 0)
                {
                    kind = Tok.Str;
                    int level = LongOpen(s, i);
                    end = LongClose(s, i + 2 + level, level);
                    if (end < 0) { Fail(ref error, ref errorLine, "unfinished long string", startLine); end = n; }
                }
                else if (c == '"' || c == '\'')
                {
                    kind = Tok.Str;
                    int j = i + 1;
                    while (j < n && s[j] != c && s[j] != '\n') j += s[j] == '\\' ? 2 : 1;
                    if (j >= n || s[j] != c)
                    {
                        Fail(ref error, ref errorLine, "unfinished string", startLine);
                        end = Math.Min(j, n);
                    }
                    else end = j + 1;
                }
                else if (IsDigit(c) || (c == '.' && i + 1 < n && IsDigit(s[i + 1])))
                {
                    kind = Tok.Number;
                    int j = i;
                    while (j < n && (IsDigit(s[j]) || s[j] == '.')) j++;
                    if (j < n && (s[j] == 'e' || s[j] == 'E'))
                    {
                        j++;
                        if (j < n && (s[j] == '+' || s[j] == '-')) j++;
                    }
                    while (j < n && (IsAlnum(s[j]) || s[j] == '_')) j++;
                    end = j;
                    if (!NumberShape.IsMatch(s.Substring(i, j - i))) Fail(ref error, ref errorLine, "malformed number near '" + s.Substring(i, j - i) + "'", startLine);
                }
                else if (IsAlpha(c) || c == '_')
                {
                    kind = Tok.Name;
                    int j = i + 1;
                    while (j < n && (IsAlnum(s[j]) || s[j] == '_')) j++;
                    end = j;
                }
                else if (c == '.' && i + 2 < n && s[i + 1] == '.' && s[i + 2] == '.') end = i + 3;
                else if (i + 1 < n && s[i + 1] == '=' && (c == '=' || c == '~' || c == '<' || c == '>')) end = i + 2;
                else if (c == '.' && i + 1 < n && s[i + 1] == '.') end = i + 2;
                else if (char.IsHighSurrogate(c) && i + 1 < n) end = i + 2;
                else end = i + 1;
                list.Add(new Tok { Kind = kind, Text = s.Substring(start, end - start), Line = startLine, Col = col });
                for (int k = start; k < end; k++)
                {
                    if (s[k] == '\n') { line++; lineStart = k + 1; }
                }
                i = end;
            }
            return list;
        }

        static void Fail(ref string error, ref int errorLine, string what, int line)
        {
            if (error != null) return;
            error = what;
            errorLine = line;
        }

        public static bool IsDigit(char c) { return c >= '0' && c <= '9'; }
        public static bool IsAlpha(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
        public static bool IsAlnum(char c) { return IsAlpha(c) || IsDigit(c); }

        // "[", "=" x level, "[" at p: the level, else -1.
        public static int LongOpen(string s, int p)
        {
            if (p >= s.Length || s[p] != '[') return -1;
            int q = p + 1;
            while (q < s.Length && s[q] == '=') q++;
            return q < s.Length && s[q] == '[' ? q - p - 1 : -1;
        }

        // Index after the closing "]", "=" x level, "]" found from p, else -1.
        public static int LongClose(string s, int p, int level)
        {
            string close = "]" + new string('=', level) + "]";
            int at = s.IndexOf(close, Math.Min(p, s.Length), StringComparison.Ordinal);
            return at < 0 ? -1 : at + close.Length;
        }
    }

    public sealed class Ref
    {
        public string Name;
        public int Line;
        public int Tok;
        public bool Write;
        public bool Call;
    }

    public sealed class ParseFailure : Exception
    {
        public int Line;
        public ParseFailure(int line, string message) : base(message) { Line = line; }
    }

    // Lua 5.1 parser that only keeps what the checks need: which names are global, and how many
    // functions deep each token sits. It stops at the first syntax error, like the Lua compiler.
    public sealed class Parser
    {
        static readonly Words Keywords = MakeWords("and break do else elseif end false for function if in local nil not or repeat return then true until while");
        static readonly Words Binary = MakeWords("+ - * / % ^ .. == ~= < <= > >= and or");

        readonly List<Tok> t;
        int p, depth;
        public readonly int[] FuncDepth;
        public readonly List<Ref> Refs = new List<Ref>();
        readonly Dictionary<string, int> active = new Dictionary<string, int>(StringComparer.Ordinal);
        readonly List<List<string>> scopes = new List<List<string>>();

        public Parser(List<Tok> code)
        {
            t = code;
            FuncDepth = new int[code.Count];
        }

        public static Words MakeWords(string text)
        {
            var w = new Words();
            foreach (string s in text.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)) w.Add(s);
            return w;
        }

        public static bool IsKeyword(string s) { return Keywords.Has(s); }

        public void Run()
        {
            OpenScope();
            Body();
            if (p < t.Count) throw Error("'<eof>' expected");
            CloseScope();
        }

        struct Exp
        {
            public int Ref;
            public bool Name, Call, Assignable;
        }

        bool Is(string s)
        {
            return p < t.Count && t[p].Kind != Tok.Str && t[p].Kind != Tok.Number && t[p].Text == s;
        }

        bool IsName()
        {
            return p < t.Count && t[p].Kind == Tok.Name && !Keywords.Has(t[p].Text);
        }

        void Next()
        {
            if (p < t.Count) FuncDepth[p] = depth;
            p++;
        }

        int Line { get { return p < t.Count ? t[p].Line : (t.Count > 0 ? t[t.Count - 1].Line : 1); } }

        string Near
        {
            get { return p < t.Count ? t[p].Text : "<eof>"; }
        }

        ParseFailure Error(string what)
        {
            return new ParseFailure(Line, what + " near '" + Near + "'");
        }

        void Expect(string what)
        {
            if (!Is(what)) throw Error("'" + what + "' expected");
            Next();
        }

        void Match(string what, string who, int line)
        {
            if (Is(what)) { Next(); return; }
            if (line == Line) throw Error("'" + what + "' expected");
            throw Error(string.Format("'{0}' expected (to close '{1}' at line {2})", what, who, line));
        }

        string ExpectName()
        {
            if (!IsName()) throw Error("<name> expected");
            string s = t[p].Text;
            Next();
            return s;
        }

        void OpenScope() { scopes.Add(new List<string>()); }

        void CloseScope()
        {
            List<string> s = scopes[scopes.Count - 1];
            foreach (string n in s)
            {
                int c = active[n] - 1;
                if (c == 0) active.Remove(n); else active[n] = c;
            }
            scopes.RemoveAt(scopes.Count - 1);
        }

        void Declare(string n)
        {
            scopes[scopes.Count - 1].Add(n);
            int c;
            active[n] = active.TryGetValue(n, out c) ? c + 1 : 1;
        }

        bool BlockFollow()
        {
            return p >= t.Count || Is("else") || Is("elseif") || Is("end") || Is("until");
        }

        void Block()
        {
            OpenScope();
            Body();
            CloseScope();
        }

        void Body()
        {
            while (!BlockFollow())
            {
                bool last = Statement();
                if (Is(";")) Next();
                if (last) break;
            }
        }

        bool Statement()
        {
            int line = Line;
            string w = p < t.Count && t[p].Kind == Tok.Name ? t[p].Text : "";
            switch (w)
            {
                case "if":
                    Next();
                    Expr();
                    Expect("then");
                    Block();
                    while (Is("elseif"))
                    {
                        Next();
                        Expr();
                        Expect("then");
                        Block();
                    }
                    if (Is("else")) { Next(); Block(); }
                    Match("end", "if", line);
                    return false;
                case "while":
                    Next();
                    Expr();
                    Expect("do");
                    Block();
                    Match("end", "while", line);
                    return false;
                case "do":
                    Next();
                    Block();
                    Match("end", "do", line);
                    return false;
                case "for":
                    For(line);
                    return false;
                case "repeat":
                    Next();
                    OpenScope();
                    Body();
                    Match("until", "repeat", line);
                    Expr();
                    CloseScope();
                    return false;
                case "function":
                    FunctionStatement(line);
                    return false;
                case "local":
                    Next();
                    if (Is("function"))
                    {
                        Next();
                        Declare(ExpectName());
                        FuncBody(false, line);
                    }
                    else Local();
                    return false;
                case "return":
                    Next();
                    if (!BlockFollow() && !Is(";")) ExprList();
                    return true;
                case "break":
                    Next();
                    return true;
                default:
                    ExprStatement();
                    return false;
            }
        }

        void For(int line)
        {
            Next();
            string first = ExpectName();
            if (Is("="))
            {
                Next();
                Expr();
                Expect(",");
                Expr();
                if (Is(",")) { Next(); Expr(); }
                Expect("do");
                OpenScope();
                Declare(first);
                Block();
                CloseScope();
            }
            else if (Is(",") || Is("in"))
            {
                var names = new List<string> { first };
                while (Is(",")) { Next(); names.Add(ExpectName()); }
                Expect("in");
                ExprList();
                Expect("do");
                OpenScope();
                foreach (string n in names) Declare(n);
                Block();
                CloseScope();
            }
            else throw Error("'=' or 'in' expected");
            Match("end", "for", line);
        }

        void FunctionStatement(int line)
        {
            Next();
            int nameTok = p;
            string first = ExpectName();
            int r = Reference(first, nameTok);
            bool plain = true, method = false;
            while (Is(".")) { Next(); ExpectName(); plain = false; }
            if (Is(":")) { Next(); ExpectName(); plain = false; method = true; }
            if (plain && r >= 0) Refs[r].Write = true;
            FuncBody(method, line);
        }

        void Local()
        {
            var names = new List<string>();
            names.Add(ExpectName());
            while (Is(",")) { Next(); names.Add(ExpectName()); }
            if (Is("=")) { Next(); ExprList(); }
            foreach (string n in names) Declare(n);
        }

        void ExprStatement()
        {
            Exp e = Suffixed();
            if (Is("=") || Is(","))
            {
                Target(e);
                while (Is(","))
                {
                    Next();
                    Target(Suffixed());
                }
                Expect("=");
                ExprList();
                return;
            }
            if (e.Call) return;
            if (e.Assignable) throw Error("'=' expected");
            throw Error("syntax error");
        }

        void Target(Exp e)
        {
            if (!e.Assignable) throw Error("syntax error");
            if (e.Name && e.Ref >= 0) Refs[e.Ref].Write = true;
        }

        int Reference(string name, int tok)
        {
            if (active.ContainsKey(name)) return -1;
            Refs.Add(new Ref { Name = name, Line = t[tok].Line, Tok = tok });
            return Refs.Count - 1;
        }

        Exp Primary()
        {
            var e = new Exp { Ref = -1 };
            if (IsName())
            {
                int tok = p;
                string name = t[p].Text;
                Next();
                e.Ref = Reference(name, tok);
                e.Name = true;
                e.Assignable = true;
                return e;
            }
            if (Is("("))
            {
                int line = Line;
                Next();
                Expr();
                Match(")", "(", line);
                return e;
            }
            throw Error("unexpected symbol");
        }

        Exp Suffixed()
        {
            Exp e = Primary();
            bool firstSuffix = true;
            while (p < t.Count)
            {
                if (Is("."))
                {
                    Next();
                    ExpectName();
                    e.Assignable = true;
                    e.Call = false;
                }
                else if (Is("["))
                {
                    Next();
                    Expr();
                    Expect("]");
                    e.Assignable = true;
                    e.Call = false;
                }
                else if (Is(":"))
                {
                    Next();
                    ExpectName();
                    Args();
                    e.Assignable = false;
                    e.Call = true;
                }
                else if (Is("(") || Is("{") || t[p].Kind == Tok.Str)
                {
                    if (firstSuffix && e.Name && e.Ref >= 0) Refs[e.Ref].Call = true;
                    Args();
                    e.Assignable = false;
                    e.Call = true;
                }
                else break;
                if (firstSuffix) { firstSuffix = false; e.Name = false; }
            }
            return e;
        }

        void Args()
        {
            if (t[p].Kind == Tok.Str) { Next(); return; }
            if (Is("{")) { Table(); return; }
            int line = Line;
            if (p > 0 && t[p - 1].Line + LinesIn(t[p - 1]) != line)
                throw Error("ambiguous syntax (function call x new statement)");
            Next();
            if (!Is(")")) ExprList();
            Match(")", "(", line);
        }

        static int LinesIn(Tok k)
        {
            int c = 0;
            foreach (char ch in k.Text) if (ch == '\n') c++;
            return c;
        }

        void Table()
        {
            int line = Line;
            Expect("{");
            while (!Is("}"))
            {
                if (Is("["))
                {
                    Next();
                    Expr();
                    Expect("]");
                    Expect("=");
                    Expr();
                }
                else if (IsName() && p + 1 < t.Count && t[p + 1].Kind == Tok.Op && t[p + 1].Text == "=")
                {
                    Next();
                    Next();
                    Expr();
                }
                else Expr();
                if (Is(",") || Is(";")) Next();
                else break;
            }
            Match("}", "{", line);
        }

        void FuncBody(bool method, int line)
        {
            depth++;
            OpenScope();
            if (method) Declare("self");
            Expect("(");
            if (!Is(")"))
            {
                while (true)
                {
                    if (Is("...")) { Next(); Declare("arg"); break; }
                    Declare(ExpectName());
                    if (!Is(",")) break;
                    Next();
                }
            }
            Expect(")");
            Body();
            Match("end", "function", line);
            CloseScope();
            depth--;
        }

        void ExprList()
        {
            Expr();
            while (Is(",")) { Next(); Expr(); }
        }

        void Expr()
        {
            Unary();
            while (p < t.Count && t[p].Kind != Tok.Str && t[p].Kind != Tok.Number && Binary.Has(t[p].Text))
            {
                Next();
                Unary();
            }
        }

        void Unary()
        {
            while (Is("not") || Is("-") || Is("#")) Next();
            Simple();
        }

        void Simple()
        {
            if (p >= t.Count) throw Error("unexpected symbol");
            Tok k = t[p];
            if (k.Kind == Tok.Number || k.Kind == Tok.Str || Is("nil") || Is("true") || Is("false") || Is("..."))
            {
                Next();
                return;
            }
            if (Is("{")) { Table(); return; }
            if (Is("function"))
            {
                int line = Line;
                Next();
                FuncBody(false, line);
                return;
            }
            Suffixed();
        }
    }

    public sealed class Finding
    {
        public string Rule;
        public string Level;
        public string File;
        public int Line;
        public string[] Args;
        public string Code;
    }

    public sealed class RuleInfo
    {
        public string Id, Level, Group, Name, Found, Why, Fix, Since;
        public bool On = true;
        public bool Own;
        public Dictionary<string, object> Limits = new Dictionary<string, object>();
        public Regex Pattern, Not;
        public string Where = "code";
        public Regex Files, SkipFiles;

        public int Number(string key, int fallback)
        {
            object v;
            if (Limits.TryGetValue(key, out v) && v is double) return (int)(double)v;
            return fallback;
        }

        public List<string> Strings(string key)
        {
            var list = new List<string>();
            object v;
            if (Limits.TryGetValue(key, out v) && v is List<object>)
            {
                foreach (object o in (List<object>)v) if (o is string) list.Add((string)o);
            }
            return list;
        }
    }

    public sealed class SkipEntry
    {
        public string Rule;
        public Regex File;
        public string Text;
    }

    // The rule list: rules.json plus the user's own rules file, if there is one.
    public sealed class Catalog
    {
        public string Version = "0";
        public string UserFile;
        public readonly List<string> Groups = new List<string>();
        public readonly Dictionary<string, string> LevelNames = new Dictionary<string, string>();
        public readonly List<RuleInfo> Rules = new List<RuleInfo>();
        public readonly Dictionary<string, RuleInfo> ById = new Dictionary<string, RuleInfo>(StringComparer.Ordinal);
        public readonly List<Regex> Globals = new List<Regex>();
        public readonly List<SkipEntry> Skips = new List<SkipEntry>();
        public readonly List<string> Problems = new List<string>();

        public static Catalog Load(string rulesFile, string userFile)
        {
            var c = new Catalog();
            var root = ParseFile(rulesFile) as Dictionary<string, object>;
            if (root == null) throw new FormatException(rulesFile + ": not a rules file");
            c.Version = Json.Text(root, "version", "0");
            foreach (object g in Json.List(root, "groups")) if (g is string) c.Groups.Add((string)g);
            var levels = Json.Obj(root, "levels");
            if (levels != null) foreach (var kv in levels) c.LevelNames[kv.Key] = kv.Value as string;
            foreach (object o in Json.List(root, "rules")) c.AddRule(o as Dictionary<string, object>, false);
            if (!string.IsNullOrEmpty(userFile) && File.Exists(userFile))
            {
                c.UserFile = userFile;
                c.LoadUser(ParseFile(userFile) as Dictionary<string, object>);
            }
            return c;
        }

        // A JSON file; a mistake in it is reported with the file's name and the line.
        static object ParseFile(string file)
        {
            try { return Json.Parse(File.ReadAllText(file, Encoding.UTF8)); }
            catch (FormatException e) { throw new FormatException(file + ", " + e.Message); }
        }

        void AddRule(Dictionary<string, object> d, bool own)
        {
            if (d == null) return;
            var r = new RuleInfo
            {
                Id = Json.Text(d, "id", ""),
                Level = Json.Text(d, "level", "should"),
                Group = Json.Text(d, "group", own ? "Own rules" : ""),
                Name = Json.Text(d, "name", ""),
                Found = Json.Text(d, "found", ""),
                Why = Json.Text(d, "why", ""),
                Fix = Json.Text(d, "fix", ""),
                Since = Json.Text(d, "since", ""),
                Own = own
            };
            object on;
            if (d.TryGetValue("on", out on) && on is bool) r.On = (bool)on;
            var limits = Json.Obj(d, "limits");
            if (limits != null) foreach (var kv in limits) r.Limits[kv.Key] = kv.Value;
            if (own)
            {
                string pattern = Json.Text(d, "pattern", "");
                if (pattern == "") { Problems.Add("own rule " + r.Id + " has no pattern"); return; }
                try
                {
                    r.Pattern = new Regex(pattern);
                    string not = Json.Text(d, "not", "");
                    if (not != "") r.Not = new Regex(not);
                }
                catch (ArgumentException e) { Problems.Add("own rule " + r.Id + ": " + e.Message); return; }
                r.Where = Json.Text(d, "where", "code");
                r.Files = Glob(Json.Text(d, "files", r.Where == "manifest" ? "*.txt" : "*.lua"));
                string skip = Json.Text(d, "skip_files", "");
                if (skip != "") r.SkipFiles = Glob(skip);
                if (!Groups.Contains(r.Group)) Groups.Add(r.Group);
            }
            if (r.Id == "") return;
            if (ById.ContainsKey(r.Id)) Rules.Remove(ById[r.Id]);
            ById[r.Id] = r;
            Rules.Add(r);
        }

        void LoadUser(Dictionary<string, object> d)
        {
            if (d == null) { Problems.Add("your rules file is not a JSON object"); return; }
            foreach (object o in Json.List(d, "rules")) AddRule(o as Dictionary<string, object>, true);
            foreach (object o in Json.List(d, "off"))
            {
                RuleInfo r;
                if (o is string && ById.TryGetValue((string)o, out r)) r.On = false;
            }
            foreach (object o in Json.List(d, "on"))
            {
                RuleInfo r;
                if (o is string && ById.TryGetValue((string)o, out r)) r.On = true;
            }
            var levels = Json.Obj(d, "levels");
            if (levels != null)
            {
                foreach (var kv in levels)
                {
                    RuleInfo r;
                    if (ById.TryGetValue(kv.Key, out r) && kv.Value is string) r.Level = (string)kv.Value;
                }
            }
            var limits = Json.Obj(d, "limits");
            if (limits != null)
            {
                foreach (var kv in limits)
                {
                    RuleInfo r;
                    if (!ById.TryGetValue(kv.Key, out r)) continue;
                    var inner = kv.Value as Dictionary<string, object>;
                    if (inner != null) { foreach (var x in inner) r.Limits[x.Key] = x.Value; continue; }
                    foreach (string key in MainLimit) if (r.Limits.ContainsKey(key)) { r.Limits[key] = kv.Value; break; }
                }
            }
            foreach (object o in Json.List(d, "globals"))
            {
                if (o is string) Globals.Add(Glob((string)o, false));
            }
            foreach (object o in Json.List(d, "skip"))
            {
                var s = o as Dictionary<string, object>;
                if (s == null) continue;
                Skips.Add(new SkipEntry { Rule = Json.Text(s, "rule", ""), File = Glob(Json.Text(s, "file", "*")), Text = Json.Text(s, "text", "") });
            }
        }

        static readonly string[] MainLimit = { "width", "depth", "lines" };

        // "*" any run of characters but "/", "**" anything; a pattern without "/" matches the file name.
        public static Regex Glob(string pattern)
        {
            return Glob(pattern, true);
        }

        public static Regex Glob(string pattern, bool path)
        {
            var sb = new StringBuilder("^");
            bool name = path && pattern.IndexOf('/') < 0;
            if (name) sb.Append("(?:.*/)?");
            for (int i = 0; i < pattern.Length; i++)
            {
                char c = pattern[i];
                if (c == '*' && i + 1 < pattern.Length && pattern[i + 1] == '*') { sb.Append(".*"); i++; }
                else if (c == '*') sb.Append(path ? "[^/]*" : ".*");
                else if (c == '?') sb.Append('.');
                else sb.Append(Regex.Escape(c.ToString()));
            }
            sb.Append('$');
            return new Regex(sb.ToString(), RegexOptions.IgnoreCase);
        }

        public void OnlyGroups(IEnumerable<string> groups)
        {
            var keep = new Dictionary<string, bool>(StringComparer.OrdinalIgnoreCase);
            foreach (string g in groups) keep[g] = true;
            foreach (RuleInfo r in Rules) if (!keep.ContainsKey(r.Group)) r.On = false;
        }

        public bool On(string id)
        {
            RuleInfo r;
            return ById.TryGetValue(id, out r) && r.On;
        }

        public RuleInfo Get(string id)
        {
            RuleInfo r;
            return ById.TryGetValue(id, out r) ? r : null;
        }

        public bool AllowedGlobal(string name)
        {
            foreach (Regex g in Globals) if (g.IsMatch(name)) return true;
            return false;
        }
    }

    // What the game has: names, method names, functions that always answer.
    public sealed class GameData
    {
        public int Api;
        public readonly Words Names = new Words();
        public readonly Words Methods = new Words();
        public readonly Words Returns = new Words();

        public static GameData Load(string folder)
        {
            var g = new GameData();
            g.Api = Read(Path.Combine(folder, "game-names.txt"), g.Names);
            Read(Path.Combine(folder, "game-methods.txt"), g.Methods);
            Read(Path.Combine(folder, "game-returns.txt"), g.Returns);
            return g;
        }

        static int Read(string file, Words into)
        {
            int api = 0;
            if (!File.Exists(file)) return 0;
            foreach (string raw in File.ReadAllLines(file, Encoding.UTF8))
            {
                string line = raw.Trim();
                if (line.StartsWith("# api "))
                {
                    int.TryParse(line.Substring(6).Trim(), out api);
                    continue;
                }
                if (line.Length == 0 || line[0] == '#') continue;
                into.Add(line);
            }
            return api;
        }
    }

    public sealed class LuaFile
    {
        public string Rel;
        public string Text;
        public string[] Lines;
        public List<Tok> All;
        public List<Tok> Code;
        public string[] Clean;
        public string Error;
        public int ErrorLine;
        public Parser Parse;
        public bool Language;
        public bool Library;
        public bool Bom;
        public Words Locals;

        public static LuaFile Read(string path, string rel)
        {
            byte[] bytes = File.ReadAllBytes(path);
            var f = new LuaFile { Rel = rel };
            int skip = 0;
            if (bytes.Length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) { f.Bom = true; skip = 3; }
            string text = new UTF8Encoding(false, false).GetString(bytes, skip, bytes.Length - skip);
            f.Text = text.Replace("\r\n", "\n").Replace('\r', '\n');
            f.Lines = f.Text.Split('\n');
            string error;
            int errorLine;
            f.All = Lexer.Run(f.Text, out error, out errorLine);
            f.Error = error;
            f.ErrorLine = errorLine;
            f.Code = new List<Tok>(f.All.Count);
            foreach (Tok k in f.All) if (k.Kind != Tok.Comment) f.Code.Add(k);
            f.Clean = MakeClean(f.Text, f.All).Split('\n');
            if (error == null)
            {
                var parser = new Parser(f.Code);
                try
                {
                    parser.Run();
                    f.Parse = parser;
                }
                catch (ParseFailure e)
                {
                    f.Error = e.Message;
                    f.ErrorLine = e.Line;
                }
            }
            return f;
        }

        // Comments and the insides of strings become spaces; quotes and line breaks stay, so columns match.
        static string MakeClean(string text, List<Tok> all)
        {
            var sb = new StringBuilder(text);
            int line = 1, at = 0;
            foreach (Tok k in all)
            {
                while (line < k.Line)
                {
                    at = text.IndexOf('\n', at) + 1;
                    line++;
                }
                int start = at + k.Col;
                if (k.Kind == Tok.Comment) Blank(sb, start, k.Text.Length, -1);
                else if (k.Kind == Tok.Str) Blank(sb, start, k.Text.Length, k.Text[0] == '[' ? '"' : k.Text[0]);
            }
            return sb.ToString();
        }

        static void Blank(StringBuilder sb, int start, int length, int quote)
        {
            for (int i = 0; i < length && start + i < sb.Length; i++)
            {
                if (sb[start + i] == '\n') continue;
                bool edge = quote >= 0 && (i == 0 || i == length - 1);
                sb[start + i] = edge ? (char)quote : ' ';
            }
        }
    }

    public sealed class AddonReport
    {
        public string Name, Folder, Version, Title;
        public int Files, Lines;
        public readonly List<Finding> Findings = new List<Finding>();
        public readonly List<string> Notes = new List<string>();
        public readonly SortedDictionary<string, int> Counts = new SortedDictionary<string, int>(StringComparer.Ordinal);
    }

    public sealed class Manifest
    {
        public string Rel;
        public string[] Lines;
        public byte[][] Bytes;
        public readonly List<KeyValuePair<int, string>> Files = new List<KeyValuePair<int, string>>();
        public readonly Dictionary<string, KeyValuePair<int, string>> Tags = new Dictionary<string, KeyValuePair<int, string>>(StringComparer.OrdinalIgnoreCase);
        public readonly List<KeyValuePair<int, string>> Depends = new List<KeyValuePair<int, string>>();
        public readonly List<KeyValuePair<int, string>> Optional = new List<KeyValuePair<int, string>>();

        public string Tag(string key)
        {
            KeyValuePair<int, string> v;
            return Tags.TryGetValue(key, out v) ? v.Value : null;
        }

        // The manifest of an addon folder: "<folder>.addon" first, else "<folder>.txt".
        public static string Find(string dir)
        {
            string name = Path.GetFileName(dir.TrimEnd('/', '\\'));
            foreach (string ext in new[] { ".addon", ".txt" })
            {
                foreach (string f in Directory.GetFiles(dir))
                {
                    if (string.Equals(Path.GetFileName(f), name + ext, StringComparison.OrdinalIgnoreCase)) return f;
                }
            }
            return null;
        }

        public static Manifest Read(string path)
        {
            var m = new Manifest { Rel = Path.GetFileName(path) };
            byte[] all = File.ReadAllBytes(path);
            var parts = new List<byte[]>();
            int start = 0;
            for (int i = 0; i <= all.Length; i++)
            {
                if (i < all.Length && all[i] != (byte)'\n') continue;
                int end = i;
                if (end > start && all[end - 1] == (byte)'\r') end--;
                var b = new byte[end - start];
                Array.Copy(all, start, b, 0, end - start);
                parts.Add(b);
                start = i + 1;
            }
            if (parts.Count > 0 && parts[parts.Count - 1].Length == 0 && all.Length > 0 && all[all.Length - 1] == (byte)'\n') parts.RemoveAt(parts.Count - 1);
            m.Bytes = parts.ToArray();
            m.Lines = new string[parts.Count];
            var utf8 = new UTF8Encoding(false, false);
            for (int i = 0; i < parts.Count; i++)
            {
                byte[] b = parts[i];
                int skip = i == 0 && b.Length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF ? 3 : 0;
                string line = utf8.GetString(b, skip, b.Length - skip);
                m.Lines[i] = line;
                string trimmed = line.Trim();
                if (trimmed.StartsWith("##"))
                {
                    string body = trimmed.Substring(2).Trim();
                    int colon = body.IndexOf(':');
                    if (colon <= 0) continue;
                    string key = body.Substring(0, colon).Trim(), value = body.Substring(colon + 1).Trim();
                    if (!m.Tags.ContainsKey(key)) m.Tags[key] = new KeyValuePair<int, string>(i + 1, value);
                    var into = key.Equals("DependsOn", StringComparison.OrdinalIgnoreCase) ? m.Depends
                        : key.Equals("OptionalDependsOn", StringComparison.OrdinalIgnoreCase) ? m.Optional : null;
                    if (into == null) continue;
                    foreach (string dep in value.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries)) into.Add(new KeyValuePair<int, string>(i + 1, dep));
                    continue;
                }
                if (trimmed.Length == 0 || trimmed[0] == '#' || trimmed[0] == ';') continue;
                m.Files.Add(new KeyValuePair<int, string>(i + 1, trimmed.Replace('\\', '/')));
            }
            return m;
        }
    }

    public sealed class Addon
    {
        public string Name, Dir;
        public Manifest Manifest;
        public readonly List<LuaFile> Lua = new List<LuaFile>();
        public readonly List<string> Xml = new List<string>();
        public readonly List<string> Files = new List<string>();
        public readonly List<string> Hidden = new List<string>();
        public readonly List<string> Nested = new List<string>();
        public readonly Dictionary<string, string> ByLower = new Dictionary<string, string>(StringComparer.Ordinal);
        public readonly List<Regex> LanguagePatterns = new List<Regex>();
        public readonly List<string> LanguageDirs = new List<string>();
        public string Stem;

        public static Addon Open(string dir)
        {
            var a = new Addon { Dir = dir.TrimEnd('/', '\\'), Name = Path.GetFileName(dir.TrimEnd('/', '\\')) };
            string mp = Manifest.Find(a.Dir);
            if (mp != null) a.Manifest = Manifest.Read(mp);
            a.Stem = Regex.Match(a.Name, @"^[A-Za-z_][A-Za-z0-9_]*").Value;
            a.Walk(a.Dir, "");
            if (a.Manifest != null)
            {
                foreach (var f in a.Manifest.Files)
                {
                    int at = f.Value.IndexOf("$(language)", StringComparison.OrdinalIgnoreCase);
                    if (at < 0) continue;
                    string pattern = "^" + Regex.Escape(f.Value.Substring(0, at)) + "([A-Za-z]{2,5})" + Regex.Escape(f.Value.Substring(at + 11)) + "$";
                    a.LanguagePatterns.Add(new Regex(pattern, RegexOptions.IgnoreCase));
                    int slash = f.Value.LastIndexOf('/', at < 0 ? 0 : at);
                    a.LanguageDirs.Add(slash < 0 ? "" : f.Value.Substring(0, slash + 1).ToLowerInvariant());
                }
            }
            return a;
        }

        static string[] Sorted(string[] paths)
        {
            Array.Sort(paths, StringComparer.OrdinalIgnoreCase);
            return paths;
        }

        void Walk(string dir, string rel)
        {
            foreach (string f in Sorted(Directory.GetFiles(dir)))
            {
                string name = Path.GetFileName(f), r = rel + name;
                if (name.StartsWith(".")) { Hidden.Add(r); continue; }
                Files.Add(r);
                ByLower[r.ToLowerInvariant()] = r;
            }
            foreach (string d in Sorted(Directory.GetDirectories(dir)))
            {
                string name = Path.GetFileName(d), r = rel + name + "/";
                if (name.StartsWith(".")) { Hidden.Add(r); continue; }
                if (Manifest.Find(d) != null) { Nested.Add(r); continue; }
                Walk(d, r);
            }
        }

        public bool IsLanguageFile(string rel)
        {
            foreach (Regex rx in LanguagePatterns) if (rx.IsMatch(rel)) return true;
            return false;
        }

        // Language data and library code are read, but not judged for style.
        public bool InLanguageFolder(string rel)
        {
            string low = rel.ToLowerInvariant();
            if (low.StartsWith("lang/") || low.Contains("/lang/")) return true;
            if (IsLanguageFile(rel)) return true;
            foreach (string d in LanguageDirs) if (d.Length > 0 && low.StartsWith(d) && low.IndexOf('/', d.Length) < 0) return true;
            return false;
        }

        public static bool InLibraryFolder(string rel)
        {
            foreach (string part in rel.ToLowerInvariant().Split('/'))
            {
                if (part == "libs" || part == "lib" || part == "libraries") return true;
            }
            return false;
        }
    }

    // Runs the checks on one addon folder.
    public sealed class Checker
    {
        public readonly Catalog Rules;
        public readonly GameData Game;
        public string Luac;
        public readonly Dictionary<string, Words> DependencyNames = new Dictionary<string, Words>(StringComparer.OrdinalIgnoreCase);
        readonly Dictionary<string, bool> dependencyFound = new Dictionary<string, bool>(StringComparer.OrdinalIgnoreCase);

        static readonly Words LuaNames = Parser.MakeWords(
            "assert collectgarbage error getfenv setfenv getmetatable ipairs loadstring math next os pairs pcall print " +
            "rawequal rawget rawset select setmetatable string table tonumber tostring type unpack _G debug xpcall _VERSION " +
            "coroutine gcinfo newproxy load loadfile dofile require module arg");

        Addon addon;
        AddonReport report;
        Words defined, tested;
        List<KeyValuePair<string, Regex>> svTables;

        public Checker(Catalog rules, GameData game)
        {
            Rules = rules;
            Game = game;
        }

        public AddonReport Check(string dir)
        {
            addon = Addon.Open(dir);
            report = new AddonReport { Name = addon.Name, Folder = addon.Dir };
            if (addon.Manifest == null)
            {
                report.Notes.Add("No manifest (" + addon.Name + ".txt or .addon) in this folder: it is not an addon.");
                return report;
            }
            report.Version = addon.Manifest.Tag("Version") ?? addon.Manifest.Tag("AddOnVersion") ?? "";
            report.Title = addon.Manifest.Tag("Title") ?? addon.Name;
            foreach (string rel in addon.Files)
            {
                if (!rel.EndsWith(".lua", StringComparison.OrdinalIgnoreCase)) continue;
                LuaFile f = LuaFile.Read(Path.Combine(addon.Dir, rel), rel);
                f.Language = addon.InLanguageFolder(rel);
                f.Library = Addon.InLibraryFolder(rel);
                f.Locals = FileLocals(f);
                addon.Lua.Add(f);
                report.Lines += f.Lines.Length;
            }
            foreach (string rel in addon.Files) if (rel.EndsWith(".xml", StringComparison.OrdinalIgnoreCase)) addon.Xml.Add(rel);
            report.Files = addon.Files.Count;
            foreach (string n in addon.Nested) report.Notes.Add("Skipped " + n + ": it has its own manifest, so it is an addon of its own.");
            foreach (string h in addon.Hidden) report.Notes.Add("Skipped " + h + ": hidden (its name starts with a dot).");

            Syntax();
            defined = Definitions(addon);
            foreach (var dep in addon.Manifest.Depends) defined.AddAll(Dependency(dep.Value));
            foreach (var dep in addon.Manifest.Optional) defined.AddAll(Dependency(dep.Value));
            tested = new Words();
            svTables = new List<KeyValuePair<string, Regex>>();
            foreach (string sv in SavedNames())
            {
                string e = Regex.Escape(sv);
                svTables.Add(new KeyValuePair<string, Regex>(sv, new Regex(@"^\s*" + e + @"\s*=\s*" + e + @"\s+or\s*\{")));
            }

            ManifestRules();
            StrayFiles();
            Languages_();
            foreach (LuaFile f in addon.Lua)
            {
                bool own = !f.Library;
                if (own) FileRules(f);
                if (own && !f.Language) CleanCode(f);
                PatternRules(f);
            }
            GlobalRules();
            EventFilters();
            ManifestPatterns();
            Finish();
            return report;
        }

        void Add(string rule, string file, int line, string code, params string[] args)
        {
            RuleInfo r = Rules.Get(rule);
            if (r == null || !r.On) return;
            code = code ?? "";
            code = code.Trim();
            if (code.Length > 160) code = code.Substring(0, 157) + "...";
            report.Findings.Add(new Finding { Rule = rule, Level = r.Level, File = file, Line = line, Args = args, Code = code });
        }

        string LineOf(LuaFile f, int line)
        {
            return line >= 1 && line <= f.Lines.Length ? f.Lines[line - 1] : "";
        }

        // ---- Lua syntax
        void Syntax()
        {
            var luacSays = new Dictionary<string, string>(StringComparer.Ordinal);
            bool luacRan = false;
            if (!string.IsNullOrEmpty(Luac) && Rules.On("lua-syntax"))
            {
                luacRan = true;
                foreach (LuaFile f in addon.Lua)
                {
                    string message = RunLuac(Path.Combine(addon.Dir, f.Rel));
                    if (message != null) luacSays[f.Rel] = message;
                }
            }
            foreach (LuaFile f in addon.Lua)
            {
                if (f.Bom)
                {
                    Add("lua-syntax", f.Rel, 1, LineOf(f, 1), "the file starts with a byte order mark (BOM); save it as UTF-8 without one");
                    continue;
                }
                string luac;
                if (luacRan && luacSays.TryGetValue(f.Rel, out luac))
                {
                    int line = 0;
                    var m = Regex.Match(luac, @":(\d+): (.*)$");
                    if (m.Success) { line = int.Parse(m.Groups[1].Value, CultureInfo.InvariantCulture); luac = m.Groups[2].Value; }
                    Add("lua-syntax", f.Rel, line, LineOf(f, line), luac);
                    continue;
                }
                if (f.Error == null) continue;
                if (luacRan)
                {
                    report.Notes.Add("Could not follow " + f.Rel + " (" + f.Error + " at line " + f.ErrorLine + "), though the Lua compiler reads it: global name checks skip this file.");
                    continue;
                }
                Add("lua-syntax", f.Rel, f.ErrorLine, LineOf(f, f.ErrorLine), f.Error);
            }
        }

        string RunLuac(string file)
        {
            try
            {
                var info = new ProcessStartInfo(Luac, "-p \"" + file + "\"")
                {
                    UseShellExecute = false,
                    RedirectStandardError = true,
                    RedirectStandardOutput = true,
                    CreateNoWindow = true,
                    WorkingDirectory = Path.GetTempPath()
                };
                using (Process pr = Process.Start(info))
                {
                    string err = pr.StandardError.ReadToEnd();
                    pr.StandardOutput.ReadToEnd();
                    pr.WaitForExit();
                    if (pr.ExitCode == 0) return null;
                    string first = err.Split('\n')[0].Trim();
                    return first.Length > 0 ? first : "the Lua compiler stopped with code " + pr.ExitCode;
                }
            }
            catch (Exception e)
            {
                report.Notes.Add("The Lua compiler could not run (" + e.Message + "): syntax was checked by the helper itself.");
                Luac = null;
                return null;
            }
        }

        // ---- names an addon makes
        static readonly Regex Made = new Regex(@"(?:ZO_CreateStringId|SafeAddString|CreateTopLevelWindow|CreateControl|CreateControlFromVirtual)\(\s*""?([A-Za-z_]\w*)", RegexOptions.Compiled);
        static readonly Regex XmlName = new Regex(@"\bname=""([A-Za-z_]\w*)""", RegexOptions.Compiled);
        static readonly Regex GlobalIndex = new Regex(@"_G\[\s*""([A-Za-z_]\w*)""\s*\]", RegexOptions.Compiled);
        static readonly Regex GlobalField = new Regex(@"\b_G\.([A-Za-z_]\w*)\s*=[^=]", RegexOptions.Compiled);

        static Words Definitions(Addon a)
        {
            var w = new Words();
            foreach (LuaFile f in a.Lua)
            {
                if (f.Parse != null) foreach (Ref r in f.Parse.Refs) if (r.Write) w.Add(r.Name);
                foreach (Match m in Made.Matches(f.Text)) w.Add(m.Groups[1].Value);
                foreach (Match m in GlobalIndex.Matches(f.Text)) w.Add(m.Groups[1].Value);
                foreach (Match m in GlobalField.Matches(f.Text)) w.Add(m.Groups[1].Value);
            }
            foreach (string x in a.Xml)
            {
                string text = File.ReadAllText(Path.Combine(a.Dir, x), Encoding.UTF8);
                foreach (Match m in XmlName.Matches(text)) w.Add(m.Groups[1].Value);
            }
            if (a.Manifest != null)
            {
                string sv = a.Manifest.Tag("SavedVariables");
                if (sv != null) foreach (string s in sv.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries)) w.Add(s);
            }
            return w;
        }

        Words Dependency(string entry)
        {
            string name = Regex.Replace(entry, @">=.*$", "");
            Words w;
            if (DependencyNames.TryGetValue(name, out w)) return w;
            w = new Words();
            DependencyNames[name] = w;
            dependencyFound[name] = false;
            string parent = Path.GetDirectoryName(addon.Dir);
            if (string.IsNullOrEmpty(parent) || !Directory.Exists(parent)) return w;
            foreach (string d in Directory.GetDirectories(parent))
            {
                if (!string.Equals(Path.GetFileName(d), name, StringComparison.OrdinalIgnoreCase)) continue;
                dependencyFound[name] = true;
                Addon lib = Addon.Open(d);
                foreach (string rel in lib.Files)
                {
                    if (!rel.EndsWith(".lua", StringComparison.OrdinalIgnoreCase)) continue;
                    lib.Lua.Add(LuaFile.Read(Path.Combine(lib.Dir, rel), rel));
                }
                foreach (string rel in lib.Files) if (rel.EndsWith(".xml", StringComparison.OrdinalIgnoreCase)) lib.Xml.Add(rel);
                w.AddAll(Definitions(lib));
                foreach (string nested in lib.Nested) w.AddAll(Definitions(Open(Path.Combine(lib.Dir, nested))));
                break;
            }
            return w;
        }

        static Addon Open(string dir)
        {
            Addon a = Addon.Open(dir);
            foreach (string rel in a.Files)
            {
                if (rel.EndsWith(".lua", StringComparison.OrdinalIgnoreCase)) a.Lua.Add(LuaFile.Read(Path.Combine(a.Dir, rel), rel));
                else if (rel.EndsWith(".xml", StringComparison.OrdinalIgnoreCase)) a.Xml.Add(rel);
            }
            return a;
        }

        // ---- manifest
        static readonly Regex Whole = new Regex(@"^\d+$");

        void ManifestRules()
        {
            Manifest m = addon.Manifest;
            string mf = m.Rel;
            for (int i = 0; i < m.Lines.Length; i++)
            {
                string line = m.Lines[i];
                if (m.Bytes[i].Length > 301) Add("manifest-line-long", mf, i + 1, line, m.Bytes[i].Length.ToString(CultureInfo.InvariantCulture));
            }
            KeyValuePair<int, string> api;
            if (!m.Tags.TryGetValue("APIVersion", out api)) Add("manifest-game-version", mf, 0, "(line missing)", Game.Api.ToString(CultureInfo.InvariantCulture));
            else if (Game.Api > 0)
            {
                bool ok = false;
                foreach (string n in api.Value.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    int v;
                    if (int.TryParse(n, out v) && v >= Game.Api) ok = true;
                }
                if (!ok) Add("manifest-game-version", mf, api.Key, m.Lines[api.Key - 1], Game.Api.ToString(CultureInfo.InvariantCulture));
            }
            KeyValuePair<int, string> ver;
            if (!m.Tags.TryGetValue("AddOnVersion", out ver)) Add("manifest-addon-version", mf, 0, "(line missing)");
            else if (!Whole.IsMatch(ver.Value)) Add("manifest-addon-version", mf, ver.Key, m.Lines[ver.Key - 1]);
            var optionalLines = new Dictionary<int, List<string>>();
            foreach (var dep in m.Optional)
            {
                if (dep.Value.IndexOf(">=", StringComparison.Ordinal) < 0) continue;
                if (!optionalLines.ContainsKey(dep.Key)) optionalLines[dep.Key] = new List<string>();
                optionalLines[dep.Key].Add(dep.Value);
            }
            foreach (var kv in optionalLines) Add("manifest-optional-version", mf, kv.Key, m.Lines[kv.Key - 1], string.Join(", ", kv.Value.ToArray()));
            foreach (var f in m.Files)
            {
                string path = Regex.Replace(f.Value, @"\$\(language\)", "en", RegexOptions.IgnoreCase);
                if (path.Contains("$(")) continue;
                if (!addon.ByLower.ContainsKey(path.ToLowerInvariant()) && !NestedHas(path)) Add("manifest-file-missing", mf, f.Key, m.Lines[f.Key - 1], f.Value);
            }
            var listed = new Dictionary<string, bool>(StringComparer.Ordinal);
            foreach (var f in m.Files) listed[f.Value.ToLowerInvariant()] = true;
            foreach (string rel in addon.Files)
            {
                string low = rel.ToLowerInvariant();
                if (!low.EndsWith(".lua") && !low.EndsWith(".xml")) continue;
                if (listed.ContainsKey(low) || addon.IsLanguageFile(rel)) continue;
                Add("manifest-file-unlisted", mf, 0, rel, rel);
            }
            string parent = Path.GetDirectoryName(addon.Dir);
            foreach (var dep in m.Depends)
            {
                var mm = Regex.Match(dep.Value, @"^([^>]+)>=(\d+)$");
                if (!mm.Success)
                {
                    if (dep.Value.IndexOf(">=", StringComparison.Ordinal) < 0) Add("library-min-version", mf, dep.Key, m.Lines[dep.Key - 1], dep.Value);
                    continue;
                }
                if (string.IsNullOrEmpty(parent)) continue;
                long want = long.Parse(mm.Groups[2].Value, CultureInfo.InvariantCulture);
                long have = InstalledVersion(parent, mm.Groups[1].Value);
                if (have > want) Add("library-min-old", mf, dep.Key, m.Lines[dep.Key - 1], mm.Groups[1].Value, want.ToString(CultureInfo.InvariantCulture), have.ToString(CultureInfo.InvariantCulture));
            }
        }

        bool NestedHas(string path)
        {
            string low = path.ToLowerInvariant();
            foreach (string n in addon.Nested) if (low.StartsWith(n.ToLowerInvariant())) return File.Exists(Path.Combine(addon.Dir, path));
            return false;
        }

        static long InstalledVersion(string parent, string name)
        {
            if (!Directory.Exists(parent)) return 0;
            foreach (string d in Directory.GetDirectories(parent))
            {
                if (!string.Equals(Path.GetFileName(d), name, StringComparison.OrdinalIgnoreCase)) continue;
                string mp = Manifest.Find(d);
                if (mp == null) return 0;
                string v = Manifest.Read(mp).Tag("AddOnVersion");
                long n;
                return v != null && long.TryParse(v, out n) ? n : 0;
            }
            return 0;
        }

        // ---- stray files and pictures
        static readonly string[] AddonKinds = { ".lua", ".xml", ".dds", ".ttf", ".otf", ".slug" };
        static readonly string[] DocKinds = { ".md", ".txt", ".markdown" };

        void StrayFiles()
        {
            var stray = new List<string>();
            var docs = new List<string>();
            foreach (string rel in addon.Files)
            {
                string low = rel.ToLowerInvariant(), name = Path.GetFileName(low);
                if (rel == addon.Manifest.Rel) continue;
                bool kind = false;
                foreach (string k in AddonKinds) if (low.EndsWith(k)) kind = true;
                if (kind)
                {
                    if (low.EndsWith(".dds")) Picture(rel);
                    continue;
                }
                bool doc = name.StartsWith("license") || name.StartsWith("readme") || name.StartsWith("changelog");
                foreach (string k in DocKinds) if (low.EndsWith(k)) doc = true;
                if (doc) docs.Add(rel); else stray.Add(rel);
            }
            if (docs.Count > 0) report.Notes.Add("Docs in the folder (fine to ship): " + string.Join(", ", docs.ToArray()) + ".");
            if (stray.Count == 0) return;
            string list = string.Join(", ", stray.ToArray());
            if (list.Length > 300) list = list.Substring(0, 297) + "...";
            Add("stray-file", "(folder)", 0, list, list);
        }

        void Picture(string rel)
        {
            byte[] head = new byte[128];
            int got;
            using (var s = File.OpenRead(Path.Combine(addon.Dir, rel))) got = s.Read(head, 0, 128);
            if (got < 128 || head[0] != (byte)'D' || head[1] != (byte)'D' || head[2] != (byte)'S' || head[3] != (byte)' ')
            {
                Add("picture-uncompressed", rel, 0, "(not a DDS file)");
                return;
            }
            uint flags = BitConverter.ToUInt32(head, 80);
            string four = Encoding.ASCII.GetString(head, 84, 4);
            bool packed = (flags & 0x4) != 0 && Array.IndexOf(new[] { "DXT1", "DXT3", "DXT5", "ATI1", "ATI2", "BC4U", "BC5U", "DX10" }, four) >= 0;
            if (!packed) Add("picture-uncompressed", rel, 0, "(no DXT compression)");
        }

        // ---- languages
        static readonly Regex StringIdCall = new Regex(@"^(?:ZO_CreateStringId|SafeAddString)$");
        static readonly Regex IdShape = new Regex(@"^[A-Z][A-Z0-9_]*$");

        void Languages_()
        {
            if (!Rules.On("language-key-missing") || addon.LanguagePatterns.Count == 0) return;
            var english = new Words();
            var files = new Dictionary<string, LuaFile>(StringComparer.OrdinalIgnoreCase);
            foreach (LuaFile f in addon.Lua) files[f.Rel] = f;
            var listed = new Dictionary<string, bool>(StringComparer.OrdinalIgnoreCase);
            foreach (var mf in addon.Manifest.Files) listed[mf.Value] = true;
            foreach (LuaFile f in addon.Lua)
            {
                string lang = LanguageOf(f.Rel);
                bool sameFolder = false;
                foreach (string d in addon.LanguageDirs)
                {
                    if (f.Rel.ToLowerInvariant().StartsWith(d) && f.Rel.IndexOf('/', d.Length) < 0) sameFolder = true;
                }
                if (lang == "en" || (lang == null && sameFolder && listed.ContainsKey(f.Rel))) english.AddAll(TextIds(f));
            }
            if (english.Count == 0) return;
            RuleInfo rule = Rules.Get("language-key-missing");
            var required = rule.Strings("require");
            var seen = new Dictionary<string, bool>(StringComparer.OrdinalIgnoreCase);
            foreach (LuaFile f in addon.Lua)
            {
                string lang = LanguageOf(f.Rel);
                if (lang == null || lang == "en") continue;
                seen[lang] = true;
                Words has = TextIds(f);
                var missing = new List<string>();
                foreach (string id in english.All) if (!has.Has(id)) missing.Add(id);
                if (missing.Count == 0) continue;
                missing.Sort(StringComparer.Ordinal);
                Add("language-key-missing", f.Rel, 0, "", missing.Count.ToString(CultureInfo.InvariantCulture), f.Rel, Few(missing));
            }
            foreach (string lang in required)
            {
                if (seen.ContainsKey(lang)) continue;
                string pattern = null;
                foreach (var mf in addon.Manifest.Files)
                {
                    if (mf.Value.IndexOf("$(language)", StringComparison.OrdinalIgnoreCase) >= 0) { pattern = mf.Value; break; }
                }
                if (pattern == null) continue;
                string rel = Regex.Replace(pattern, @"\$\(language\)", lang, RegexOptions.IgnoreCase);
                var all = new List<string>(english.All);
                all.Sort(StringComparer.Ordinal);
                Add("language-key-missing", rel, 0, "(file missing)", all.Count.ToString(CultureInfo.InvariantCulture), rel, Few(all));
            }
        }

        static string Few(List<string> ids)
        {
            int show = Math.Min(5, ids.Count);
            string s = string.Join(", ", ids.GetRange(0, show).ToArray());
            return ids.Count > show ? s + ", ..." : s;
        }

        string LanguageOf(string rel)
        {
            foreach (Regex rx in addon.LanguagePatterns)
            {
                Match m = rx.Match(rel);
                if (m.Success) return m.Groups[1].Value.ToLowerInvariant();
            }
            return null;
        }

        static Words TextIds(LuaFile f)
        {
            var calls = new Words();
            var fields = new Words();
            List<Tok> c = f.Code;
            for (int i = 0; i + 2 < c.Count; i++)
            {
                Tok k = c[i];
                if (k.Kind == Tok.Name && StringIdCall.IsMatch(k.Text) && c[i + 1].Text == "(")
                {
                    Tok id = c[i + 2];
                    if (id.Kind == Tok.Name && IdShape.IsMatch(id.Text)) calls.Add(id.Text);
                    else if (id.Kind == Tok.Str && id.Text.Length > 2 && id.Text[0] != '[') calls.Add(id.Text.Substring(1, id.Text.Length - 2));
                }
                if (k.Kind == Tok.Name && !Parser.IsKeyword(k.Text) && c[i + 1].Kind == Tok.Op && c[i + 1].Text == "=" && i > 0
                    && (c[i - 1].Text == "{" || c[i - 1].Text == "," || c[i - 1].Text == ";"))
                    fields.Add(k.Text);
                if (k.Text == "[" && c[i + 1].Kind == Tok.Str && i + 3 < c.Count && c[i + 2].Text == "]" && c[i + 3].Text == "=")
                {
                    string s = c[i + 1].Text;
                    if (s.Length > 2 && s[0] != '[') fields.Add(s.Substring(1, s.Length - 2));
                }
            }
            return calls.Count > 0 ? calls : fields;
        }

        // ---- per-file rules (ported from the build scripts this helper replaces)
        static readonly string NameX = @"([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)";
        static readonly Regex Cond = new Regex(@"(?:\bif|\belseif|\bwhile)\s+(?:not\s+)?" + NameX + @"\s*(?=\bthen\b|\band\b|\bor\b|\bdo\b)", RegexOptions.Compiled);
        static readonly Regex AndTest = new Regex(@"\b(?:and|or)\s+(?:not\s+)?" + NameX + @"\s*(?=\bthen\b|\band\b|\bdo\b)", RegexOptions.Compiled);
        static readonly Regex Guard = new Regex(@"(?<![\w.:])([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\s+and\s+not\s+\1[.:]|(?<![\w.:])([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\s+and\s+\2[.:(]", RegexOptions.Compiled);
        static readonly Regex NotTest = new Regex(@"\bnot\s+" + NameX + @"\s*(?=\bthen\b|\band\b|\bor\b|\bdo\b|\)|$)", RegexOptions.Compiled);
        static readonly Regex NilCompare = new Regex(NameX + @"\s*[~=]=\s*nil\b", RegexOptions.Compiled);
        static readonly Regex TypeCheck = new Regex(@"\btype\(\s*" + NameX + @"\s*\)\s*[~=]=", RegexOptions.Compiled);
        static readonly Regex OrValue = new Regex(@"^\s*or\s+(?!(?:not|and|or|function|nil|true|false)\b)(-?[A-Za-z_][\w.]*)(?![\w.:(\[])", RegexOptions.Compiled);
        static readonly Regex OrDefault = new Regex(@"^\s*or\s+(-?\d[\w.]*|""[^""]*""|'[^']*'|\{\s*\}|nil|false)(?![\w.:(\[])", RegexOptions.Compiled);
        static readonly Regex CapitalCall = new Regex(@"(?<![\w.:])([A-Z][A-Za-z0-9_]*)\s*\(", RegexOptions.Compiled);
        static readonly Regex Compared = new Regex(@"(?:[=~<>]=|[<>])\s*$", RegexOptions.Compiled);
        static readonly Regex FieldFunction = new Regex(@"^\s+([A-Z]\w*)\s*=\s*function\s*\(", RegexOptions.Compiled);
        static readonly Regex EndsWithEnd = new Regex(@"\bend\b\s*,?\s*$", RegexOptions.Compiled);
        static readonly Regex SavedVars = new Regex(@"ZO_SavedVars\s*:\s*(New\w+)\s*\(", RegexOptions.Compiled);
        static readonly Regex LocalNames1 = new Regex(@"\blocal\s+(?:function\s+)?([A-Za-z_]\w*)", RegexOptions.Compiled);
        static readonly Regex LocalNames2 = new Regex(@"\blocal\s+([A-Za-z_][\w\s,]*)=", RegexOptions.Compiled);
        static readonly Regex Params = new Regex(@"function\s*[\w.:]*\s*\(([^)]*)\)", RegexOptions.Compiled);
        static readonly Regex ForNames = new Regex(@"\bfor\s+([\w\s,]+?)\s+(?:in|=)", RegexOptions.Compiled);

        static Words FileLocals(LuaFile f)
        {
            string clean = string.Join("\n", f.Clean);
            var w = new Words();
            foreach (Match m in LocalNames1.Matches(clean)) w.Add(m.Groups[1].Value);
            foreach (Match m in LocalNames2.Matches(clean)) AddSplit(w, m.Groups[1].Value);
            foreach (Match m in Params.Matches(clean)) AddSplit(w, m.Groups[1].Value);
            foreach (Match m in ForNames.Matches(clean)) AddSplit(w, m.Groups[1].Value);
            return w;
        }

        static void AddSplit(Words w, string list)
        {
            foreach (string x in list.Split(','))
            {
                string s = x.Trim();
                if (s.Length > 0 && s != "...") w.Add(s);
            }
        }

        static bool IsUpper(string s)
        {
            bool letter = false;
            foreach (char c in s)
            {
                if (char.IsLower(c)) return false;
                if (char.IsUpper(c)) letter = true;
            }
            return letter;
        }

        static int MatchParen(string s, int i)
        {
            int d = 0;
            for (int j = i; j < s.Length; j++)
            {
                if (s[j] == '(') d++;
                else if (s[j] == ')')
                {
                    d--;
                    if (d == 0) return j;
                }
            }
            return -1;
        }

        void FileRules(LuaFile f)
        {
            Words gameGlobals = Game.Names;
            for (int n = 1; n <= f.Clean.Length; n++)
            {
                string line = f.Clean[n - 1], raw = f.Lines[n - 1];
                foreach (Match m in CapitalCall.Matches(line))
                {
                    string fn = m.Groups[1].Value;
                    if (!Game.Returns.Has(fn) || f.Locals.Has(fn) || defined.Has(fn)) continue;
                    int close = MatchParen(line, m.Index + m.Length - 1);
                    if (close < 0) continue;
                    string after = line.Substring(close + 1);
                    Match om = OrDefault.Match(after);
                    if (!om.Success) om = OrValue.Match(after);
                    if (!om.Success) continue;
                    if (Compared.IsMatch(line.Substring(0, m.Index))) continue;
                    int at = close + 1 + om.Groups[1].Index;
                    string shown = at + om.Groups[1].Length <= raw.Length ? raw.Substring(at, om.Groups[1].Length) : om.Groups[1].Value;
                    Add("or-after-call", f.Rel, n, raw, fn, shown);
                }
                var found = new SortedDictionary<string, bool>(StringComparer.Ordinal);
                foreach (Regex rx in new[] { Cond, AndTest, NotTest, NilCompare, TypeCheck, Guard })
                {
                    foreach (Match m in rx.Matches(line))
                    {
                        for (int g = 1; g < m.Groups.Count; g++)
                        {
                            if (!m.Groups[g].Success || m.Groups[g].Length == 0) continue;
                            found[m.Groups[g].Value] = true;
                            break;
                        }
                    }
                }
                foreach (string expr in found.Keys)
                {
                    string[] parts = expr.Split('.');
                    tested.Add(parts[0]);
                    if (f.Locals.Has(parts[0]) || parts[0] == "self" || parts[0] == "nil" || parts[0] == "true" || parts[0] == "false") continue;
                    if (!gameGlobals.Has(parts[0]) || defined.Has(parts[0])) continue;
                    if (parts.Length >= 2 && !Game.Methods.Has(parts[parts.Length - 1]) && !IsUpper(parts[parts.Length - 1])) continue;
                    Add("existence-test", f.Rel, n, raw, expr);
                }
                Match fm = FieldFunction.Match(line);
                if (fm.Success && !EndsWithEnd.IsMatch(line)) Add("global-field-function", f.Rel, n, raw, fm.Groups[1].Value);
                foreach (Match m in SavedVars.Matches(line))
                {
                    string call = CallText(f, n, m.Index + m.Length - 1);
                    if (call.IndexOf("GetWorldName", StringComparison.Ordinal) < 0 || raw.IndexOf("$AllAccounts", StringComparison.Ordinal) >= 0)
                        Add("saved-data-servers", f.Rel, n, raw, "ZO_SavedVars:" + m.Groups[1].Value);
                }
                foreach (var sv in svTables)
                {
                    if (sv.Value.IsMatch(line)) Add("saved-data-servers", f.Rel, n, raw, sv.Key);
                }
            }
            FileLevel(f);
            Combat(f);
            EveryFrame(f);
        }

        // The text of a call from its "(" to the matching ")", over several lines if needed.
        string CallText(LuaFile f, int line, int col)
        {
            var sb = new StringBuilder();
            int depth = 0;
            for (int n = line; n <= f.Clean.Length && n < line + 40; n++)
            {
                string s = f.Clean[n - 1];
                for (int i = n == line ? col : 0; i < s.Length; i++)
                {
                    char c = s[i];
                    sb.Append(c);
                    if (c == '(') depth++;
                    else if (c == ')' && --depth == 0) return sb.ToString();
                }
                sb.Append('\n');
            }
            return sb.ToString();
        }

        List<string> SavedNames()
        {
            var list = new List<string>();
            string sv = addon.Manifest.Tag("SavedVariables");
            if (sv != null) list.AddRange(sv.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries));
            return list;
        }

        // RegisterForEvent and SLASH_COMMANDS outside any function.
        void FileLevel(LuaFile f)
        {
            if (f.Parse == null) return;
            List<Tok> c = f.Code;
            for (int i = 0; i + 1 < c.Count; i++)
            {
                Tok k = c[i];
                if (k.Kind != Tok.Name || f.Parse.FuncDepth[i] != 0) continue;
                if (k.Text == "RegisterForEvent" && c[i + 1].Text == "(" && f.Lines[k.Line - 1].IndexOf("EVENT_ADD_ON_LOADED", StringComparison.Ordinal) < 0)
                    Add("event-file-level", f.Rel, k.Line, f.Lines[k.Line - 1]);
                if (k.Text == "SLASH_COMMANDS" && c[i + 1].Text == "[")
                {
                    int close = Closing(c, i + 1, "[", "]");
                    if (close > 0 && close + 1 < c.Count && c[close + 1].Kind == Tok.Op && c[close + 1].Text == "=")
                        Add("slash-file-level", f.Rel, k.Line, f.Lines[k.Line - 1]);
                }
            }
        }

        static int Closing(List<Tok> c, int open, string a, string b)
        {
            int depth = 0;
            for (int j = open; j < c.Count; j++)
            {
                if (c[j].Kind != Tok.Op) continue;
                if (c[j].Text == a) depth++;
                else if (c[j].Text == b && --depth == 0) return j;
            }
            return -1;
        }

        static readonly Regex Register = new Regex(@"RegisterForEvent\s*\(\s*([^,]+?)\s*,\s*(EVENT_COMBAT_EVENT|EVENT_EFFECT_CHANGED)\s*,\s*([A-Za-z_][\w.]*)\s*\)", RegexOptions.Compiled);
        static readonly Regex Identifier = new Regex(@"^[A-Za-z_]\w*$", RegexOptions.Compiled);

        // A combat or effect callback that sorts events in Lua although the game could filter them.
        void Combat(LuaFile f)
        {
            string[] lines = f.Clean;
            for (int i = 0; i < lines.Length; i++)
            {
                Match m = Register.Match(lines[i]);
                if (!m.Success) continue;
                string handle = f.Lines[i].Substring(m.Groups[1].Index, m.Groups[1].Length);
                string ev = m.Groups[2].Value, cb = m.Groups[3].Value;
                var filt = new StringBuilder();
                for (int k = i; k < Math.Min(i + 6, lines.Length); k++)
                {
                    if (lines[k].IndexOf("AddFilterForEvent", StringComparison.Ordinal) < 0 || f.Lines[k].IndexOf(handle, StringComparison.Ordinal) < 0) continue;
                    string block = lines[k];
                    int kk = k;
                    while (Count(block, '(') > Count(block, ')') && kk + 1 < lines.Length) block += lines[++kk];
                    filt.Append(block);
                }
                List<string> pars;
                string body = FunctionBody(lines, cb, out pars);
                if (pars == null) continue;
                if (ev == "EVENT_COMBAT_EVENT")
                {
                    if (filt.ToString().Contains("REGISTER_FILTER_COMBAT_RESULT") || pars.Count < 2) continue;
                    string r = pars[1];
                    if (r == "_" || r == "" || !Identifier.IsMatch(r)) continue;
                    if (Regex.IsMatch(body, @"(?<![\w.])" + r + @"\s*[~=]=|\[\s*" + r + @"\s*\]"))
                        Add("combat-result-in-lua", f.Rel, i + 1, f.Lines[i], cb, r);
                }
                else
                {
                    if (filt.ToString().Contains("REGISTER_FILTER_UNIT_TAG") || pars.Count < 5) continue;
                    string tg = pars[4];
                    if (tg == "_" || tg == "" || !Identifier.IsMatch(tg)) continue;
                    if (Regex.IsMatch(body, @"(?<![\w.])" + tg + @"\s*[~=]=|\[\s*" + tg + @"\s*\]|\(\s*" + tg + @"\s*,"))
                        Add("effect-unit-in-lua", f.Rel, i + 1, f.Lines[i], cb, tg);
                }
            }
        }

        static int Count(string s, char c)
        {
            int n = 0;
            foreach (char x in s) if (x == c) n++;
            return n;
        }

        static string FunctionBody(string[] lines, string fname, out List<string> pars)
        {
            pars = null;
            string shortName = fname.Substring(fname.LastIndexOf('.') + 1);
            var rx = new Regex(@"(?:function\s+(?:[\w.:]*[.:])?" + Regex.Escape(shortName) + @"\s*\(|\b" + Regex.Escape(shortName) + @"\s*=\s*function\s*\()");
            for (int i = 0; i < lines.Length; i++)
            {
                Match m = rx.Match(lines[i]);
                if (!m.Success) continue;
                int j = i;
                string sig = lines[i].Substring(m.Index + m.Length);
                while (sig.IndexOf(')') < 0 && j + 1 < lines.Length) sig += lines[++j];
                pars = new List<string>();
                foreach (string x in sig.Split(')')[0].Split(',')) pars.Add(x.Trim());
                int indent = lines[i].Length - lines[i].TrimStart().Length;
                var body = new StringBuilder();
                for (int k = j + 1; k < lines.Length; k++)
                {
                    string l = lines[k];
                    if (Regex.IsMatch(l, @"^\s*end\b") && l.Length - l.TrimStart().Length <= indent) break;
                    body.Append(l).Append('\n');
                }
                return body.ToString();
            }
            return "";
        }

        static readonly Words TimeNames = Parser.MakeWords("GetFrameTimeMilliseconds GetFrameTimeSeconds GetGameTimeMilliseconds GetGameTimeSeconds GetTimeStamp GetSecondsSinceMidnight GetUIMousePosition");

        // An OnUpdate handler written in place that never looks at the time.
        void EveryFrame(LuaFile f)
        {
            List<Tok> c = f.Code;
            for (int i = 0; i + 5 < c.Count; i++)
            {
                if (c[i].Text != "SetHandler" || c[i + 1].Text != "(" || c[i + 2].Kind != Tok.Str) continue;
                string ev = c[i + 2].Text;
                if (ev.Length < 3 || ev.Substring(1, ev.Length - 2) != "OnUpdate" || c[i + 3].Text != "," || c[i + 4].Text != "function") continue;
                int end = FunctionEnd(c, i + 4);
                if (end < 0) continue;
                bool timed = false;
                for (int j = i + 5; j < end; j++)
                {
                    if (TimeNames.Has(c[j].Text)) timed = true;
                    if (c[j].Text == "SetHandler" && j + 4 < end && c[j + 2].Kind == Tok.Str && c[j + 2].Text.Contains("OnUpdate") && c[j + 4].Text == "nil") timed = true;
                }
                if (!timed) Add("every-frame", f.Rel, c[i].Line, f.Lines[c[i].Line - 1]);
            }
        }

        // Index of the "end" that closes the function whose "function" token is at start.
        static int FunctionEnd(List<Tok> c, int start)
        {
            int depth = 0;
            for (int j = start; j < c.Count; j++)
            {
                Tok k = c[j];
                if (k.Kind != Tok.Name) continue;
                switch (k.Text)
                {
                    case "function":
                    case "if":
                    case "do":
                        depth++;
                        break;
                    case "for":
                    case "while":
                        depth++;
                        for (j++; j < c.Count && !(c[j].Kind == Tok.Name && c[j].Text == "do"); j++) { }
                        break;
                    case "repeat":
                        depth++;
                        break;
                    case "end":
                    case "until":
                        if (--depth == 0) return j;
                        break;
                }
            }
            return -1;
        }

        // ---- global names (needs the whole addon: a global made in one file is used in others)
        void GlobalRules()
        {
            int addonApi = 0;
            string api = addon.Manifest.Tag("APIVersion");
            if (api != null)
            {
                foreach (string n in api.Split(new[] { ' ', '\t' }, StringSplitOptions.RemoveEmptyEntries))
                {
                    int v;
                    if (int.TryParse(n, out v) && (addonApi == 0 || v < addonApi)) addonApi = v;
                }
            }
            bool namesOld = Game.Api > 0 && addonApi > Game.Api;
            if (namesOld) report.Notes.Add("The helper's list of game names is for game version " + Game.Api + ", older than this addon's " + addonApi + ": game function names were not checked. Get new rules from the helper's window.");
            if (Game.Names.Count == 0) report.Notes.Add("The list of game names (game-names.txt) is missing: game function names were not checked.");
            var svNames = new Words();
            foreach (string s in SavedNames()) svNames.Add(s);
            var missing = new List<string>();
            var listed = new List<KeyValuePair<int, string>>(addon.Manifest.Depends);
            listed.AddRange(addon.Manifest.Optional);
            foreach (var dep in listed)
            {
                string lib = Regex.Replace(dep.Value, @">=.*$", "");
                bool found;
                if (dependencyFound.TryGetValue(lib, out found) && !found && !missing.Contains(lib)) missing.Add(lib);
            }
            var unknown = new List<string>();
            foreach (LuaFile f in addon.Lua)
            {
                if (f.Parse == null || f.Library) continue;
                var written = new Words();
                var called = new Words();
                foreach (Ref r in f.Parse.Refs)
                {
                    if (r.Write)
                    {
                        if (written.Has(r.Name) || GlobalAllowed(r.Name, svNames)) continue;
                        written.Add(r.Name);
                        Add("global-name", f.Rel, r.Line, f.Lines[r.Line - 1], r.Name, addon.Stem.Length > 0 ? addon.Stem : "MyAddon");
                        continue;
                    }
                    if (!r.Call || namesOld || Game.Names.Count == 0 || called.Has(r.Name)) continue;
                    if (LuaNames.Has(r.Name) || Game.Names.Has(r.Name) || defined.Has(r.Name) || tested.Has(r.Name) || Rules.AllowedGlobal(r.Name)) continue;
                    called.Add(r.Name);
                    if (missing.Count > 0)
                    {
                        if (!unknown.Contains(r.Name)) unknown.Add(r.Name);
                        continue;
                    }
                    Add("no-such-game-function", f.Rel, r.Line, f.Lines[r.Line - 1], r.Name);
                }
            }
            if (unknown.Count == 0 || !Rules.On("no-such-game-function")) return;
            unknown.Sort(StringComparer.Ordinal);
            report.Notes.Add(string.Format("Called, but not game functions and not made by this addon: {0}. They may come from {1}, which {2} not installed next to it, so they are not listed as findings. Check the addon in your AddOns folder with everything it lists installed.",
                Few(unknown), string.Join(", ", missing.ToArray()), missing.Count == 1 ? "is" : "are"));
        }

        bool GlobalAllowed(string name, Words svNames)
        {
            if (svNames.Has(name) || Game.Names.Has(name) || Rules.AllowedGlobal(name)) return true;
            if (name.StartsWith("SI_") || name.StartsWith("BINDING_NAME_")) return true;
            string stem = addon.Stem;
            return stem.Length >= 3 && name.StartsWith(stem, StringComparison.OrdinalIgnoreCase);
        }

        // ---- combat and effect events with no filter anywhere in the addon
        sealed class EventCall
        {
            public string File, Name, Event;
            public int Line;
            public string Raw;
        }

        void EventFilters()
        {
            if (!Rules.On("event-no-filter")) return;
            var registered = new List<EventCall>();
            var filtered = new Dictionary<string, bool>(StringComparer.Ordinal);
            foreach (LuaFile f in addon.Lua)
            {
                List<Tok> c = f.Code;
                for (int i = 0; i + 1 < c.Count; i++)
                {
                    string w = c[i].Text;
                    if ((w != "RegisterForEvent" && w != "AddFilterForEvent") || c[i + 1].Text != "(") continue;
                    List<string> args = CallArgs(c, i + 1);
                    if (args.Count < 2) continue;
                    if (w == "AddFilterForEvent") { filtered[args[0] + "|" + args[1]] = true; continue; }
                    if (f.Library || (args[1] != "EVENT_COMBAT_EVENT" && args[1] != "EVENT_EFFECT_CHANGED")) continue;
                    registered.Add(new EventCall { File = f.Rel, Name = args[0], Event = args[1], Line = c[i].Line, Raw = f.Lines[c[i].Line - 1] });
                }
            }
            foreach (EventCall e in registered)
            {
                if (filtered.ContainsKey(e.Name + "|" + e.Event)) continue;
                string filter = e.Event == "EVENT_COMBAT_EVENT" ? "REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER" : "REGISTER_FILTER_UNIT_TAG, \"player\"";
                Add("event-no-filter", e.File, e.Line, e.Raw, e.Event, e.Name, filter);
            }
        }

        // The arguments of the call whose "(" is at open, each as its tokens' text run together.
        static List<string> CallArgs(List<Tok> c, int open)
        {
            var args = new List<string>();
            var cur = new StringBuilder();
            int depth = 0;
            for (int j = open; j < c.Count; j++)
            {
                string x = c[j].Text;
                if (c[j].Kind == Tok.Op && (x == "(" || x == "{" || x == "["))
                {
                    depth++;
                    if (depth == 1) continue;
                }
                else if (c[j].Kind == Tok.Op && (x == ")" || x == "}" || x == "]"))
                {
                    depth--;
                    if (depth == 0) { args.Add(cur.ToString()); return args; }
                }
                else if (depth == 1 && c[j].Kind == Tok.Op && x == ",")
                {
                    args.Add(cur.ToString());
                    cur.Length = 0;
                    continue;
                }
                cur.Append(x);
            }
            return args;
        }

        // ---- clean code (the readable-code rules)
        static readonly Regex LocalFunction = new Regex(@"^local function ([A-Za-z_]\w*)", RegexOptions.Compiled);
        static readonly Regex LocalLine = new Regex(@"^local ([A-Za-z_][\w, ]*?)\s*(?:=|$)", RegexOptions.Compiled);
        static readonly Regex Color = new Regex(@"\|c[0-9a-fA-F]{6}", RegexOptions.Compiled);
        static readonly Regex Helper = new Regex(@"^local function (Trim|Clamp|Round|Copy|DeepCopy|ShallowCopy)\b", RegexOptions.Compiled);
        static readonly Regex Divider = new Regex(@"^--\s*[-=#*~_]{6,}\s*$", RegexOptions.Compiled);
        static readonly Regex Dead = new Regex(@"^--+\s*(local\s+\w+\s*=\s*\S|if\s.+\sthen\b|for\s.+\sdo\s*$|end\s*$|return\s+\S.*[()]\s*$)", RegexOptions.Compiled);
        static readonly Regex Quoted = new Regex(@"""[^""]*""", RegexOptions.Compiled);
        const string HistoryBase = @"\b20\d\d\.\d\d\.\d\d|\bQ\d{3}\b|\b(?:finding|review|item) [A-Z]\d+\b|\(\d+\.\d+\.\d+|\b\d+\.\d+\.\d+\)?:";

        Regex history;

        Regex History()
        {
            if (history != null) return history;
            string pattern = HistoryBase;
            RuleInfo r = Rules.Get("history-comment");
            if (r != null)
            {
                foreach (string w in r.Strings("words")) pattern += @"|\b" + w + @"\b";
            }
            history = new Regex(pattern, RegexOptions.Compiled);
            return history;
        }

        static int Width(string s)
        {
            int n = 0;
            for (int i = 0; i < s.Length; i++)
            {
                if (char.IsHighSurrogate(s[i]) && i + 1 < s.Length) i++;
                n++;
            }
            return n;
        }

        void CleanCode(LuaFile f)
        {
            string[] lines = f.Lines;
            int maxDepth = Limit("nested-deep", "depth", 3), wide = Limit("wide-line", "width", 140);
            int maxBlock = Limit("long-comment", "lines", 3), maxTop = Limit("long-comment", "top", 5);
            var first = new Dictionary<string, int>(StringComparer.Ordinal);
            for (int n = 1; n <= lines.Length; n++)
            {
                string line = lines[n - 1];
                Match lf = LocalFunction.Match(line);
                var names = new List<string>();
                if (lf.Success) names.Add(lf.Groups[1].Value);
                else
                {
                    Match ll = LocalLine.Match(line);
                    if (ll.Success) foreach (string x in ll.Groups[1].Value.Split(',')) names.Add(x.Trim());
                }
                foreach (string name in names)
                {
                    if (name.Length == 0 || name == "_") continue;
                    int at;
                    if (first.TryGetValue(name, out at)) Add("same-local-name", f.Rel, n, line, name, at.ToString(CultureInfo.InvariantCulture));
                    else first[name] = n;
                }
                Match h = Helper.Match(line);
                if (h.Success) Add("own-helper", f.Rel, n, line, h.Groups[1].Value);
                if (Width(line) > wide) Add("wide-line", f.Rel, n, line, Width(line).ToString(CultureInfo.InvariantCulture), wide.ToString(CultureInfo.InvariantCulture));
            }
            List<Tok> plain = f.Code;
            for (int i = 0; i < plain.Count; i++)
            {
                Tok k = plain[i];
                string before = i > 0 ? plain[i - 1].Text : "", after = i + 1 < plain.Count ? plain[i + 1].Text : "";
                if (k.Kind == Tok.Str)
                {
                    Match cm = Color.Match(k.Text);
                    if (cm.Success) Add("color-by-hand", f.Rel, k.Line, lines[k.Line - 1], cm.Value);
                }
                else if (k.Kind == Tok.Name && (k.Text == "d" || k.Text == "df") && after == "(" && before != "." && before != ":" && before != "function")
                    Add("debug-print", f.Rel, k.Line, lines[k.Line - 1]);
            }
            HandlerLoops(f);
            Comments(f, maxBlock, maxTop);
            Crammed(f);
            Blocks(f, maxDepth);
        }

        int Limit(string rule, string key, int fallback)
        {
            RuleInfo r = Rules.Get(rule);
            return r == null ? fallback : r.Number(key, fallback);
        }

        void HandlerLoops(LuaFile f)
        {
            var blocks = new List<string>();
            List<Tok> plain = f.Code;
            for (int i = 0; i < plain.Count; i++)
            {
                Tok k = plain[i];
                if (k.Kind != Tok.Name) continue;
                string t = k.Text;
                if (t == "function" || t == "for" || t == "while" || t == "if" || t == "repeat") blocks.Add(t);
                else if (t == "do" && !(blocks.Count > 0 && (blocks[blocks.Count - 1] == "for" || blocks[blocks.Count - 1] == "while"))) blocks.Add("do");
                else if (t == "do") blocks[blocks.Count - 1] += " ";
                else if ((t == "end" || t == "until") && blocks.Count > 0) blocks.RemoveAt(blocks.Count - 1);
                else if (t == "SetHandler" && i > 0 && plain[i - 1].Text == ":")
                {
                    int fn = 0;
                    for (int d = blocks.Count - 1; d >= 0; d--)
                    {
                        if (blocks[d] == "function") { fn = d; break; }
                    }
                    bool loop = false;
                    for (int d = fn; d < blocks.Count; d++)
                    {
                        string b = blocks[d].Trim();
                        if (b == "for" || b == "while") loop = true;
                    }
                    string raw = f.Lines[k.Line - 1];
                    if (loop && raw.IndexOf("lean-ok", StringComparison.Ordinal) < 0) Add("handler-in-loop", f.Rel, k.Line, raw);
                }
            }
        }

        void Comments(LuaFile f, int maxBlock, int maxTop)
        {
            var comment = new SortedDictionary<int, string>();
            var code = new Dictionary<int, bool>();
            foreach (Tok k in f.All)
            {
                string[] parts = k.Text.Split('\n');
                for (int off = 0; off < parts.Length; off++)
                {
                    if (k.Kind == Tok.Comment) comment[k.Line + off] = parts[off];
                    else code[k.Line + off] = true;
                }
            }
            var full = new List<int>();
            foreach (int l in comment.Keys) if (!code.ContainsKey(l)) full.Add(l);
            int start = -1, prev = -1;
            for (int i = 0; i <= full.Count; i++)
            {
                int l = i < full.Count ? full[i] : -10;
                if (prev >= 0 && l == prev + 1) { prev = l; continue; }
                if (start >= 0)
                {
                    int size = prev - start + 1, limit = start == 1 ? maxTop : maxBlock;
                    if (size > limit)
                        Add("long-comment", f.Rel, start, f.Lines[start - 1], size.ToString(CultureInfo.InvariantCulture), limit.ToString(CultureInfo.InvariantCulture));
                }
                start = prev = l;
            }
            Regex hist = History();
            foreach (var kv in comment)
            {
                string s = kv.Value.Trim();
                bool alone = !code.ContainsKey(kv.Key);
                string raw = kv.Key <= f.Lines.Length ? f.Lines[kv.Key - 1] : s;
                if (alone && Divider.IsMatch(s)) Add("divider-line", f.Rel, kv.Key, raw);
                else if (hist.IsMatch(Quoted.Replace(s, "\"\""))) Add("history-comment", f.Rel, kv.Key, raw);
                else if (alone && Dead.IsMatch(s)) Add("dead-code", f.Rel, kv.Key, raw);
            }
        }

        void Crammed(LuaFile f)
        {
            var words = new SortedDictionary<int, List<string>>();
            foreach (Tok k in f.Code)
            {
                if (k.Kind != Tok.Name) continue;
                List<string> list;
                if (!words.TryGetValue(k.Line, out list)) { list = new List<string>(); words[k.Line] = list; }
                list.Add(k.Text);
            }
            foreach (var kv in words)
            {
                int thens = 0, ends = 0;
                bool function = false;
                foreach (string w in kv.Value)
                {
                    if (w == "then") thens++;
                    else if (w == "end") ends++;
                    else if (w == "function") function = true;
                }
                string raw = f.Lines[kv.Key - 1];
                if (thens >= 2 || ends >= 3 || (thens > 0 && ends > 0 && raw.Length > 110 && !function))
                    Add("several-statements", f.Rel, kv.Key, raw);
            }
        }

        sealed class Frame
        {
            public string Kind, Name;
            public int Line, Max;
            public bool Do;
            public string Flag;
        }

        // Nesting depth per function, and loops inside loops that only look for one match.
        void Blocks(LuaFile f, int maxDepth)
        {
            var ok = new Dictionary<int, bool>();
            foreach (Tok k in f.All) if (k.Kind == Tok.Comment && k.Text.Contains("lean-ok")) ok[k.Line] = true;
            List<Tok> code = f.Code;
            var stack = new List<Frame>();
            for (int idx = 0; idx < code.Count; idx++)
            {
                Tok k = code[idx];
                if (k.Kind != Tok.Name) continue;
                string t = k.Text;
                Frame top = stack.Count > 0 ? stack[stack.Count - 1] : null;
                if (t == "for" || t == "while") stack.Add(new Frame { Kind = t, Line = k.Line });
                else if (t == "do")
                {
                    if (top != null && (top.Kind == "for" || top.Kind == "while") && !top.Do)
                    {
                        top.Do = true;
                        if (idx + 1 < code.Count && code[idx + 1].Text == "if") top.Flag = "open";
                    }
                    else stack.Add(new Frame { Kind = "do", Line = k.Line, Do = true });
                }
                else if (t == "function")
                {
                    var nm = new StringBuilder();
                    int j = idx + 1;
                    while (j < code.Count && code[j].Text != "(") nm.Append(code[j++].Text);
                    string name = nm.ToString();
                    if (name.Length == 0 && idx >= 2 && code[idx - 1].Text == "=")
                    {
                        var q = new List<string>();
                        for (int b = idx - 2; b >= 0 && code[b].Line == k.Line && ((code[b].Kind == Tok.Name && code[b].Text != "local") || code[b].Text == "." || code[b].Text == ":"); b--)
                            q.Add(code[b].Text);
                        q.Reverse();
                        name = string.Join("", q.ToArray());
                    }
                    stack.Add(new Frame { Kind = "function", Line = k.Line, Name = name.Length > 0 ? name : "(unnamed)", Do = true });
                }
                else if (t == "repeat") stack.Add(new Frame { Kind = "repeat", Line = k.Line, Do = true });
                else if (t == "if")
                {
                    bool sole = top != null && top.Flag == "open" && idx > 0 && code[idx - 1].Text == "do";
                    var cond = new List<string>();
                    for (int j = idx + 1; j < code.Count && code[j].Text != "then"; j++) cond.Add(code[j].Text);
                    bool plain = cond.Contains("==");
                    foreach (string x in new[] { "and", "or", "<", ">", "<=", ">=", "~=", "not" }) if (cond.Contains(x)) plain = false;
                    stack.Add(new Frame { Kind = "if", Line = k.Line, Do = true, Flag = sole && plain ? "yes" : null });
                }
                else if (t == "else" || t == "elseif")
                {
                    if (top != null && top.Kind == "if") top.Flag = null;
                }
                else if (t == "end" || t == "until")
                {
                    if (stack.Count == 0) continue;
                    Frame fr = stack[stack.Count - 1];
                    stack.RemoveAt(stack.Count - 1);
                    if (fr.Kind == "function")
                    {
                        if (fr.Max > maxDepth && !ok.ContainsKey(fr.Line))
                            Add("nested-deep", f.Rel, fr.Line, f.Lines[fr.Line - 1], fr.Name, fr.Max.ToString(CultureInfo.InvariantCulture), maxDepth.ToString(CultureInfo.InvariantCulture));
                        continue;
                    }
                    int depth = 1, loops = 0;
                    Frame fn = null;
                    for (int s = stack.Count - 1; s >= 0; s--)
                    {
                        if (stack[s].Kind == "function") { fn = stack[s]; break; }
                        depth++;
                        if (stack[s].Kind == "for" || stack[s].Kind == "while") loops++;
                    }
                    if (fn != null && depth > fn.Max) fn.Max = depth;
                    Frame under = stack.Count > 0 ? stack[stack.Count - 1] : null;
                    if (fr.Kind == "if" && fr.Flag == "yes" && under != null && under.Flag == "open")
                    {
                        string nxt = idx + 1 < code.Count ? code[idx + 1].Text : "";
                        under.Flag = nxt == "end" ? "hit" : null;
                    }
                    else if ((fr.Kind == "for" || fr.Kind == "while") && fr.Flag == "hit" && loops >= 1 && !ok.ContainsKey(fr.Line))
                        Add("loop-not-lookup", f.Rel, fr.Line, f.Lines[fr.Line - 1]);
                }
            }
        }

        // ---- the user's own pattern rules
        void PatternRules(LuaFile f)
        {
            foreach (RuleInfo r in Rules.Rules)
            {
                if (!r.Own || !r.On || r.Where == "manifest" || r.Pattern == null) continue;
                if (!r.Files.IsMatch(f.Rel) || (r.SkipFiles != null && r.SkipFiles.IsMatch(f.Rel))) continue;
                string[] view = View(f, r.Where);
                for (int n = 1; n <= view.Length; n++)
                {
                    string s = view[n - 1];
                    if (s.Length == 0) continue;
                    Match m = r.Pattern.Match(s);
                    if (!m.Success || (r.Not != null && r.Not.IsMatch(f.Lines[n - 1]))) continue;
                    Add(r.Id, f.Rel, n, f.Lines[n - 1], Groups(m));
                }
            }
        }

        void ManifestPatterns()
        {
            Manifest man = addon.Manifest;
            foreach (RuleInfo r in Rules.Rules)
            {
                if (!r.Own || !r.On || r.Where != "manifest" || r.Pattern == null) continue;
                for (int n = 1; n <= man.Lines.Length; n++)
                {
                    Match m = r.Pattern.Match(man.Lines[n - 1]);
                    if (!m.Success || (r.Not != null && r.Not.IsMatch(man.Lines[n - 1]))) continue;
                    Add(r.Id, man.Rel, n, man.Lines[n - 1], Groups(m));
                }
            }
        }

        static string[] Groups(Match m)
        {
            var g = new string[Math.Max(0, m.Groups.Count - 1)];
            for (int i = 1; i < m.Groups.Count; i++) g[i - 1] = m.Groups[i].Value;
            return g;
        }

        // A file seen as only its code, comments, strings, or whole lines.
        static string[] View(LuaFile f, string where)
        {
            if (where == "line") return f.Lines;
            if (where == "code") return f.Clean;
            var sb = new StringBuilder[f.Lines.Length];
            for (int i = 0; i < sb.Length; i++) sb[i] = new StringBuilder(new string(' ', f.Lines[i].Length));
            int at = 0, line = 1;
            string text = f.Text;
            foreach (Tok k in f.All)
            {
                bool keep = (where == "comment" && k.Kind == Tok.Comment) || (where == "string" && k.Kind == Tok.Str);
                if (!keep) continue;
                while (line < k.Line) { at = text.IndexOf('\n', at) + 1; line++; }
                int l = k.Line, col = k.Col;
                foreach (char ch in k.Text)
                {
                    if (ch == '\n') { l++; col = 0; continue; }
                    if (l - 1 < sb.Length && col < sb[l - 1].Length) sb[l - 1][col] = ch;
                    col++;
                }
            }
            var outLines = new string[sb.Length];
            for (int i = 0; i < sb.Length; i++) outLines[i] = sb[i].ToString().TrimEnd();
            return outLines;
        }

        // ---- suppressions, order, counts
        static readonly Regex CheckOk = new Regex(@"check-ok\b([^\n]*)", RegexOptions.Compiled);

        void Finish()
        {
            var lines = new Dictionary<string, string[]>(StringComparer.Ordinal);
            foreach (LuaFile f in addon.Lua) lines[f.Rel] = f.Lines;
            lines[addon.Manifest.Rel] = addon.Manifest.Lines;
            var kept = new List<Finding>();
            foreach (Finding x in report.Findings)
            {
                string[] text;
                if (x.Line > 0 && lines.TryGetValue(x.File, out text) && (Suppressed(text, x.Line, x.Rule) || Suppressed(text, x.Line - 1, x.Rule))) continue;
                bool skip = false;
                foreach (SkipEntry s in Rules.Skips)
                {
                    if (s.Rule != "" && s.Rule != x.Rule) continue;
                    if (!s.File.IsMatch(x.File)) continue;
                    if (s.Text != "" && x.Code.IndexOf(s.Text, StringComparison.Ordinal) < 0) continue;
                    skip = true;
                }
                if (!skip) kept.Add(x);
            }
            kept.Sort(Order);
            report.Findings.Clear();
            report.Findings.AddRange(kept);
            foreach (Finding x in kept)
            {
                int c;
                report.Counts.TryGetValue(x.Rule, out c);
                report.Counts[x.Rule] = c + 1;
            }
        }

        static bool Suppressed(string[] text, int line, string rule)
        {
            if (line < 1 || line > text.Length) return false;
            Match m = CheckOk.Match(text[line - 1]);
            if (!m.Success) return false;
            string rest = m.Groups[1].Value.Trim();
            if (rest.Length == 0) return true;
            foreach (string id in rest.Split(new[] { ' ', ',' }, StringSplitOptions.RemoveEmptyEntries)) if (id == rule) return true;
            return !Regex.IsMatch(rest, @"^[a-z0-9-]+([ ,]+[a-z0-9-]+)*$");
        }

        public static int LevelRank(string level)
        {
            return level == "must" ? 0 : level == "should" ? 1 : level == "tidy" ? 2 : 3;
        }

        static int Order(Finding a, Finding b)
        {
            int c = LevelRank(a.Level).CompareTo(LevelRank(b.Level));
            if (c != 0) return c;
            c = string.Compare(a.File, b.File, StringComparison.OrdinalIgnoreCase);
            if (c != 0) return c;
            c = a.Line.CompareTo(b.Line);
            return c != 0 ? c : string.CompareOrdinal(a.Rule, b.Rule);
        }
    }

    // What the helper hands out: the JSON file, the fix list, and the results file the game reads.
    public static class Output
    {
        public static string Fill(string template, string[] args)
        {
            if (template == null) return "";
            return Regex.Replace(template, @"\{(\d)\}", m =>
            {
                int i = m.Groups[1].Value[0] - '1';
                return args != null && i >= 0 && i < args.Length ? args[i] : "";
            });
        }

        public static string Json(List<AddonReport> reports, string helper, Catalog c, GameData g, DateTime checkedAt)
        {
            var sb = new StringBuilder();
            sb.Append("{\n  \"helper\": ").Append(FurysAddonChecker.Json.Quote(helper));
            sb.Append(",\n  \"rules\": ").Append(FurysAddonChecker.Json.Quote(c.Version));
            sb.Append(",\n  \"api\": ").Append(g.Api.ToString(CultureInfo.InvariantCulture));
            sb.Append(",\n  \"checked\": ").Append(FurysAddonChecker.Json.Quote(checkedAt.ToString("yyyy-MM-dd'T'HH:mm:ssK", CultureInfo.InvariantCulture)));
            sb.Append(",\n  \"addons\": [");
            for (int a = 0; a < reports.Count; a++)
            {
                AddonReport r = reports[a];
                sb.Append(a == 0 ? "\n" : ",\n");
                sb.Append("    { \"name\": ").Append(Q(r.Name)).Append(", \"version\": ").Append(Q(r.Version ?? ""));
                sb.Append(", \"files\": ").Append(r.Files).Append(", \"lines\": ").Append(r.Lines);
                sb.Append(",\n      \"counts\": {");
                bool first = true;
                foreach (var kv in r.Counts)
                {
                    sb.Append(first ? " " : ", ").Append(Q(kv.Key)).Append(": ").Append(kv.Value);
                    first = false;
                }
                sb.Append(first ? "}" : " }");
                sb.Append(",\n      \"notes\": [");
                for (int i = 0; i < r.Notes.Count; i++) sb.Append(i == 0 ? "" : ", ").Append(Q(r.Notes[i]));
                sb.Append("],\n      \"findings\": [");
                for (int i = 0; i < r.Findings.Count; i++)
                {
                    Finding x = r.Findings[i];
                    sb.Append(i == 0 ? "\n" : ",\n");
                    sb.Append("        { \"rule\": ").Append(Q(x.Rule)).Append(", \"level\": ").Append(Q(x.Level));
                    sb.Append(", \"file\": ").Append(Q(x.File)).Append(", \"line\": ").Append(x.Line);
                    sb.Append(", \"args\": [");
                    for (int k = 0; k < (x.Args ?? new string[0]).Length; k++) sb.Append(k == 0 ? "" : ", ").Append(Q(x.Args[k]));
                    sb.Append("], \"code\": ").Append(Q(x.Code)).Append(" }");
                }
                sb.Append(r.Findings.Count > 0 ? "\n      ] }" : "] }");
            }
            sb.Append(reports.Count > 0 ? "\n  ]\n}\n" : "]\n}\n");
            return sb.ToString();
        }

        static string Q(string s) { return FurysAddonChecker.Json.Quote(s ?? ""); }

        static string Cell(string s)
        {
            return (s ?? "").Replace('\t', ' ').Replace('\n', ' ').Replace('\r', ' ');
        }

        public static string FileName(AddonReport r, Finding x, bool several)
        {
            return several && x.File != "(folder)" ? r.Name + "/" + x.File : several ? r.Name + "/" : x.File;
        }

        // The fix list: a few lines for the AI assistant, then one row per finding, tabs between columns.
        public static string FixList(List<AddonReport> reports, string helper, Catalog c, DateTime checkedAt, Func<AddonReport, Finding, bool> keep)
        {
            int must = 0, should = 0, tidy = 0;
            var rows = new List<string>();
            bool several = reports.Count > 1;
            var names = new List<string>();
            foreach (AddonReport r in reports)
            {
                names.Add((r.Name + " " + (r.Version ?? "")).Trim());
                foreach (Finding x in r.Findings)
                {
                    if (keep != null && !keep(r, x)) continue;
                    if (x.Level == "must") must++;
                    else if (x.Level == "should") should++;
                    else tidy++;
                    RuleInfo info = c.Get(x.Rule);
                    rows.Add(string.Join("\t", new[] {
                        x.Level.ToUpperInvariant(), Cell(FileName(r, x, several)), x.Line > 0 ? x.Line.ToString(CultureInfo.InvariantCulture) : "-",
                        x.Rule, Cell(Fill(info != null ? info.Found : "", x.Args)), Cell(Fill(info != null ? info.Fix : "", x.Args)) }));
                }
            }
            var sb = new StringBuilder();
            sb.Append("FIX LIST: ").Append(string.Join(", ", names.ToArray())).Append('\n');
            sb.AppendFormat(CultureInfo.InvariantCulture, "Checked {0} by Fury's Addon Checker {1}, rules {2}. {3} must fix, {4} should fix, {5} tidy.\n",
                checkedAt.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture), helper, c.Version, must, should, tidy);
            sb.Append('\n');
            sb.Append("For an AI assistant: fix every line below, in the file and at the line given. Change nothing else.\n");
            sb.Append("Keep what the addon does the same unless a fix says otherwise. Do the MUST lines first.\n");
            sb.Append("When done, list what you changed per file. This list comes from reading the code, not from running it:\n");
            sb.Append("the addon still has to be tried in game.\n");
            sb.Append('\n');
            sb.Append("LEVEL\tFILE\tLINE\tRULE\tFOUND\tFIX\n");
            foreach (string row in rows) sb.Append(row).Append('\n');
            return sb.ToString();
        }

        // Lua for the game: one table, strings in double quotes with every special byte escaped.
        public static string GameLua(List<AddonReport> reports, string helper, Catalog c, DateTime checkedAt, string globalName, int perAddon, int total)
        {
            var sb = new StringBuilder();
            long unix = (long)(checkedAt.ToUniversalTime() - new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc)).TotalSeconds;
            sb.Append(globalName).Append(" = {\n");
            sb.Append("  helper = ").Append(Lua(helper)).Append(", rules = ").Append(Lua(c.Version)).Append(", checked = ").Append(unix).Append(",\n");
            var used = new SortedDictionary<string, bool>(StringComparer.Ordinal);
            int left = total;
            var body = new StringBuilder();
            foreach (AddonReport r in reports)
            {
                body.Append("    { name = ").Append(Lua(r.Name)).Append(", version = ").Append(Lua(r.Version ?? ""));
                body.Append(", files = ").Append(r.Files).Append(", lines = ").Append(r.Lines).Append(",\n      findings = {\n");
                int n = 0;
                foreach (Finding x in r.Findings)
                {
                    if (n >= perAddon || left <= 0) break;
                    n++;
                    left--;
                    used[x.Rule] = true;
                    body.Append("        { ").Append(Lua(x.Rule)).Append(", ").Append(Checker.LevelRank(x.Level) + 1).Append(", ").Append(Lua(x.File));
                    body.Append(", ").Append(x.Line).Append(", ").Append(Lua(x.Code));
                    foreach (string a in x.Args ?? new string[0]) body.Append(", ").Append(Lua(a));
                    body.Append(" },\n");
                }
                body.Append("      },\n");
                if (r.Findings.Count > n) body.Append("      more = ").Append(r.Findings.Count - n).Append(",\n");
                body.Append("    },\n");
            }
            sb.Append("  texts = {\n");
            foreach (string id in used.Keys)
            {
                RuleInfo info = c.Get(id);
                if (info == null) continue;
                sb.Append("    [").Append(Lua(id)).Append("] = { name = ").Append(Lua(info.Name)).Append(", why = ").Append(Lua(info.Why));
                sb.Append(", fix = ").Append(Lua(info.Fix)).Append(", found = ").Append(Lua(info.Found)).Append(" },\n");
            }
            sb.Append("  },\n  addons = {\n").Append(body).Append("  },\n}\n");
            return sb.ToString();
        }

        public static string Lua(string s)
        {
            var sb = new StringBuilder((s ?? "").Length + 2);
            sb.Append('"');
            foreach (char ch in s ?? "")
            {
                switch (ch)
                {
                    case '\\': sb.Append("\\\\"); break;
                    case '"': sb.Append("\\\""); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    default:
                        if (ch < ' ' || ch == 127) sb.Append('\\').Append(((int)ch).ToString("000", CultureInfo.InvariantCulture));
                        else sb.Append(ch);
                        break;
                }
            }
            sb.Append('"');
            return sb.ToString();
        }
    }
}
