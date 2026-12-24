#!/usr/bin/env python3
"""Makes downloads/FurysAddonChecker.zip from the AddonChecker folder, without its tests.

    python3 tools/build_zip.py

The zip holds one folder, FurysAddonChecker/, so unzipping it gives a folder with the helper inside.
Every entry gets the same fixed date, so the zip only changes when a file in it changes.
The helper's tests (tests/run.ps1) fail when the zip is older than the folder.
"""
import os
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, 'AddonChecker')
TARGET = os.path.join(ROOT, 'downloads', 'FurysAddonChecker.zip')
TOP = 'FurysAddonChecker'
WHEN = (2026, 12, 24, 0, 0, 0)


def files():
    """(path on disk, name in the zip) for every file that goes in, A to Z, folders after files."""
    for folder, dirs, names in os.walk(SOURCE):
        rel = os.path.relpath(folder, SOURCE)
        parts = [] if rel == '.' else rel.split(os.sep)
        keep = []
        for d in sorted(dirs):
            if d.startswith('.') or d == '__pycache__' or (not parts and d == 'tests'):
                continue
            keep.append(d)
        dirs[:] = keep
        for name in sorted(names):
            if name.startswith('.'):
                continue
            yield os.path.join(folder, name), '/'.join([TOP] + parts + [name])


def main():
    os.makedirs(os.path.dirname(TARGET), exist_ok=True)
    tmp = TARGET + '.tmp'
    count = 0
    with zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as z:
        for path, name in files():
            with open(path, 'rb') as f:
                data = f.read()
            # Windows runs a .cmd file line by line; with bare line feeds its jumps can go wrong.
            if name.endswith('.cmd') and data.replace(b'\r\n', b'').count(b'\n'):
                os.remove(tmp)
                sys.exit(name + ' must have Windows line endings (CR LF)')
            info = zipfile.ZipInfo(name, WHEN)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            z.writestr(info, data, compresslevel=9)
            count += 1
    os.replace(tmp, TARGET)
    print('%s: %d files, %s bytes' % (os.path.relpath(TARGET, ROOT), count, format(os.path.getsize(TARGET), ',')))


if __name__ == '__main__':
    main()
