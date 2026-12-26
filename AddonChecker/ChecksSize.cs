// Fury's QoL Addon Toolset: how long files and functions are. Part of the Checker class in FurysAddonCheckerEngine.cs;
// the usings sit inside the namespace so that the files can be built as one text.
namespace FurysAddonChecker
{
    using System.Collections.Generic;
    using System.Globalization;
    using System.Text;

    // One function in a file: token numbers of "function" and its "end", its name and parameters.
    public sealed class Func
    {
        public int Start, End, FirstLine, LastLine;
        public string Name = "";
        public readonly List<string> Params = new List<string>();
    }

    public sealed partial class Checker
    {
        static List<Func> Functions(LuaFile f)
        {
            var list = new List<Func>();
            List<Tok> c = f.Code;
            for (int i = 0; i < c.Count; i++)
            {
                if (c[i].Kind != Tok.Name || c[i].Text != "function") continue;
                int end = FunctionEnd(c, i);
                if (end < 0) continue;
                var fn = new Func { Start = i, End = end, FirstLine = c[i].Line, LastLine = c[end].Line };
                int j = i + 1;
                var name = new StringBuilder();
                while (j < end && c[j].Text != "(") name.Append(c[j++].Text);
                if (name.Length == 0 && i >= 2 && c[i - 1].Text == "=") name.Append(NameBefore(c, i - 2));
                fn.Name = name.ToString();
                for (j++; j < end && c[j].Text != ")"; j++) if (c[j].Kind == Tok.Name) fn.Params.Add(c[j].Text);
                list.Add(fn);
            }
            return list;
        }

        // The dotted name that ends at token "at" ("A.b.c"), or "" when there is none.
        static string NameBefore(List<Tok> c, int at)
        {
            var parts = new List<string>();
            while (at >= 0 && c[at].Kind == Tok.Name && !Parser.IsKeyword(c[at].Text))
            {
                parts.Insert(0, c[at].Text);
                if (at < 2 || c[at - 1].Text != ".") break;
                parts.Insert(0, ".");
                at -= 2;
            }
            return string.Join("", parts.ToArray());
        }

        // Lines that hold code. The inside of a table without any function in it is data and does not count.
        static bool[] LogicLines(LuaFile f)
        {
            var logic = new bool[f.Lines.Length + 2];
            List<Tok> c = f.Code;
            foreach (Tok k in c) logic[k.Line] = true;
            var open = new List<int>();
            var functions = new int[c.Count + 1];
            for (int i = 0; i < c.Count; i++)
            {
                functions[i + 1] = functions[i] + (c[i].Kind == Tok.Name && c[i].Text == "function" ? 1 : 0);
                if (c[i].Kind != Tok.Op) continue;
                if (c[i].Text == "{") open.Add(i);
                else if (c[i].Text == "}" && open.Count > 0)
                {
                    int from = open[open.Count - 1];
                    open.RemoveAt(open.Count - 1);
                    if (functions[i + 1] > functions[from]) continue;
                    for (int l = c[from].Line + 1; l <= c[i].Line; l++) logic[l] = false;
                }
            }
            return logic;
        }

        void Size(LuaFile f, List<Func> functions)
        {
            bool[] logic = LogicLines(f);
            int maxFile = Limit("long-file", "lines", 800), maxFunction = Limit("long-function", "lines", 100), total = 0;
            foreach (bool b in logic) if (b) total++;
            if (total > maxFile) Add("long-file", f.Rel, 1, "", Num(total), Num(maxFile));
            // Inner functions come first: what a long one inside already counts is not counted again around it.
            for (int i = functions.Count - 1; i >= 0; i--)
            {
                Func fn = functions[i];
                int lines = 0;
                for (int l = fn.FirstLine; l <= fn.LastLine; l++) if (logic[l]) lines++;
                if (lines <= maxFunction) continue;
                Add("long-function", f.Rel, fn.FirstLine, LineOf(f, fn.FirstLine), fn.Name.Length > 0 ? fn.Name : "(unnamed)", Num(lines), Num(maxFunction));
                for (int l = fn.FirstLine; l <= fn.LastLine; l++) logic[l] = false;
            }
        }

        static string Num(int n) { return n.ToString(CultureInfo.InvariantCulture); }
    }
}
