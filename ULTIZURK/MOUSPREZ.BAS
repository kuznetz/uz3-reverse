REM $DYNAMIC
' MOUSPREZ - module image of original\ULTIZURK.EXE (window 0x132B0..0x14630, 4992 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' Arrays are dynamic (REM $DYNAMIC): accessed via B$HAR1, as in the original.
' No DIM declarations in the module (module prologue is only nops): all arrays and
' variables are declared in GAME, here - COMMON SHARED.
DEFINT A-Z

DECLARE SUB mouse_step ()
DECLARE SUB anim_tick ()
DECLARE SUB draw_map_view ()

' --- arrays (declared in GAME) ---
COMMON SHARED g_tile()               ' DGROUP:0050 - tile (2D)
COMMON SHARED g_map()                ' DGROUP:007E - cell map 12x12
COMMON SHARED marker_buf()         ' DGROUP:00DA - cursor buffer (0..256)
COMMON SHARED g_cell_x()             ' DGROUP:0108 - screen X of cell
COMMON SHARED g_cell_y()             ' DGROUP:0136 - screen Y of cell
COMMON SHARED g_tilemap()            ' DGROUP:036E - tileset tile table

' --- LONG cells ---
COMMON SHARED g_screen_off&          ' DGROUP:0B76 - offset in the map file
COMMON SHARED g_view_base&           ' DGROUP:0B7E
COMMON SHARED g_view_base2&          ' DGROUP:0B82
COMMON SHARED g_view_stride&         ' DGROUP:0B8E

' --- scalars ---
COMMON SHARED cursor_hit_y         ' DGROUP:039C
COMMON SHARED cursor_hit_x        ' DGROUP:039E
COMMON SHARED cursor_y           ' DGROUP:03A0
COMMON SHARED cursor_x          ' DGROUP:03A2
COMMON SHARED view_cell_code         ' DGROUP:0B96 - cell code under cursor
COMMON SHARED g_map_w                ' DGROUP:0BA0
COMMON SHARED g_map_h                ' DGROUP:0BA2
COMMON SHARED g_marker_frame_x       ' DGROUP:0BA4
COMMON SHARED g_marker_frame_y       ' DGROUP:0BA6
COMMON SHARED g_step_a               ' DGROUP:0BA8
COMMON SHARED g_step_b               ' DGROUP:0BAA
COMMON SHARED g_marker_code0         ' DGROUP:0BAC - cursor frame corners
COMMON SHARED g_marker_code1         ' DGROUP:0BAE
COMMON SHARED g_marker_code2         ' DGROUP:0BB0
COMMON SHARED g_marker_code3         ' DGROUP:0BB2
COMMON SHARED player_frame              ' DGROUP:0BB4
COMMON SHARED cursor_shape         ' DGROUP:0BCC - direction 1..8
COMMON SHARED step_tile_group         ' DGROUP:0BCE - marker variant 1..4
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_view_target_x        ' DGROUP:0BDE
COMMON SHARED g_view_target_y        ' DGROUP:0BE0
COMMON SHARED g_view_cell_x          ' DGROUP:0BE6
COMMON SHARED g_view_cell_y          ' DGROUP:0BE8
COMMON SHARED g_view_cell_src_x      ' DGROUP:0BEA
COMMON SHARED g_view_cell_src_y      ' DGROUP:0BEC
COMMON SHARED raft_view        ' DGROUP:0C0E
COMMON SHARED player_frame_group         ' DGROUP:0C10 - tile group counters
COMMON SHARED player_frame_group         ' DGROUP:0C12
COMMON SHARED player_frame_group         ' DGROUP:0C14
COMMON SHARED player_frame_group         ' DGROUP:0C16

' --- DATA: cell codes the cursor works on ---
' 70..77 - list for raft_view = 0 (terminated by zero),
' 78..80 - list for raft_view = 1.
70 DATA 401,1,2,3,4,5,9,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29
71 DATA 30,31,32,33,34,35,36,37,38,39,40,45,46,47,48,73,74,75,76,77,78,79
72 DATA 96,97,98,108,109,110,112,113,120,121,122,123,339,263,283,293
73 DATA 124,125,126,127,128,129,130,131,140,148,150,158,159,160,196,224,236
74 DATA 209,271,301,302,311,312,321,291,264,347,340
75 DATA 365,398,380,386,349,397,399,278,284,294,353
76 DATA 110,120,123,246,352,304,60
77 DATA 0
78 DATA 41,42,43,44,51,52,53,54,61,62,63,64,65,66,67
79 DATA 68,69,70,71,72,81,82,83,84,85,86,87,88,89,90
80 DATA 91,92,0

SUB mouse_step
' BC assigns local slots on first mention:
' x -> [bp-0x16], y -> -0x18, found -> -0x1a, i -> -0x1c, j -> -0x1e.
cursor_hit_x = cursor_x + 8
cursor_hit_y = cursor_y + 8

' ================= direction 1: right =================
IF cursor_shape = 1 THEN
    x = 7
    y = 6
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_b = 0
    g_view_center_x = g_view_center_x + 1
    g_view_base& = g_view_center_x + 10
    FOR i = 1 TO 10
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i + 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(11, g_step_b)
    NEXT g_view_base2&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H69
    g_marker_code1 = &H78
    g_marker_code2 = &H59
    g_marker_code3 = &H68
    g_marker_frame_x = g_view_target_x - 1
    g_marker_frame_y = g_view_target_y
    step_tile_group = 1
    cursor_shape = 1
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 2: left =================
IF cursor_shape = 2 THEN
    x = 5
    y = 6
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_b = 0
    g_view_center_x = g_view_center_x - 1
    g_view_base& = g_view_center_x
    FOR i = 11 TO 2 STEP -1
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i - 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(1, g_step_b)
    NEXT g_view_base2&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H49
    g_marker_code1 = &H58
    g_marker_code2 = &H59
    g_marker_code3 = &H68
    g_marker_frame_x = g_view_target_x + 1
    g_marker_frame_y = g_view_target_y
    step_tile_group = 2
    cursor_shape = 2
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 3: up =================
IF cursor_shape = 3 THEN
    x = 6
    y = 5
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_a = 0
    g_view_center_y = g_view_center_y - 1
    g_view_base2& = g_view_center_y
    FOR j = 11 TO 2 STEP -1
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j - 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 1)
    NEXT g_view_base&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H59
    g_marker_code1 = &H68
    g_marker_code2 = &H49
    g_marker_code3 = &H58
    g_marker_frame_x = g_view_target_x
    g_marker_frame_y = g_view_target_y + 1
    step_tile_group = 3
    cursor_shape = 3
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 4: down =================
IF cursor_shape = 4 THEN
    x = 6
    y = 7
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_a = 0
    g_view_center_y = g_view_center_y + 1
    g_view_base2& = g_view_center_y + 10
    FOR j = 1 TO 10
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j + 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 11)
    NEXT g_view_base&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H59
    g_marker_code1 = &H68
    g_marker_code2 = &H69
    g_marker_code3 = &H78
    g_marker_frame_x = g_view_target_x
    g_marker_frame_y = g_view_target_y - 1
    step_tile_group = 4
    cursor_shape = 4
    GOSUB redraw_window
END IF

' ================= direction 5: up-left =================
IF cursor_shape = 5 THEN
    x = 5
    y = 5
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_a = 0
    g_view_center_y = g_view_center_y - 1
    g_view_base2& = g_view_center_y
    FOR j = 11 TO 2 STEP -1
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j - 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 1)
    NEXT g_view_base&
    g_step_b = 0
    g_view_center_x = g_view_center_x - 1
    g_view_base& = g_view_center_x
    FOR i = 11 TO 2 STEP -1
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i - 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(1, g_step_b)
    NEXT g_view_base2&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H49
    g_marker_code1 = &H58
    g_marker_code2 = &H49
    g_marker_code3 = &H58
    g_marker_frame_x = g_view_target_x + 1
    g_marker_frame_y = g_view_target_y + 1
    step_tile_group = 3
    cursor_shape = 5
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 6: up-right =================
IF cursor_shape = 6 THEN
    x = 7
    y = 5
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_a = 0
    g_view_center_y = g_view_center_y - 1
    g_view_base2& = g_view_center_y
    FOR j = 11 TO 2 STEP -1
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j - 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 1)
    NEXT g_view_base&
    g_step_b = 0
    g_view_center_x = g_view_center_x + 1
    g_view_base& = g_view_center_x + 10
    FOR i = 1 TO 10
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i + 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(11, g_step_b)
    NEXT g_view_base2&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H69
    g_marker_code1 = &H78
    g_marker_code2 = &H49
    g_marker_code3 = &H58
    g_marker_frame_x = g_view_target_x - 1
    g_marker_frame_y = g_view_target_y + 1
    step_tile_group = 3
    cursor_shape = 6
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 7: down-left =================
IF cursor_shape = 7 THEN
    x = 5
    y = 7
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_b = 0
    g_view_center_x = g_view_center_x - 1
    g_view_base& = g_view_center_x
    FOR i = 11 TO 2 STEP -1
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i - 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(1, g_step_b)
    NEXT g_view_base2&
    g_step_a = 0
    g_view_center_y = g_view_center_y + 1
    g_view_base2& = g_view_center_y + 10
    FOR j = 1 TO 10
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j + 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 11)
    NEXT g_view_base&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H49
    g_marker_code1 = &H58
    g_marker_code2 = &H69
    g_marker_code3 = &H78
    g_marker_frame_x = g_view_target_x + 1
    g_marker_frame_y = g_view_target_y - 1
    step_tile_group = 4
    cursor_shape = 7
    GOSUB redraw_window
    GOTO mp_done
END IF

' ================= direction 8: down-right =================
IF cursor_shape = 8 THEN
    x = 7
    y = 7
    GOSUB wait_cell_event
    IF found <> 1 THEN
        GOSUB delay_170ms
        GOTO mp_done
    END IF
    g_step_a = 0
    g_view_center_y = g_view_center_y + 1
    g_view_base2& = g_view_center_y + 10
    FOR j = 1 TO 10
        FOR i = 1 TO 11
            g_map(i, j) = g_map(i, j + 1)
        NEXT i
    NEXT j
    FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_a = g_step_a + 1
        GET #1, g_screen_off&, g_map(g_step_a, 11)
    NEXT g_view_base&
    g_step_b = 0
    g_view_center_x = g_view_center_x + 1
    g_view_base& = g_view_center_x + 10
    FOR i = 1 TO 10
        FOR j = 1 TO 11
            g_map(i, j) = g_map(i + 1, j)
        NEXT j
    NEXT i
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
        g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
        g_step_b = g_step_b + 1
        GET #1, g_screen_off&, g_map(11, g_step_b)
    NEXT g_view_base2&
    g_view_target_x = g_view_center_x + 5
    g_view_target_y = g_view_center_y + 5
    g_marker_code0 = &H69
    g_marker_code1 = &H78
    g_marker_code2 = &H69
    g_marker_code3 = &H78
    g_marker_frame_x = g_view_target_x - 1
    g_marker_frame_y = g_view_target_y - 1
    step_tile_group = 4
    cursor_shape = 8
    GOSUB redraw_window
    GOTO mp_done
END IF
GOTO mp_done

' ================= wait for event on map cell =================
wait_cell_event:
IF raft_view = 0 THEN RESTORE 70
IF raft_view = 1 THEN RESTORE 78
FOR n = 1 TO 999
    READ v
    IF v = 0 THEN
        found = 0
        RETURN
    END IF
    IF g_map(x, y) = v AND raft_view = 1 THEN
        xx& = g_view_target_x
        yy& = g_view_target_y
        p& = (yy& - 1) * 1024 + xx&
        GET #5, p&, w
    END IF
    IF g_map(x, y) = v THEN
        found = 1
        anim_tick
        RETURN
    END IF
NEXT n
found = 0
RETURN

' ================= short delay (sound) =================
delay_170ms:
SOUND 170, .3
RETURN

' ================= redraw map window =================
redraw_window:
IF raft_view = 1 THEN GOTO redraw_mode1
IF g_view_cell_x = g_view_target_x AND g_view_cell_y = g_view_target_y THEN
    PUT (g_cell_x(g_view_cell_src_x), g_cell_y(g_view_cell_src_y)), g_tile(1, view_cell_code), PSET
END IF
draw_map_view
GOSUB rebuild_marker_buffer
GOSUB scan_map_cells
RETURN

' ================= redraw all window cells =================
scan_map_cells:
FOR g_map_h = 1 TO 11
    FOR g_map_w = 1 TO 11
        IF g_map_w = 6 AND g_map_h = 6 THEN GOTO scan_next
        PUT (g_cell_x(g_map_w), g_cell_y(g_map_h)), g_tile(1, g_map(g_map_w, g_map_h)), PSET
scan_next:
    NEXT g_map_w
NEXT g_map_h
RETURN

' ================= cursor marker: buffer and drawing =================
rebuild_marker_buffer:
ON step_tile_group GOSUB tileset_group1, tileset_group2, tileset_group3, tileset_group4
k = 0
FOR my = g_marker_code2 TO g_marker_code3
    FOR mx = g_marker_code0 TO g_marker_code1
        k = k + 1
        IF g_tilemap(k, player_frame) = &H53 THEN
            marker_buf(k) = POINT(mx, my)
        ELSE
            marker_buf(k) = g_tilemap(k, player_frame)
        END IF
    NEXT mx
NEXT my
k = 0
FOR my = &H59 TO &H68
    FOR mx = &H59 TO &H68
        k = k + 1
        IF g_tilemap(k, player_frame) = &H53 THEN
            PSET (mx, my), marker_buf(k)
        ELSE
            PSET (mx, my), g_tilemap(k, player_frame)
        END IF
    NEXT mx
NEXT my
RETURN

' ================= cursor tile subgroups (1..4) =================
tileset_group1:
player_frame_group = player_frame_group + 1
IF player_frame_group = 5 THEN player_frame_group = 1
player_frame = player_frame_group
RETURN

tileset_group2:
player_frame_group = player_frame_group + 1
IF player_frame_group = 9 THEN player_frame_group = 5
player_frame = player_frame_group
RETURN

tileset_group3:
player_frame_group = player_frame_group + 1
IF player_frame_group = 13 THEN player_frame_group = 9
player_frame = player_frame_group
RETURN

tileset_group4:
player_frame_group = player_frame_group + 1
IF player_frame_group = 17 THEN player_frame_group = 13
player_frame = player_frame_group
RETURN

' ================= view mode 1: target mark =================
redraw_mode1:
g_view_base& = g_view_target_x
g_view_base2& = g_view_target_y
g_view_stride& = g_view_base& + (g_view_base2& - 1) * 1024
cell_mark = 9
PUT #1, p&, w
PUT #1, g_view_stride&, cell_mark
IF cursor_shape = 1 THEN
    fx = 5
    fy = 6
END IF
IF cursor_shape = 2 THEN
    fx = 7
    fy = 6
END IF
IF cursor_shape = 3 THEN
    fx = 6
    fy = 7
END IF
IF cursor_shape = 4 THEN
    fx = 6
    fy = 5
END IF
IF cursor_shape = 5 THEN
    fx = 7
    fy = 7
END IF
IF cursor_shape = 6 THEN
    fx = 5
    fy = 7
END IF
IF cursor_shape = 7 THEN
    fx = 7
    fy = 5
END IF
IF cursor_shape = 8 THEN
    fx = 5
    fy = 5
END IF
g_map(fx, fy) = w
g_map(6, 6) = cell_mark
GOSUB scan_map_cells

mp_done:
END SUB

END
