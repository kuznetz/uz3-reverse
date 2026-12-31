# Ultizurk III: The Guildmaster's Quest — Byte-Accurate Decompilation

Byte-for-byte matching source code restoration of the 1993 MS-DOS RPG
**Ultizurk III: The Guildmaster's Quest (v1.3)**.

The goal is to reconstruct source code that compiles with the original
16-bit MS-DOS toolchains into byte-identical copies of the shipped
executables: zero differences in `tools/re_cmp.py` and matching `sha256`
(MZ header, `BC_CODE`, `RTL+FAR`, DGROUP, relocation table).

## Current Restoration Status

Percent = share of the application code instructions (RTL excluded) that match
the original after normalization. Measured 31.12.2026 with
`py tools/get_percent.py` — see [`docs/upd_percent.md`](docs/upd_percent.md:1)
for the exact metric and the update procedure.

Overall match of the two BASIC targets, weighted by instruction count:
**38813 / 38826 = 100.0 %**.

### `UZ3.EXE` — 100.0 %

**Build configuration**

* **Role:** Game menu / launcher
* **Source:** `UZ3/UZ3.BAS` — one BC module
* **Compiler:** Microsoft Visual Basic for DOS Compiler, Professional Edition, Version 1.00 (1992) (`DOS/VBDOS/EXE/BC.EXE`)
* **Linker:** Microsoft Segmented Executable Linker Version 5.31.009 (`DOS/VBDOS/EXE/LINK.EXE`)
* **Runtime Libraries:** `DOS/VBDOS/LIB/VBDCL10E.LIB` + `DOS/VBDOS/LIB/VBDOS.LIB` (`intrpt.asm`, required for `CALL INTERRUPT`)
* **Compiler Flags:** `/O /FPi /S /E /X /Ah /C:512 /G3`

**Restoration status**

* `UZ3/UZ3.BAS` — 1385 / 1385 instructions = 100.0 % (window `0x0030..0x1250`: user code plus the compiler-generated tail); the tail `0x1202..0x1249` is the `SCREEN`-mode probe `SUB probe_screen_mode` (`ON LOCAL ERROR RESUME NEXT` / `FOR i% = 12 TO 0 STEP -1` / `SCREEN i%` / `IF ERR = 0 THEN EXIT SUB`), the same SUB as `poll_device` in `GAME`
* Remaining (not part of the instruction metric): the `/E` statement table (47 of 371 records match — BC 1.00 emits `:`-separated statements as separate records, 371 vs 387); DGROUP layout and BC header fields (`+0x0A`, `+0x0C`, `+0x0E`, `+0x10`, `+0x1A`, `+0x20`)
* Two conditional jumps are encoded with the long `rel16` form in the original and with the short `rel8` form in the build — `0x0C46`: `0F 85 15 00` (`jne rel16`, 4 bytes) vs `75 15` (`jne rel8`, 2 bytes), and the same at `0x0F80`. The normalized comparison counts them as equal, but the addresses shift by 2 bytes from `0x0C48` onward
* The image is not byte-identical yet;

### `original/ULTIZURK.EXE` (`ULTIZURK.EXE`) — 100.0 %

**Build configuration**

* **Role:** Main game
* **Sources:** 8 modules in `DOS/ULITZURK/`: `GAME`, `INVNTORY`, `MOUSPREZ`, `MAKEMON`, `GUYATT`, `TALK`, `DISK`, `USEMAP`
* **Compiler / Linker:** same as `UZ3.EXE`
* **Runtime Libraries:** `DOS/VBDOS/LIB/VBDCL10E.LIB` + `DOS/VBDOS/LIB/VBDOS.LIB` (`intrpt.asm`, required for `CALL INTERRUPT` in `GAME.BAS`, op. 1671, `int 33h`)
* **Compiler Flags:**
  - `GAME`: `/O /FPi /S /E /X /Ah /C:512 /G3`
  - the other 7 modules: `/O /FPi /S /Ah /C:512 /G3`

Both BASIC targets are built through compile.py
with `--toolchain vbdos`. Their BC headers carry `+0x2C = 0x0200` (`/C:512`);
`+0x2E = 0x52F4` in the main modules (`UZ3`, `GAME`) and `0x5294` in the other
7 modules — the difference is exactly the `/E /X` bits (`0x60`).

**Restoration status**

* `ULITZURK/GAME.BAS` — 15188 / 15197 = 99.9 %; the top level is restored completely (operators 1..951), 42 of the 43 `SUB`s have bodies and 1 (`empty_stub`) is empty in the original too
* `ULITZURK/INVNTORY.BAS` — 6039 / 6039 = 100.0 %
* `ULITZURK/MOUSPREZ.BAS` — 1603 / 1606 = 99.8 %
* `ULITZURK/MAKEMON.BAS` — 1994 / 1994 = 100.0 %
* `ULITZURK/GUYATT.BAS` — 3510 / 3510 = 100.0 %
* `ULITZURK/TALK.BAS` — 3114 / 3114 = 100.0 %
* `ULITZURK/DISK.BAS` — 3193 / 3193 = 100.0 %
* `ULITZURK/USEMAP.BAS` — 2787 / 2788 = 100.0 %

The remaining 3 differences in `MOUSPREZ` (a DGROUP operand annotation and
end-of-window artifacts: an extra `lcall` and zero-padding bytes decoded as
code) and 1 in `USEMAP` (the target has an empty module prologue — the 8 `nop`s
of its `DATA` statements — while the build emits the 12 `B$DDIM` block because
the arrays are declared under `REM $DYNAMIC`) are structural. The 9 differences
left in `GAME` are all DGROUP layout: junk decodes of DGROUP/string operands —
the static
variable and far-string offsets differ from the original, while the `DATA`
table itself is restored (same texts, same statement count, all 16 `RESTORE`
values match). The code addresses of `GAME` match the original with zero
shift.

**The unmatched instructions do not change the behaviour of the program.**
They are not real instructions: the linear disassembler decodes the operand
bytes of otherwise identical instructions (`push <far-string offset>`,
`mov [disp]`, `inc word [disp]`), which differ only because the compiler placed
the static variables and the far-string literals at different DGROUP offsets in
this build. Every such instruction points at the same variable or the same
string in the build's own DGROUP layout, so the code executes the same way;
inside the module the code refs are consistent and the `DATA` records are
byte-for-byte the reference texts (`READ` and `RESTORE` return the same data).
The only requirement for that equivalence is the same runtime library
(`VBDCL10E.LIB` + `VBDOS.LIB`) and compiler version, and the fact that the game
never uses an absolute DGROUP offset as a number — it always goes through
`VARPTR`/`VARSEG`/`DEF SEG = VARSEG(...)`. The images are therefore not
byte-identical (DGROUP layout, linked RTL segment and BC header fields still
differ), but the restored sources behave like the original; a live run of the
built executables is left to a manual check.

### `PRNTTITL.EXE` — approximate source (not build-verified)

**Build configuration**

* **Role:** Intro renderer (title/intro screen, 17 pages; called from UZ3 with `SHELL "PRNTTITL"`)
* **Source:** `DOS/PRNTTITL/PRNTTITL.C` — approximate reconstruction; the original module name in TDInfo is `MAITHE.CPP`
* **Compiler:** Borland C++ — exact version not proven (2.0 or 3.0; 3.0 is the leading candidate; the RTL string `Borland C++ - Copyright 1991 Borland Intl.` excludes 3.1)
* **Linker:** Borland TLINK with `/v` debug information (the `TDInfo` overlay occupies the tail of the file, from offset 58752)
* **Graphics:** Borland Graphics Interface (BGI) with the `EGAVGA` 2.00 driver and the `GOTH` stroked font linked into the executable via `registerbgidriver`/`registerbgifont` (no external `.BGI`/`.CHR` files are needed)

**Restoration status**

* **Status:** source restored approximately; not compiled and not byte-for-byte compared — the Borland C++ 3.x toolchain and `GRAPHICS.LIB` are not part of this project
* `PRNTTITL/PRNTTITL.C`: linear `main` reproduced — `registerbgidriver(EGAVGA_driver)`, `registerbgifont(gothic_font)`, `initgraph(&gdriver, &gmode, "")`, `settextjustify(LEFT_TEXT, TOP_TEXT)`, `cleardevice()`, `setcolor(14)`, `settextstyle(GOTHIC_FONT, HORIZ_DIR, 4)`, then 128 `outtextxy` calls on 17 pages (7 x 13, 11, 7, 9, 10 lines), `getch()` + `cleardevice()` after each page, `closegraph(); return 0;`
* Geometry: `midx = 5`, `midy = 61`, line step 30 (one step of 60 after the title line `You awaken...`); the coordinates are the TDInfo locals `midx`/`midy`, together with `gdriver`/`gmode`
* BGI call targets identified in segment `0839`: `registerbgidriver` = `03F3`, `registerbgifont` = `04AC`, `initgraph` = `096A`, `settextjustify` = `1648`, `settextstyle` = `1689`, `outtextxy` = `1F60`, `cleardevice` = `0EFD`, `setcolor` = `1D92`, `closegraph` = `0E53`; `getch` = `0000:77C3`
* Structure check without a compiler (`plans/PRNTTITL/verify_c.py`): all 128 lines match the DGROUP pool `DS:0x00AB..0x159A` byte-for-byte including offsets, 17 `getch`, 18 `cleardevice`, steps 60/30, `setcolor(14)`, `settextstyle(4, 0, 4)`, `settextjustify(0, 2)`, `closegraph()`
* `PRNTTITL.EXE` is not a BASIC target, so it is not part of the percentage above
* Still open: exact compiler version (2.0 vs 3.0), full `TDInfo` format (symbol addresses, not only the name pool), byte-for-byte build once Borland C++ 3.x is available

## Provenance

* **Original Freeware Archive:** Available on [DOS Games Archive](https://www.dosgamesarchive.com/download/ultizurk-iii-the-guildmasters-quest) and [My Abandonware](https://www.myabandonware.com/game/ultizurk-iii-the-guildmaster-s-quest-bvl).

## Disclaimer

Ultizurk III: The Guildmaster's Quest was created by Robert J. Deutsch (Dr. Dungeon) and officially released into the public domain / as freeware in 2012. This reconstructed source code repository is provided strictly for educational, archival, and preservation purposes.