#!/usr/bin/env python3
"""Makes the game data files of the addon checker from a clone of the game's own UI code.

    git clone --depth 1 -b live https://github.com/esoui/esoui.git /tmp/esoui
    python3 tools/build_names.py /tmp/esoui

Writes into AddonChecker/:
  game-names.txt    every global name the game has: documented functions, constants and events, and the
                    globals its own Lua and XML make. First line "# api <number>".
  game-methods.txt  method and field names on the game's objects (documented and in its source).
  game-returns.txt  game functions whose first answer is never nil and not a true/false.
Run it after every game update, then raise "names" and "api" in AddonChecker/version.json.
tools/extra-names.txt holds names the game has that this scan misses (one per line).
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "AddonChecker")


def read(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        return f.read()


def from_docs(root, names, methods, returns):
    lines = read(os.path.join(root, "ESOUIDocumentation.txt")).split("\n")
    api, section = None, None
    for i, line in enumerate(lines):
        m = re.match(r"h1\. ESO UI Documentation for API Version (\d+)", line)
        if m:
            api = int(m.group(1))
        if line.startswith("h2. "):
            section = line[4:].strip()
            continue
        m = re.match(r"^\* ([A-Za-z_]\w*)", line)
        if not m or line.startswith("* *"):
            continue
        name = m.group(1)
        if section in ("VM Functions", "Global Variables", "Game API", "Events"):
            names.add(name)
        elif section == "Object API":
            methods.add(name)
        if section in ("VM Functions", "Game API") and "(" in line:
            after = lines[i + 1] if i + 1 < len(lines) else ""
            if after.startswith("** _Returns:_"):
                first = after.split(",")[0]
                if ":nilable" not in first and not first.startswith("** _Returns:_ *bool*"):
                    returns.add(name)
    return api


TOP_SET = re.compile(r"^([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*=(?!=)")
ANY_SET = re.compile(r"^\s*([A-Z_][A-Za-z0-9_]*)\s*=(?!=)", re.M)
FUNC = re.compile(r"^\s*function\s+([A-Za-z_]\w*)\s*[.:(]", re.M)
METHOD = re.compile(r"function\s+[A-Za-z_][\w.]*[.:]([A-Za-z_]\w*)\s*\(")
FIELD_FN = re.compile(r"^\s*[A-Za-z_][\w.]*\.([A-Za-z_]\w*)\s*=\s*function", re.M)
LOCAL = re.compile(r"\blocal\s+(?:function\s+)?([A-Za-z_]\w*)")
STRING_ID = re.compile(r"(?:SafeAddString|ZO_CreateStringId|SafeAddVersion)\(\s*\"?([A-Za-z_]\w*)")
XML_NAME = re.compile(r"\sname=\"([A-Za-z_]\w*)\"")
WORD = re.compile(r"\b[A-Za-z_]\w*\b")


def from_source(root, names, methods):
    for base, _, files in os.walk(os.path.join(root, "esoui")):
        for f in files:
            if not f.endswith((".lua", ".xml")):
                continue
            text = read(os.path.join(base, f))
            if f.endswith(".xml"):
                names.update(XML_NAME.findall(text))
                continue
            local = set(LOCAL.findall(text))
            for line in text.split("\n"):
                m = TOP_SET.match(line)
                if m:
                    names.update(n.strip() for n in m.group(1).split(","))
            names.update(n for n in ANY_SET.findall(text) if n not in local)
            names.update(FUNC.findall(text))
            names.update(STRING_ID.findall(text))
            methods.update(METHOD.findall(text))
            methods.update(FIELD_FN.findall(text))
            for w in WORD.findall(text):
                if (w.isupper() and len(w) > 2) or w.startswith("ZO_"):
                    names.add(w)


def write(name, api, items, note):
    with open(os.path.join(OUT, name), "w", encoding="utf-8", newline="\n") as f:
        f.write("# api %d\n# %s\n" % (api, note))
        f.write("\n".join(sorted(items)) + "\n")


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "/tmp/esoui"
    names, methods, returns = set(), set(), set()
    api = from_docs(root, names, methods, returns)
    from_source(root, names, methods)
    names.update(read(os.path.join(HERE, "extra-names.txt")).split())
    write("game-names.txt", api, names, "Global names the game has. Made by tools/build_names.py from the game's own UI code.")
    write("game-methods.txt", api, methods, "Method and field names on the game's objects. Made by tools/build_names.py.")
    write("game-returns.txt", api, returns,
          "Game functions whose first answer is never nil and not true/false. Made by tools/build_names.py.")
    print("api %d: %d names, %d methods, %d functions that always answer" % (api, len(names), len(methods), len(returns)))


if __name__ == "__main__":
    main()
