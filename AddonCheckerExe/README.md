# Fury's QoL Addon Toolset: the Windows program

The source of `FurysAddonChecker.exe`. How to get it and use it: [AddonChecker](../AddonChecker/README.md).
The checks and the rules are the ones in that folder, `FurysAddonCheckerEngine.cs`, the `Checks*.cs` files and
`rules.json`, so the program and the script version always find the same things.

- It only reads addon files, never changes them and never runs them.
- It never goes online and starts no program out of sight.
- It writes its settings and log in `%LOCALAPPDATA%\Fury's Addon Checker`, a fix list where you save one, and
  the results file for the in-game part of Quality of Life when that is installed.
- It needs nothing installed: it uses the .NET Framework 4.8 that Windows 10 and 11 come with.

Build it yourself with the .NET SDK 8 or newer, on any system:

    cd AddonCheckerExe
    dotnet build -c Release -o out

Building the same source again gives the same program, byte for byte (with the same SDK version; the released
one was built with SDK 8.0.134).
