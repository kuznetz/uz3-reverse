# Ultizurk III: The Guildmaster's Quest (v1.3) - Byte-Accurate Decompilation

Byte-for-byte matching source code restoration of the 1993 MS-DOS RPG **Ultizurk III: The Guildmaster's Quest (v1.3)**.

## Build Environment & Toolchains

To achieve a 100% byte-identical binary match with the original release executables, the project uses the exact original 16-bit MS-DOS compilers and linkers:

### Game Menu (`UZ3.EXE`)
* **Compiler:** Microsoft Visual Basic for DOS Compiler, Professional Edition, Version 1.00 (1992) (`BC.EXE`)
* **Linker:** Microsoft Segmented Executable Linker Version 5.31.009 (`LINK.EXE`)
* **Runtime Library:** `VBDCL10E.LIB`
* **Compiler Flags:** `/O /FPi /S /E /X /Ah /C:512`
* **Status:** 100%

### Main Game (`ULTIZURK.EXE`)
* **Compiler:** Microsoft Visual Basic for DOS Compiler, Professional Edition, Version 1.00 (1992) (`BC.EXE`)
* **Linker:** Microsoft Segmented Executable Linker Version 5.31.009 (`LINK.EXE`)
* **Runtime Library:** `VBDCL10E.LIB`
* **Compiler Flags:** `/O /FPi /S /E /X /Ah /C:512`
* **Status:** 99.9%

### Intro Renderer (`PRNTTITL.EXE`)
* **Compiler:** Borland C++ 3.0 (`BCC.EXE`)
* **Linker:** Turbo Link Version 5.0 (`TLINK.EXE`)
* **Graphics:** Borland Graphics Interface (BGI) with embedded `EGAVGA.BGI` driver and `GOTH.CHR` font
* **Status:** **Not reversed**. Only CPP text extractor from EXE
Program is too simple, it only outputs some pages of text.

## Verification

Every compiled executable is verified against the original v1.3 freeware release (`uz3v13.zip`) using byte-by-byte diffing to ensure zero divergence in code, data segments, and MZ headers.

* **Original Freeware Archive:** Available on [DOS Games Archive](https://www.dosgamesarchive.com/download/ultizurk-iii-the-guildmasters-quest) and [My Abandonware](https://www.myabandonware.com/game/ultizurk-iii-the-guildmaster-s-quest-bvl).

## Disclaimer

Ultizurk III: The Guildmaster's Quest was created by Robert J. Deutsch (Dr. Dungeon) and officially released into the public domain / as freeware in 2012. This reconstructed source code repository is provided strictly for educational, archival, and preservation purposes.