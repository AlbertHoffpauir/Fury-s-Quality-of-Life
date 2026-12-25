# Fury's Addon Checker as one .exe (test)

A test build, not a release. The released helper is the script version in [AddonChecker](../AddonChecker).
Same window, same rules, same results: both are built from `AddonChecker/FurysAddonCheckerEngine.cs` and
`AddonChecker/rules.json`.

- It only reads addon files, never changes them and never runs them.
- It never goes online and starts no program out of sight.
- It writes its settings and log in `%LOCALAPPDATA%\Fury's Addon Checker`, a fix list where you save one, and
  the results file for the in-game part of Quality of Life when that is installed.
- It needs nothing installed: it uses the .NET Framework 4.8 that Windows 10 and 11 come with.

Build it yourself with the .NET SDK 8 or newer, on any system:

    cd AddonCheckerExe
    dotnet build -c Release -o out

The files in `test-download/` were built this way. The signed ones carry a signature on top of the same program.
