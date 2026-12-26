#!/usr/bin/env python3
"""Texts of Fury's Addon Checker in game (folder FurysQualityOfLifeChecker), in all 7 languages.

  python3 tools/checker_texts.py build    writes FurysQualityOfLifeChecker/lang/*.lua
  python3 tools/checker_texts.py check    exit 1 when a text is missing or extra, a {1} or %s differs,
                                          or a lang file is not what build writes

English: tools/checker-texts/en.json (the window) and AddonChecker/rules.json (name, found, why and fix of
each rule). Other languages: tools/checker-texts/<lang>.json = {"window": {key: text},
"rules": {rule id: {"name", "found", "why", "fix"}}}. A new or changed rule needs all six files.
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEXTS = os.path.join(ROOT, 'tools', 'checker-texts')
RULES = os.path.join(ROOT, 'AddonChecker', 'rules.json')
LANG = os.path.join(ROOT, 'FurysQualityOfLifeChecker', 'lang')
ADDON = 'FurysQualityOfLifeChecker'
LANGS = ['de', 'fr', 'es', 'ru', 'jp', 'zh']
NAMES = {'de': 'German', 'fr': 'French', 'es': 'Spanish', 'ru': 'Russian', 'jp': 'Japanese', 'zh': 'Chinese'}
FIELDS = ['name', 'found', 'why', 'fix']

HEAD_EN = """-- Fury's Addon Checker: every text players see, in English. The manifest loads this file first, then
-- lang/$(language).lua, which replaces texts for German, French, ... lang/en.lua stays empty on purpose.
-- Made by tools/checker_texts.py on GitHub from tools/checker-texts/en.json and AddonChecker/rules.json:
-- change those and run the tool, not this file.
"""
HEAD_TR = """-- Fury's Addon Checker: %s texts. Each line replaces the English text in lang/strings.lua.
-- Made by tools/checker_texts.py on GitHub from tools/checker-texts/%s.json. Better wording is welcome.
"""
EN_STUB = """-- Fury's Addon Checker: English needs nothing here. The English texts are in lang/strings.lua, which
-- the manifest loads for every language. This file only exists because the game loads lang/$(language).lua.
"""


def load(path):
    with open(path, encoding='utf-8-sig') as f:
        return json.load(f)


def rule_key(rule_id, field):
    return 'R_' + rule_id.upper().replace('-', '_') + '_' + field.upper()


def in_label(text):
    """A rule's text as a label needs it: the game reads a single | as the start of a color or picture."""
    return text.replace('|', '||')


def english():
    texts = dict(load(os.path.join(TEXTS, 'en.json')))
    order = list(texts)
    for rule in load(RULES)['rules']:
        for field in FIELDS:
            key = rule_key(rule['id'], field)
            texts[key] = in_label(rule[field])
            order.append(key)
    return texts, order


def translated(lang):
    data = load(os.path.join(TEXTS, lang + '.json'))
    texts = dict(data.get('window', {}))
    for rule_id, fields in data.get('rules', {}).items():
        for field, text in fields.items():
            texts[rule_key(rule_id, field)] = in_label(text)
    return texts


def slots(text):
    return sorted(re.findall(r'\{\d\}', text)), re.findall(r'%[-\d.]*[sdifxXgq%]', text)


def problems(en, tr, lang):
    out = []
    for key in en:
        if key not in tr:
            out.append('%s: %s is missing' % (lang, key))
            continue
        text = tr[key]
        if not text.strip():
            out.append('%s: %s is empty' % (lang, key))
        if '\t' in text:
            out.append('%s: %s has a tab' % (lang, key))
        if slots(en[key]) != slots(text):
            out.append('%s: %s has %s, English has %s' % (lang, key, slots(text), slots(en[key])))
    for key in tr:
        if key not in en:
            out.append('%s: %s is not an English text (a rule id that is gone?)' % (lang, key))
    return out


def lua_string(text):
    return '"' + text.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'


def lua_file(head, texts, order):
    lines = [head, 'LibFury:AddTexts("%s", {' % ADDON]
    for key in order:
        lines.append('%s = %s,' % (key, lua_string(texts[key])))
    lines.append('})')
    return '\n'.join(lines) + '\n'


def files():
    en, order = english()
    made = {'strings.lua': lua_file(HEAD_EN, en, order), 'en.lua': EN_STUB}
    bad = []
    for lang in LANGS:
        tr = translated(lang)
        bad += problems(en, tr, lang)
        made[lang + '.lua'] = lua_file(HEAD_TR % (NAMES[lang], lang), tr, [k for k in order if k in tr])
    return made, bad


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ('build', 'check'):
        raise SystemExit(__doc__)
    made, bad = files()
    if sys.argv[1] == 'build':
        if bad:
            raise SystemExit('\n'.join(bad + ['NOT WRITTEN: fix the texts first.']))
        os.makedirs(LANG, exist_ok=True)
        for name, text in made.items():
            with open(os.path.join(LANG, name), 'w', encoding='utf-8', newline='\n') as f:
                f.write(text)
        print('wrote %d files in %s' % (len(made), LANG))
        return
    for name, text in made.items():
        path = os.path.join(LANG, name)
        if not os.path.exists(path):
            bad.append('lang/%s is missing: run build' % name)
        elif open(path, encoding='utf-8').read() != text:
            bad.append('lang/%s is not what build writes: run build' % name)
    print('\n'.join(bad) if bad else 'checker texts OK: %d texts in 7 languages' % len(english()[1]))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
