// Colors, fonts and the parts of the window that share a look: the same as Fury's Account Sync tool.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Text.RegularExpressions;
using System.Windows.Forms;

namespace FurysAddonChecker
{
    // A button's colors: normal, and lit up under the mouse.
    sealed class ButtonLook
    {
        public Color Fill, FillOn, Edge, EdgeOn, Text, TextOn;

        public void Paint(Button b, bool on)
        {
            b.BackColor = on ? FillOn : Fill;
            b.ForeColor = on ? TextOn : Text;
            b.FlatAppearance.BorderColor = on ? EdgeOn : Edge;
        }
    }

    sealed class Look
    {
        public Color Deep = C("07060E"), Panel = C("0F0E1F"), Stripe = C("16142C"), Hover = C("211D46");
        public Color Select = C("2D2566"), Edge = C("4A3D99"), Violet = C("A08CFF"), Blue = C("5CC2FF");
        public Color Text = C("ECEAF8"), Sub = C("B4B0D8"), Muted = C("8A86B0");
        public Color Warn = C("FFC857"), Bad = C("FF6B86"), Tidy = C("9FB6D9");
        public readonly Font Body = new Font("Segoe UI", 10);
        public readonly Font Bold = new Font("Segoe UI Semibold", 10);
        public Font Title = new Font("Palatino Linotype", 20);
        public ButtonLook Normal, Main;

        static Color C(string hex) { return ColorTranslator.FromHtml("#" + hex); }

        // Players of Fury's addons can pick the game's own look (Theme box in game). The window follows that
        // choice when it is saved on this PC.
        public static Look For(string addOns)
        {
            var look = new Look();
            bool eso = UsesGameLook(addOns);
            if (eso) look.UseGameColors();
            look.Normal = new ButtonLook
            {
                Fill = look.Stripe, FillOn = look.Hover, Edge = look.Edge, EdgeOn = look.Violet, Text = look.Sub, TextOn = look.Text
            };
            look.Main = eso
                ? new ButtonLook
                {
                    Fill = look.Select, FillOn = C("4A4536"), Edge = look.Text, EdgeOn = look.Violet, Text = look.Violet, TextOn = look.Violet
                }
                : new ButtonLook
                {
                    Fill = look.Violet, FillOn = C("B9A9FF"), Edge = look.Violet, EdgeOn = C("CFC3FF"), Text = look.Panel, TextOn = look.Deep
                };
            return look;
        }

        void UseGameColors()
        {
            Deep = C("000000"); Panel = C("0A0A08"); Stripe = C("17160F"); Hover = C("2A2820");
            Select = C("3B372A"); Edge = C("5B5545"); Violet = C("FFFFFF"); Blue = C("FFFFFF");
            Text = C("C5C29E"); Sub = C("A9A68A"); Muted = C("7D7A68");
            Warn = C("E6C35C"); Bad = C("D74343"); Tidy = C("A9A68A");
            Title = new Font("Segoe UI Semibold", 18);
        }

        static bool UsesGameLook(string addOns)
        {
            try
            {
                if (string.IsNullOrEmpty(addOns)) return false;
                string saved = Path.Combine(Path.GetDirectoryName(addOns) ?? "", "SavedVariables", "LibFury.lua");
                if (!File.Exists(saved)) return false;
                Match look = Regex.Match(File.ReadAllText(saved), @"\[""look""\]\s*=\s*\{(?<body>(?:[^{}]|\{[^{}]*\})*)\}");
                if (!look.Success) return false;
                string body = look.Groups["body"].Value;
                Match own = Regex.Match(body, @"\[""Fury's Quality of Life""\]\s*=\s*""(?<t>fury|eso)""");
                if (own.Success) return own.Groups["t"].Value == "eso";
                return Regex.IsMatch(body, @"\[""all""\]\s*=\s*""eso""");
            }
            catch (Exception) { return false; }
        }

        public Color Level(string level)
        {
            switch (level)
            {
                case "must": return Bad;
                case "should": return Warn;
                case "tidy": return Tidy;
                default: return Sub;
            }
        }

        // Hover tips in the same colors: near-black with an indigo edge.
        public ToolTip MakeTip()
        {
            var tip = new ToolTip { AutoPopDelay = 15000, BackColor = Deep, ForeColor = Text, OwnerDraw = true };
            var pen = new Pen(Edge);
            tip.Draw += (sender, e) =>
            {
                e.DrawBackground();
                e.DrawText();
                e.Graphics.DrawRectangle(pen, 0, 0, e.Bounds.Width - 1, e.Bounds.Height - 1);
            };
            return tip;
        }

        public Label MakeLabel(string text, Rectangle place, Color color, Font font)
        {
            return new Label { Text = text, Bounds = place, ForeColor = color, Font = font, BackColor = Color.Transparent };
        }

        public Button MakeButton(string text, Rectangle place, ButtonLook look)
        {
            var b = new Button { Text = text, Bounds = place, FlatStyle = FlatStyle.Flat, Font = Bold };
            b.FlatAppearance.MouseOverBackColor = look.FillOn;
            b.FlatAppearance.MouseDownBackColor = look.FillOn;
            look.Paint(b, false);
            b.MouseEnter += (sender, e) => look.Paint(b, true);
            b.MouseLeave += (sender, e) => look.Paint(b, false);
            return b;
        }

        public CheckedListBox MakeTickList(Rectangle place)
        {
            return new CheckedListBox
            {
                Bounds = place, CheckOnClick = true, IntegralHeight = false, BackColor = Deep, ForeColor = Text,
                BorderStyle = BorderStyle.FixedSingle
            };
        }

        // Long tip lines are broken at about this many characters.
        public static string Wrap(string text, int width)
        {
            var lines = new List<string>();
            string line = "";
            foreach (string word in text.Split(' '))
            {
                if (line.Length > 0 && line.Length + 1 + word.Length > width)
                {
                    lines.Add(line);
                    line = word;
                }
                else line = line.Length > 0 ? line + " " + word : word;
            }
            lines.Add(line);
            return string.Join("\r\n", lines);
        }
    }
}
