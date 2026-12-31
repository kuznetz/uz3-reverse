REM $DYNAMIC
' MAKEMON - module image of original\ULTIZURK.EXE (window 0x14630..0x15ED0, 6304 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' One SUB make_monsters: condition checks + ON ... GOTO to 5 batch kinds,
' 5 batch creation blocks (batch1..batch5) and 3 GOSUB blocks
' (copy_window_cells, animate_appearance, finish_batch).
' No DIM declarations in the module (prologue is empty): all arrays and scalars
' are declared in GAME, here - COMMON SHARED (like MOUSPREZ/DISK).
DEFINT A-Z

DECLARE SUB make_monsters ()
DECLARE SUB shift_text_block_fwd ()
DECLARE SUB shift_text_block_back ()
DECLARE SUB show_hint_line ()

' --- arrays (declared in GAME) ---
COMMON SHARED g_tile()               ' DGROUP:0050 - tiles 130x480 (2D)
COMMON SHARED g_map()                ' DGROUP:007E - cell map 12x12 (2D)
COMMON SHARED g_cell_x()             ' DGROUP:0108 - screen X of cell
COMMON SHARED g_cell_y()             ' DGROUP:0136 - screen Y of cell
COMMON SHARED monster_sprite1()               ' DGROUP:040E - sprites of kind 1 (130x8)
COMMON SHARED monster_sprite2()               ' DGROUP:043C - sprites of kind 2 (130x8)
COMMON SHARED monster_sprite3()               ' DGROUP:046A - sprites of kind 3 (130x8)
COMMON SHARED monster_sprite4()               ' DGROUP:0498 - sprites of kind 4 (130x8)
COMMON SHARED monster_sprite5()               ' DGROUP:04C6 - sprites of kind 5 (130x8)
COMMON SHARED monster_sprite6()               ' DGROUP:04F4 - sprites of kind 6 (130x8)
COMMON SHARED monster_sprite7()               ' DGROUP:0522 - sprites of kind 7 (130x8)
COMMON SHARED monster_sprite8()               ' DGROUP:0550 - sprites of kind 8 (130x8)
COMMON SHARED monster_sprite9()               ' DGROUP:057E - sprites of kind 9 (130x8)
COMMON SHARED world_x()              ' DGROUP:05AC - screen X of monster p
COMMON SHARED world_y()              ' DGROUP:05DA - screen Y of monster p
COMMON SHARED g_mon_hp()             ' DGROUP:0608 - HP of monster p
COMMON SHARED g_mon_kind()           ' DGROUP:0636 - kind of monster p (1..9)
COMMON SHARED g_mon_dmg()            ' DGROUP:0664 - damage of monster p
COMMON SHARED strip_buf_a()            ' DGROUP:06C0 - byte strip (256)
COMMON SHARED strip_buf_b()            ' DGROUP:06EE - byte strip (256)

' --- scalars ---
COMMON SHARED g_monsters_frozen      ' DGROUP:0BBE
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_view_target_x        ' DGROUP:0BDE
COMMON SHARED g_view_target_y        ' DGROUP:0BE0
COMMON SHARED monsters_unlocked    ' DGROUP:0BE4
COMMON SHARED strip_index       ' DGROUP:0C00
COMMON SHARED g_monsters_active      ' DGROUP:0C08
COMMON SHARED flee_timer           ' DGROUP:0C0A - batch flee_timer
COMMON SHARED batch_size           ' DGROUP:0C0C - number of creatures in batch
COMMON SHARED raft_view        ' DGROUP:0C0E
COMMON SHARED gm_face              ' DGROUP:0C38 (state code)
COMMON SHARED losi_face            ' DGROUP:0C46 (state code)

SUB make_monsters ()
' BC assigns local slots on first use: n -0x16, x -0x18, y -0x1a,
' bs -0x1e, p -0x20, r -0x22, i -0x24, j -0x26, w -0x40, v -0x42, p& -0x3e,
' xx& -0x36, yy& -0x3a, k -0x86, sel -0x9a... (frame 0x86 = 67 slots).
IF g_monsters_active = 1 THEN GOTO done
IF monsters_unlocked = 0 THEN GOTO done
IF raft_view = 1 THEN GOTO done
batch_size = INT(RND(1) * 7) + 1
g_monsters_frozen = 0
ON INT(RND(1) * 5) + 1 GOTO kind1, kind2, kind3, kind4, kind5

' ================= kind 1: map 11..20 =================
kind1:
n = 0
FOR x = 1 TO 11
    FOR y = 1 TO 11
        IF g_map(x, y) > 10 AND g_map(x, y) < 21 THEN n = n + 1
    NEXT y
NEXT x
IF n >= 10 THEN GOTO batch1
GOTO done

' ================= kind 2: map 1..5 =================
kind2:
n = 0
FOR x = 1 TO 11
    FOR y = 1 TO 11
        IF g_map(x, y) > 0 AND g_map(x, y) < 6 AND g_view_target_y > 768 THEN n = n + 1
    NEXT y
NEXT x
IF n >= 10 THEN GOTO batch2
GOTO done

' ================= kind 3: map 73..75 =================
kind3:
n = 0
FOR x = 1 TO 11
    FOR y = 1 TO 11
        IF g_map(x, y) > 72 AND g_map(x, y) < 76 THEN n = n + 1
    NEXT y
NEXT x
IF n >= 10 THEN GOTO batch3
GOTO done

' ================= kind 4: map 209 or 278 =================
kind4:
n = 0
FOR x = 1 TO 11
    FOR y = 1 TO 11
        IF g_map(x, y) = 209 OR g_map(x, y) = 278 THEN n = n + 1
    NEXT y
NEXT x
IF n >= 10 THEN GOTO batch4
GOTO done

' ================= kind 5: map 41 =================
kind5:
n = 0
FOR x = 1 TO 11
    FOR y = 1 TO 11
        IF g_map(x, y) = 41 THEN n = n + 1
    NEXT y
NEXT x
IF n >= 10 THEN GOTO batch5
GOTO done

' ================= batch 1: kinds 1..3, cells 11..20 =================
batch1:
g_monsters_active = 1
flee_timer = 50
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    g_mon_kind(p) = INT(RND(1) * 3) + 1
    IF g_mon_kind(p) = 1 THEN
        g_mon_hp(p) = 40
        g_mon_dmg(p) = 25
    END IF
    IF g_mon_kind(p) = 2 THEN
        g_mon_hp(p) = 15
        g_mon_dmg(p) = 10
    END IF
    IF g_mon_kind(p) = 3 THEN
        g_mon_hp(p) = 30
        g_mon_dmg(p) = 20
    END IF
    r = INT(RND(1) * 8) + 1
    FOR j = 1 TO 8
        FOR i = 1 TO 130
            IF g_mon_kind(p) = 1 THEN g_tile(i, j + bs) = monster_sprite1(i, j)
            IF g_mon_kind(p) = 2 THEN g_tile(i, j + bs) = monster_sprite2(i, j)
            IF g_mon_kind(p) = 3 THEN g_tile(i, j + bs) = monster_sprite3(i, j)
        NEXT i
    NEXT j
NEXT p
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    r = INT(RND(1) * 8 + 1)
retry1:
    x = INT(RND(1) * 11) + 1
    y = INT(RND(1) * 11) + 1
    IF g_map(x, y) < 11 OR g_map(x, y) > 20 THEN GOTO retry1
    world_x(p) = g_view_center_x + x - 1
    world_y(p) = g_view_center_y + y - 1
    IF world_x(p) = g_view_target_x AND world_y(p) = g_view_target_y THEN GOTO retry1
    xx& = world_x(p)
    yy& = world_y(p)
    p& = xx& + (yy& - 1) * 1024
    GET #1, p&, w
    GOSUB copy_window_cells
    v = r + bs
    PUT #1, p&, v
    g_map(x, y) = r + bs
    GOSUB animate_appearance
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, r + bs), PSET
NEXT p
GOSUB finish_batch
GOTO done

' ================= batch 2: kinds 5..7, cells 1..5 =================
batch2:
g_monsters_active = 1
flee_timer = 50
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    g_mon_kind(p) = INT(RND(1) * 3) + 1
    g_mon_kind(p) = g_mon_kind(p) + 4
    IF g_mon_kind(p) = 5 THEN
        g_mon_hp(p) = 200
        g_mon_dmg(p) = 40
    END IF
    IF g_mon_kind(p) = 6 THEN
        g_mon_hp(p) = 500
        g_mon_dmg(p) = 50
    END IF
    IF g_mon_kind(p) = 7 THEN
        g_mon_hp(p) = 300
        g_mon_dmg(p) = 40
    END IF
    r = INT(RND(1) * 8) + 1
    FOR j = 1 TO 8
        FOR i = 1 TO 130
            IF g_mon_kind(p) = 5 THEN g_tile(i, j + bs) = monster_sprite5(i, j)
            IF g_mon_kind(p) = 6 THEN g_tile(i, j + bs) = monster_sprite6(i, j)
            IF g_mon_kind(p) = 7 THEN g_tile(i, j + bs) = monster_sprite7(i, j)
        NEXT i
    NEXT j
NEXT p
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    r = INT(RND(1) * 8 + 1)
retry2:
    x = INT(RND(1) * 11) + 1
    y = INT(RND(1) * 11) + 1
    IF g_map(x, y) < 1 OR g_map(x, y) > 5 THEN GOTO retry2
    world_x(p) = g_view_center_x + x - 1
    world_y(p) = g_view_center_y + y - 1
    IF world_x(p) = g_view_target_x AND world_y(p) = g_view_target_y THEN GOTO retry2
    xx& = world_x(p)
    yy& = world_y(p)
    p& = xx& + (yy& - 1) * 1024
    GET #1, p&, w
    GOSUB copy_window_cells
    v = r + bs
    PUT #1, p&, v
    g_map(x, y) = r + bs
    GOSUB animate_appearance
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, r + bs), PSET
NEXT p
GOSUB finish_batch
GOTO done

' ================= batch 3: kind 4, cells 73..75 =================
batch3:
g_monsters_active = 1
flee_timer = 50
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    g_mon_kind(p) = 4
    g_mon_hp(p) = 500
    g_mon_dmg(p) = 40
    r = INT(RND(1) * 8) + 1
    FOR j = 1 TO 8
        FOR i = 1 TO 130
            IF g_mon_kind(p) = 4 THEN g_tile(i, j + bs) = monster_sprite4(i, j)
        NEXT i
    NEXT j
NEXT p
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    r = INT(RND(1) * 8 + 1)
retry3:
    x = INT(RND(1) * 11) + 1
    y = INT(RND(1) * 11) + 1
    IF g_map(x, y) < 73 OR g_map(x, y) > 75 THEN GOTO retry3
    world_x(p) = g_view_center_x + x - 1
    world_y(p) = g_view_center_y + y - 1
    IF world_x(p) = g_view_target_x AND world_y(p) = g_view_target_y THEN GOTO retry3
    xx& = world_x(p)
    yy& = world_y(p)
    p& = xx& + (yy& - 1) * 1024
    GET #1, p&, w
    GOSUB copy_window_cells
    v = r + bs
    PUT #1, p&, v
    g_map(x, y) = r + bs
    GOSUB animate_appearance
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, r + bs), PSET
NEXT p
GOSUB finish_batch
GOTO done

' ================= batch 4: kind 8, cells 209/278 =================
batch4:
g_monsters_active = 1
flee_timer = 50
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    g_mon_kind(p) = 8
    g_mon_hp(p) = 150
    g_mon_dmg(p) = 45
    r = INT(RND(1) * 8) + 1
    FOR j = 1 TO 8
        FOR i = 1 TO 130
            IF g_mon_kind(p) = 8 THEN g_tile(i, j + bs) = monster_sprite8(i, j)
        NEXT i
    NEXT j
NEXT p
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    r = INT(RND(1) * 8 + 1)
retry4:
    x = INT(RND(1) * 11) + 1
    y = INT(RND(1) * 11) + 1
    IF g_map(x, y) <> 209 AND g_map(x, y) <> 278 THEN GOTO retry4
    world_x(p) = g_view_center_x + x - 1
    world_y(p) = g_view_center_y + y - 1
    IF world_x(p) = g_view_target_x AND world_y(p) = g_view_target_y THEN GOTO retry4
    xx& = world_x(p)
    yy& = world_y(p)
    p& = xx& + (yy& - 1) * 1024
    GET #1, p&, w
    GOSUB copy_window_cells
    v = r + bs
    PUT #1, p&, v
    g_map(x, y) = r + bs
    GOSUB animate_appearance
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, r + bs), PSET
NEXT p
GOSUB finish_batch
GOTO done

' ================= batch 5: kind 9, cell 41 =================
batch5:
g_monsters_active = 1
flee_timer = 50
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    g_mon_kind(p) = 9
    g_mon_hp(p) = 90
    g_mon_dmg(p) = 30
    r = INT(RND(1) * 8) + 1
    FOR j = 1 TO 8
        FOR i = 1 TO 130
            IF g_mon_kind(p) = 9 THEN g_tile(i, j + bs) = monster_sprite9(i, j)
        NEXT i
    NEXT j
NEXT p
FOR p = 1 TO batch_size
    bs = p * 10 + 400
    r = INT(RND(1) * 8 + 1)
retry5:
    x = INT(RND(1) * 11) + 1
    y = INT(RND(1) * 11) + 1
    IF g_map(x, y) <> 41 THEN GOTO retry5
    world_x(p) = g_view_center_x + x - 1
    world_y(p) = g_view_center_y + y - 1
    IF world_x(p) = g_view_target_x AND world_y(p) = g_view_target_y THEN GOTO retry5
    xx& = world_x(p)
    yy& = world_y(p)
    p& = xx& + (yy& - 1) * 1024
    GET #1, p&, w
    GOSUB copy_window_cells
    v = r + bs
    PUT #1, p&, v
    g_map(x, y) = r + bs
    GOSUB animate_appearance
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, r + bs), PSET
NEXT p
GOSUB finish_batch
GOTO done

' ================= build monster sprite with cell background =================
' Builds g_tile(3..130, r+bs) columns in the 256-byte strip strip_buf_a,
' replaces color &H53 with bytes of the w cell column, writes the result into
' g_tile(3..130, p + &H19A) via POKE.
copy_window_cells:
strip_index = -1
DEF SEG = VARSEG(g_tile(1, r + bs))
FOR i = 3 TO 130
    strip_index = strip_index + 2
    strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(i, r + bs)))
    strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(i, r + bs)) + 1)
NEXT i
strip_index = -1
DEF SEG = VARSEG(g_tile(1, w))
FOR i = 3 TO 130
    strip_index = strip_index + 2
    strip_buf_b(strip_index) = PEEK(VARPTR(g_tile(i, w)))
    strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(i, w)) + 1)
NEXT i
DEF SEG
FOR k = 1 TO 256
    IF strip_buf_a(k) = &H53 THEN strip_buf_a(k) = strip_buf_b(k)
NEXT k
k = 2
DEF SEG = VARSEG(g_tile(1, p + &H19A))
FOR strip_index = 1 TO 255 STEP 2
    k = k + 1
    POKE VARPTR(g_tile(k, r + bs)), strip_buf_a(strip_index)
    POKE VARPTR(g_tile(k, r + bs)) + 1, strip_buf_a(strip_index + 1)
NEXT strip_index
DEF SEG
RETURN

' ================= monster appearance animation =================
animate_appearance:
FOR a = 1 TO 12
    f = INT(RND(1) * 4000) + 3000
    FOR t = 1 TO 2
        px = g_cell_x(x) + INT(RND(1) * 15 + 1)
        py = g_cell_y(y) + INT(RND(1) * 15 + 1)
        col = INT(RND(1) * 256)
        PSET (px, py), col
    NEXT t
    SOUND f, .6
    SOUND 12000, .5
NEXT a
RETURN

' ================= end of creature batch =================
finish_batch:
IF gm_face = 1 THEN
    gm_face = 8
    CLOSE #2
    shift_text_block_fwd
END IF
IF losi_face <> 1 THEN RETURN
losi_face = 8
CLOSE #2
shift_text_block_back
show_hint_line
sel = INT(RND(1) * 2 + 1)
IF sel = 1 THEN
    COLOR 200
ELSE
    COLOR 19
END IF
IF sel = 1 THEN PRINT "Guildmaster! Prepare for battle!";
IF sel = 2 THEN PRINT "Stand behind me, Losi!";
RETURN

done:
END SUB
