REM $DYNAMIC
' GUYATT - module image of original\ULTIZURK.EXE (window 0x15ED0..0x18C10, 11584 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' Two SUBs: attack_main (frame 0xa2, 2 string locals) and
' shift_region_melee (frame 0x42, 1 string local). GOSUB block
' refresh_tiles (0x178DB..0x17A67) - inside attack_main.
' No DIM declarations in the module: all arrays and scalars are declared in GAME,
' here - COMMON SHARED (like MOUSPREZ/DISK/MAKEMON).
DEFINT A-Z

DECLARE SUB attack_main ()
DECLARE SUB shift_region_melee ()
DECLARE SUB update_clock_line ()
DECLARE SUB show_hint_line ()
DECLARE SUB clear_window_clock ()
DECLARE SUB scan_map_cells ()
DECLARE SUB draw_cells_batch ()
DECLARE SUB build_sprite_frames ()
DECLARE SUB shift_text_block_fwd ()
DECLARE SUB shift_text_block_back ()
DECLARE SUB text_block_mode3 (a, b, c, d)

' --- arrays (declared in GAME) ---
COMMON SHARED g_tile()               ' DGROUP:0050 - tiles 130x480 (2D)
COMMON SHARED g_map()                ' DGROUP:007E - map 12x12 (2D)
COMMON SHARED marker_buf()         ' DGROUP:00DA - marker buffer (1D)
COMMON SHARED g_cell_x()             ' DGROUP:0108 - screen X of cell 11x11
COMMON SHARED g_cell_y()             ' DGROUP:0136 - screen Y of cell 11x11
COMMON SHARED g_tilemap()            ' DGROUP:036E - tileset tile table (2D)
COMMON SHARED g_move_tiles()         ' DGROUP:03D8 - movement frames for 4 directions (2D)
COMMON SHARED world_x()              ' DGROUP:05AC - screen X of monster p
COMMON SHARED world_y()              ' DGROUP:05DA - screen Y of monster p
COMMON SHARED g_mon_hp()             ' DGROUP:0608 - HP of monster p
COMMON SHARED g_mon_kind()           ' DGROUP:0636 - kind of monster p
COMMON SHARED g_mon_dmg()            ' DGROUP:0664 - damage of monster p
COMMON SHARED strip_buf_a()            ' DGROUP:06C0 - byte strip (256)
COMMON SHARED strip_buf_b()            ' DGROUP:06EE - byte strip (256)
COMMON SHARED g_screen_tiles()       ' DGROUP:09A0 - PUT buffer (2D)
COMMON SHARED g_cell_scr_x()         ' DGROUP:09CE - screen X of cell (1D)
COMMON SHARED g_cell_scr_y()         ' DGROUP:09FC - screen Y of cell (1D)
COMMON SHARED g_gm_equip$()          ' DGROUP:0B1A - items (2D, strings)
COMMON SHARED g_losi_equip$()        ' DGROUP:0B48 - inventory (2D, strings)

' --- SINGLE ---
COMMON SHARED g_strike_x!            ' DGROUP:0406 - current X of projectile (SINGLE)
COMMON SHARED g_strike_y!            ' DGROUP:040A - current Y of projectile (SINGLE)

' --- scalars ---
COMMON SHARED cursor_hit_y         ' DGROUP:039C
COMMON SHARED cursor_hit_x        ' DGROUP:039E
COMMON SHARED cursor_y           ' DGROUP:03A0
COMMON SHARED cursor_x          ' DGROUP:03A2
COMMON SHARED view_cell_code         ' DGROUP:0B96
COMMON SHARED player_frame              ' DGROUP:0BB4
COMMON SHARED g_monsters_frozen      ' DGROUP:0BBE
COMMON SHARED cursor_shape         ' DGROUP:0BCC
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_view_cell_src_x      ' DGROUP:0BEA
COMMON SHARED g_view_cell_src_y      ' DGROUP:0BEC
COMMON SHARED step_frame_tile       ' DGROUP:0BF6
COMMON SHARED g_win_copy_index       ' DGROUP:0C00
COMMON SHARED attack_gm            ' DGROUP:0C02
COMMON SHARED attack_losi          ' DGROUP:0C04
COMMON SHARED g_monsters_active      ' DGROUP:0C08
COMMON SHARED g_const_401            ' DGROUP:0C1C
COMMON SHARED g_gm_mana              ' DGROUP:0C34 - "mana" (5 per spell)
COMMON SHARED g_gm_kills             ' DGROUP:0C36
COMMON SHARED gm_face              ' DGROUP:0C38 - panel state code
COMMON SHARED g_losi_mana            ' DGROUP:0C42 - second counter (5 per spell)
COMMON SHARED g_losi_kills           ' DGROUP:0C44
COMMON SHARED losi_face            ' DGROUP:0C46 - dialog state
COMMON SHARED g_gm_mana_max          ' DGROUP:0C4C - counter limit
COMMON SHARED g_shot_frame           ' DGROUP:0C58
COMMON SHARED g_write_seg_selector   ' DGROUP:39D5 - segment for es in PEEK/POKE
COMMON SHARED kWalkCells          ' DGROUP:0A86 - list of cell codes (string)

' ============================================================ attack_main
' Body blGUYATT_attack_main (0x15F19..0x178DB, 6594 B, 1984 instructions).
' Frame 0xa2 (81 slots), 2 string locals (s$, t$).
SUB attack_main
PUT (g_cell_scr_x(9), g_cell_scr_y(9)), g_screen_tiles(1, 9), PSET
SOUND 4000, .5
IF click_y = 0 THEN update_clock_line
IF g_monsters_active = 0 THEN
    show_hint_line
    PRINT "Nothing to attack!";
    BEEP
    show_hint_line
    PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
    GOTO done
END IF
cursor_shape = 10
s$ = g_gm_equip$(1, 2)
s$ = LEFT$(s$, LEN(s$) - 4)
t$ = s$
IF s$ = "BOOMA1" OR s$ = "BOOMA2" OR s$ = "BOOMA3" OR s$ = "STAR1" OR s$ = "STAR2" OR s$ = "STAR3" OR s$ = "SUNFIRE" OR s$ = "LIGHTEN" OR s$ = "TUNING" THEN
    x1 = 1
    x2 = 11
    y1 = 1
    y2 = 11
    attack_range = 2
ELSE
    attack_range = 1
    x1 = 5
    x2 = 7
    y1 = 5
    y2 = 7
END IF

' --- select cell under cursor ---
DO
    text_block_mode3 cursor_y, cursor_x, click_x, click_y
    cursor_hit_x = cursor_x + 8
    cursor_hit_y = cursor_y + 8
    clear_window_clock
    FOR y = y1 TO y2
        FOR x = x1 TO x2
            IF (click_x OR click_y) AND g_cell_scr_x(x) <= cursor_hit_x AND g_cell_scr_x(x) + 15 >= cursor_hit_x AND g_cell_scr_y(y) <= cursor_hit_y AND g_cell_scr_y(y) + 15 >= cursor_hit_y THEN GOTO cell_found
        NEXT x
    NEXT y
    IF (click_x OR click_y) THEN
        show_hint_line
        PRINT "Out of range!";
        SOUND 999, .5
        update_clock_line
        PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
        show_hint_line
        GOTO done
    END IF
LOOP
cell_found:
FOR p = 1 TO 7
    IF g_mon_kind(p) <> 0 THEN
        xx = world_x(p) - g_view_center_x + 1
        yy = world_y(p) - g_view_center_y + 1
        IF xx = x AND yy = y THEN GOTO hit_found
    END IF
NEXT p
show_hint_line
PRINT "Missed!";
SOUND 999, .5
update_clock_line
PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
show_hint_line
GOTO done

hit_found:
IF attack_range = 1 THEN GOTO do_damage
IF t$ = "STAR1" OR t$ = "STAR2" OR t$ = "STAR3" THEN
    FOR i = 1 TO 7
        LINE (g_cell_x(6) + 8, g_cell_y(6) + 8)-(g_cell_x(xx) + 8, g_cell_y(yy) + 8), INT(RND(1) * 255)
        SOUND 6000, .3
        SOUND 3000, .3
    NEXT i
    scan_map_cells
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
    GOSUB refresh_tiles
    GOTO do_damage
END IF
IF t$ = "SUNFIRE" AND g_gm_mana < 5 THEN
    show_hint_line
    PRINT "Mana too low for wand!";
    BEEP
    PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
    GOSUB refresh_tiles
    GOTO done
END IF
IF t$ = "SUNFIRE" AND g_gm_mana >= 5 THEN
    g_gm_mana = g_gm_mana - 5
    FOR q = 1 TO 15
        dmg = INT(RND(1) * 20 + 150)
        LINE (g_cell_x(6) + 8, g_cell_y(6) + 8)-(g_cell_x(xx) + 8, g_cell_y(yy) + 8), dmg
        LINE (g_cell_x(6) + 9, g_cell_y(6) + 9)-(g_cell_x(xx) + 9, g_cell_y(yy) + 9), dmg
        LINE (g_cell_x(6) + 7, g_cell_y(6) + 7)-(g_cell_x(xx) + 7, g_cell_y(yy) + 7), dmg
        SOUND 6000, .2
        SOUND 4000, .2
    NEXT q
    scan_map_cells
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
    GOSUB refresh_tiles
    GOTO do_damage
END IF
IF t$ = "LIGHTEN" OR t$ = "TUNING" THEN GOTO do_damage

' --- melee strike flight ---
px1! = g_cell_x(6) + 8
py1! = g_cell_y(6) + 8
px2! = g_cell_x(xx) + 8
py2! = g_cell_y(yy) + 8
IF ABS(px2! - px1!) > ABS(py2! - py1!) THEN
    span! = ABS(px2! - px1!)
ELSE
    span! = ABS(py2! - py1!)
END IF
dy! = (py2! - py1!) / ABS(span!)
dx! = (px2! - px1!) / ABS(span!)
g_shot_frame = 0
FOR step_t = 0 TO span! STEP 5
    g_shot_frame = g_shot_frame + 1
    IF g_shot_frame > 4 THEN g_shot_frame = 1
    g_strike_x! = INT(step_t * dx!) + px1!
    g_strike_y! = INT(step_t * dy!) + py1!
    t0! = step_t
    FOR gy = 1 TO 11
        FOR gx = 1 TO 11
            m = g_map(gx, gy)
            IF g_strike_x! >= g_cell_x(gx) AND g_strike_x! <= g_cell_x(gx) + 15 AND g_strike_y! >= g_cell_y(gy) AND g_strike_y! <= g_cell_y(gy) + 15 THEN
                IF INSTR(kWalkCells, STR$(m) + " ") = 0 THEN
                    IF (m <= 40 OR m >= 49) AND (m <= 50 OR m >= 55) AND (m <= 60 OR m >= 73) AND (m <= 80 OR m >= 93) AND (m <= 400 OR gx <> xx OR gy <> yy) THEN
                        SOUND 200, .5
                        SOUND 50, .5
                        show_hint_line
                        PRINT "Grazed!";
                        update_clock_line
                        show_hint_line
                        GOTO no_hit
                    END IF
                END IF
            END IF
        NEXT gx
    NEXT gy
    build_sprite_frames
NEXT step_t

do_damage:
IF t$ = "LIGHTEN" OR t$ = "TUNING" THEN GOTO apply_hp
k = 16
FOR ia = 1 TO 2
    IF ia = 1 THEN col = 150 ELSE col = 121
    FOR ja = 1 TO 6
        col = col + 2
        CIRCLE (g_cell_x(xx) + 8, g_cell_y(yy) + 8), ja, col
        CIRCLE (g_cell_x(xx) + 9, g_cell_y(yy) + 8), ja, col
        CIRCLE (g_cell_x(xx) + 8, g_cell_y(yy) + 9), ja, col
        CIRCLE (g_cell_x(xx) + 7, g_cell_y(yy) + 8), ja, col
        SOUND INT(RND(1) * (250 * k) + 40), .1
        k = k - 1
        SOUND 12000, .1
    NEXT ja
NEXT ia
apply_hp:
IF t$ = "ICECUBE" OR t$ = "LIGHTEN" OR t$ = "TUNING" OR t$ = "DEATH" THEN GOTO crit_checks
g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * attack_gm + 1)
crit_checks:
IF t$ = "PIKE1" AND g_mon_kind(p) = 7 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "BARDICHE" AND g_mon_kind(p) = 4 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "GLAIVE" AND g_mon_kind(p) = 5 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "HOOKF" AND g_mon_kind(p) = 1 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "SPETUM" AND g_mon_kind(p) = 6 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "JAVELIN" AND g_mon_kind(p) = 2 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "LANCE" AND g_mon_kind(p) = 9 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "TRIDENT" AND g_mon_kind(p) = 3 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF t$ = "LUCERN" AND g_mon_kind(p) = 8 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 50 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF (t$ = "ICECUBE" OR t$ = "LIGHTEN" OR t$ = "TUNING") AND g_gm_mana < 5 THEN
    show_hint_line
    PRINT "Mana too low to use!";
    BEEP
END IF
IF t$ = "DEATH" AND g_gm_mana < g_gm_mana_max THEN
    show_hint_line
    PRINT "Need full mana for death!";
    BEEP
END IF
IF t$ = "DEATH" AND g_gm_mana >= g_gm_mana_max THEN
    g_gm_mana = 0
    FOR v = 9000 TO 1000 STEP -50
        SOUND v, .2
    NEXT v
    draw_cells_batch
    update_clock_line
    PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
    GOTO done
END IF
IF t$ = "ICECUBE" AND g_gm_mana >= 5 THEN
    g_gm_mana = g_gm_mana - 5
    show_hint_line
    FOR v = 9000 TO 1000 STEP -100
        SOUND v, .1
    NEXT v
    PRINT "Monsters froze!";
    g_monsters_frozen = 1
END IF
IF t$ = "LIGHTEN" AND g_gm_mana >= 5 THEN
    g_gm_mana = g_gm_mana - 5
    FOR ib = 1 TO 3
        lx1 = 97
        ly1 = 97
        lx2 = lx1
        ly2 = ly1
        lx3 = lx1
        ly3 = ly1
        lx4 = lx1
        ly4 = ly1
        FOR jb = 1 TO 85
            ly1 = ly1 - 1
            ly4 = ly4 + 1
            lx2 = lx2 - 1
            lx3 = lx3 + 1
            r1 = INT(RND(1) * 2 + 1)
            IF r1 = 2 THEN r1 = -1
            r2 = INT(RND(1) * 2 + 1)
            IF r2 = 2 THEN r2 = -1
            r3 = INT(RND(1) * 2 + 1)
            IF r3 = 2 THEN r3 = -1
            r4 = INT(RND(1) * 2 + 1)
            IF r4 = 2 THEN r4 = -1
            lx1 = lx1 + r1
            lx4 = lx4 + r4
            ly2 = ly2 + r2
            ly3 = ly3 + r3
            freq = INT(RND(1) * 13000 + 50)
            dur! = RND(1)
            dur! = dur! / 2
            sel = INT(RND(1) * 2 + 1)
            IF sel = 1 THEN SOUND freq, dur!
            PSET (lx1, ly1), 121
            PSET (lx1 + 1, ly1), 152
            PSET (lx2, ly2), 121
            PSET (lx2 + 1, ly2), 152
            PSET (lx3, ly3), 121
            PSET (lx3 + 1, ly3), 152
            PSET (lx4, ly4), 121
            PSET (lx4 + 1, ly4), 152
        NEXT jb
    NEXT ib
    FOR ib = 1000 TO 100 STEP -100
        SOUND ib, .5
    NEXT ib
    FOR ib = 1 TO 7
        IF g_mon_hp(ib) > 0 THEN
            g_mon_hp(ib) = g_mon_hp(ib) / 2
            IF g_mon_hp(ib) <= 0 THEN g_mon_hp(ib) = 1
        END IF
    NEXT ib
    show_hint_line
    PRINT "Monsters weakened!";
    scan_map_cells
    GOSUB refresh_tiles
END IF
IF t$ = "TUNING" AND g_gm_mana >= 5 THEN
    g_gm_mana = g_gm_mana - 5
    col2 = 166
    FOR ib = 1 TO 85
        col2 = col2 - 1
        IF col2 < 151 THEN col2 = 166
        CIRCLE (97, 97), ib, col2
        CIRCLE (98, 97), ib, col2
        CIRCLE (97, 98), ib, col2
        CIRCLE (98, 98), ib, col2
        freq = INT(RND(1) * 1000 + 50)
        SOUND freq, .2
    NEXT ib
    FOR ib = 1 TO 7
        IF g_mon_hp(ib) > 0 THEN
            g_mon_hp(ib) = g_mon_hp(ib) / 2
            IF g_mon_hp(ib) <= 0 THEN g_mon_hp(ib) = 1
        END IF
    NEXT ib
    show_hint_line
    PRINT "Monsters weakened!";
    scan_map_cells
    GOSUB refresh_tiles
END IF
PUT (g_cell_x(xx), g_cell_y(yy)), g_tile(1, g_map(xx, yy)), PSET
IF t$ = "ICECUBE" OR t$ = "LIGHTEN" OR t$ = "TUNING" OR t$ = "DEATH" OR t$ = "STAR1" OR t$ = "STAR2" OR t$ = "STAR3" OR t$ = "SUNFIRE" THEN GOTO after_retreat
no_hit:
IF attack_range = 2 THEN
    FOR step_t = t0! TO 0 STEP -3
        g_shot_frame = g_shot_frame + 1
        IF g_shot_frame > 4 THEN g_shot_frame = 1
        g_strike_x! = INT(step_t * dx!) + px1!
        g_strike_y! = INT(step_t * dy!) + py1!
        build_sprite_frames
    NEXT step_t
END IF
after_retreat:
update_clock_line
PUT (g_cell_scr_x(8), g_cell_scr_y(8)), g_screen_tiles(1, 8), PSET
IF g_mon_hp(p) <= 0 THEN GOTO monster_dead
GOTO done

' ================= GOSUB block: redraw marker tiles =================
refresh_tiles:
PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
n = 0
FOR ry = 89 TO 104
    FOR rx = 89 TO 104
        n = n + 1
        IF g_tilemap(n, player_frame) = &H53 THEN
            marker_buf(n) = POINT(rx, ry)
        ELSE
            pv = g_tilemap(n, player_frame)
            marker_buf(n) = pv
        END IF
    NEXT rx
NEXT ry
n = 0
FOR ry = 89 TO 104
    FOR rx = 89 TO 104
        n = n + 1
        IF g_tilemap(n, player_frame) = &H53 THEN
            PSET (rx, ry), marker_buf(n)
        ELSE
            PSET (rx, ry), g_tilemap(n, player_frame)
        END IF
    NEXT rx
NEXT ry
RETURN

' ================= monster killed =================
monster_dead:
g_gm_kills = g_gm_kills + 1
IF g_gm_kills > 32000 THEN g_gm_kills = 32000
xx& = world_x(p)
yy& = world_y(p)
p& = xx& + (yy& - 1) * 1024
GET #5, p&, w
PUT #1, p&, w
IF world_x(p) > g_view_center_x - 1 AND world_x(p) < g_view_center_x + 11 AND world_y(p) > g_view_center_y - 1 AND world_y(p) < g_view_center_y + 11 THEN
    g_map(xx, yy) = w
    PUT (g_cell_x(xx), g_cell_y(yy)), g_tile(1, w), PSET
END IF
g_mon_kind(p) = 0
world_x(p) = 0
world_y(p) = 0
g_mon_hp(p) = 0
n = 0
FOR ja = 1 TO 7
    IF g_mon_kind(ja) <> 0 THEN n = n + 1
NEXT ja
IF n = 0 THEN
    g_monsters_active = 0
    FOR ic = 1 TO 7
        world_x(ic) = 0
        world_y(ic) = 0
        g_mon_hp(ic) = 0
        g_mon_kind(ic) = 0
        g_mon_dmg(ic) = 0
    NEXT ic
    show_hint_line
    COLOR 19
    PRINT "We got them!";
    g_monsters_frozen = 0
    SOUND 2000, .5
    SLEEP 2
    show_hint_line
ELSE
    GOTO done
END IF
IF gm_face = 8 THEN
    gm_face = 1
    CLOSE #2
    shift_text_block_fwd
END IF
IF losi_face = 8 THEN
    losi_face = 1
    CLOSE #2
    shift_text_block_back
END IF

done:
END SUB

' ==================================================== shift_region_melee
' Body blGUYATT_shift_region_melee (0x17D39..0x18C04, 3799 B, 1177 instructions).
' Frame 0x42 (33 slots), 1 string local (w$).
SUB shift_region_melee
save_step = step_frame_tile
FOR n = 1 TO 5
    d = INT(RND(1) * 8 + 1)
    IF d = 1 THEN
        tx = g_view_cell_src_x + 1
        ty = g_view_cell_src_y
        step_frame_tile = 1
    END IF
    IF d = 2 THEN
        tx = g_view_cell_src_x - 1
        ty = g_view_cell_src_y
        step_frame_tile = 5
    END IF
    IF d = 3 THEN
        tx = g_view_cell_src_x
        ty = g_view_cell_src_y - 1
        step_frame_tile = 13
    END IF
    IF d = 4 THEN
        tx = g_view_cell_src_x
        ty = g_view_cell_src_y + 1
        step_frame_tile = 9
    END IF
    IF d = 5 THEN
        tx = g_view_cell_src_x - 1
        ty = g_view_cell_src_y - 1
        step_frame_tile = 13
    END IF
    IF d = 6 THEN
        tx = g_view_cell_src_x + 1
        ty = g_view_cell_src_y - 1
        step_frame_tile = 13
    END IF
    IF d = 7 THEN
        tx = g_view_cell_src_x - 1
        ty = g_view_cell_src_y + 1
        step_frame_tile = 9
    END IF
    IF d = 8 THEN
        tx = g_view_cell_src_x + 1
        ty = g_view_cell_src_y + 1
        step_frame_tile = 9
    END IF
    FOR p = 1 TO 7
        IF g_mon_kind(p) <> 0 THEN
            x = world_x(p) - g_view_center_x + 1
            y = world_y(p) - g_view_center_y + 1
            IF x = tx AND y = ty THEN GOTO melee_found
        END IF
    NEXT p
NEXT n
step_frame_tile = save_step
GOTO done2

melee_found:
FOR qt = 1 TO 130
    g_tile(qt, g_const_401) = g_move_tiles(qt, step_frame_tile)
NEXT qt
g_win_copy_index = -1
DEF SEG = VARSEG(g_tile(1, g_const_401))
FOR k = 3 TO 130
    g_win_copy_index = g_win_copy_index + 2
    strip_buf_a(g_win_copy_index) = PEEK(VARPTR(g_tile(k, g_const_401)))
    strip_buf_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(k, g_const_401)) + 1)
NEXT k
g_win_copy_index = -1
DEF SEG = VARSEG(g_tile(1, view_cell_code))
FOR k = 3 TO 130
    g_win_copy_index = g_win_copy_index + 2
    strip_buf_b(g_win_copy_index) = PEEK(VARPTR(g_tile(k, view_cell_code)))
    strip_buf_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(k, view_cell_code)) + 1)
NEXT k
DEF SEG
FOR k = 1 TO 256
    IF strip_buf_a(k) = &H53 THEN strip_buf_a(k) = strip_buf_b(k)
NEXT k
k = 2
DEF SEG = VARSEG(g_tile(1, g_const_401))
FOR g_win_copy_index = 1 TO 255 STEP 2
    k = k + 1
    POKE VARPTR(g_tile(k, g_const_401)), strip_buf_a(g_win_copy_index)
    POKE VARPTR(g_tile(k, g_const_401)) + 1, strip_buf_a(g_win_copy_index + 1)
NEXT g_win_copy_index
DEF SEG
g_map(g_view_cell_src_x, g_view_cell_src_y) = g_const_401
PUT (g_cell_x(g_view_cell_src_x), g_cell_y(g_view_cell_src_y)), g_tile(1, g_const_401), PSET
freq_scale = 16
FOR i = 1 TO 2
    IF i = 1 THEN col = 121 ELSE col = 150
    FOR j = 1 TO 6
        col = col + 2
        CIRCLE (g_cell_x(x) + 8, g_cell_y(y) + 8), j, col
        CIRCLE (g_cell_x(x) + 9, g_cell_y(y) + 8), j, col
        CIRCLE (g_cell_x(x) + 8, g_cell_y(y) + 9), j, col
        CIRCLE (g_cell_x(x) + 7, g_cell_y(y) + 8), j, col
        SOUND INT(RND(1) * (200 * freq_scale) + 40), .1
        freq_scale = freq_scale - 1
        SOUND 12000, .1
    NEXT j
NEXT i
PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, g_map(x, y)), PSET
show_hint_line
w$ = g_losi_equip$(1, 2)
w$ = LEFT$(w$, LEN(w$) - 4)
g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * attack_losi + 1)
IF w$ = "PIKE1" AND g_mon_kind(p) = 7 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "BARDICHE" AND g_mon_kind(p) = 4 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "GLAIVE" AND g_mon_kind(p) = 5 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "HOOKF" AND g_mon_kind(p) = 1 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "SPETUM" AND g_mon_kind(p) = 6 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "JAVELIN" AND g_mon_kind(p) = 2 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "LANCE" AND g_mon_kind(p) = 9 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "TRIDENT" AND g_mon_kind(p) = 3 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "LUCERN" AND g_mon_kind(p) = 8 THEN
    g_mon_hp(p) = g_mon_hp(p) - INT(RND(1) * 99 + 1)
    show_hint_line
    COLOR 152
    PRINT "Critical hit!";
END IF
IF w$ = "ICECUBE" AND g_losi_mana < 5 THEN
    show_hint_line
    SOUND 100, 1
    PRINT "Mana too low to freeze!";
END IF
IF w$ = "ICECUBE" AND g_losi_mana >= 5 THEN
    g_losi_mana = g_losi_mana - 5
    show_hint_line
    FOR vr = 9000 TO 1000 STEP -100
        SOUND vr, .1
    NEXT vr
    PRINT "Monsters froze!";
    g_monsters_frozen = 1
END IF
IF g_mon_hp(p) <= 0 THEN GOTO killed
GOTO done2

killed:
g_losi_kills = g_losi_kills + 3
IF g_losi_kills > 32000 THEN g_losi_kills = 32000
xx& = world_x(p)
yy& = world_y(p)
p& = xx& + (yy& - 1) * 1024
GET #5, p&, w
PUT #1, p&, w
IF world_x(p) > g_view_center_x - 1 AND world_x(p) < g_view_center_x + 11 AND world_y(p) > g_view_center_y - 1 AND world_y(p) < g_view_center_y + 11 THEN
    g_map(x, y) = w
    PUT (g_cell_x(x), g_cell_y(y)), g_tile(1, w), PSET
END IF
g_mon_kind(p) = 0
world_x(p) = 0
world_y(p) = 0
g_mon_hp(p) = 0
k = 0
FOR j = 1 TO 7
    IF g_mon_kind(j) <> 0 THEN k = k + 1
NEXT j
IF k = 0 THEN
    g_monsters_active = 0
    FOR cr = 1 TO 7
        world_x(cr) = 0
        world_y(cr) = 0
        g_mon_hp(cr) = 0
        g_mon_kind(cr) = 0
        g_mon_dmg(cr) = 0
    NEXT cr
    show_hint_line
    COLOR 200
    PRINT "We got them!";
    g_monsters_frozen = 0
    SOUND 2000, .5
    SLEEP 2
    show_hint_line
ELSE
    GOTO done2
END IF
IF gm_face = 8 THEN
    gm_face = 1
    CLOSE #2
    shift_text_block_fwd
END IF
IF losi_face = 8 THEN
    losi_face = 1
    CLOSE #2
    shift_text_block_back
END IF

done2:
END SUB
