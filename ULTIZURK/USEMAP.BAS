REM $DYNAMIC
' USEMAP - module image of original\ULTIZURK.EXE (window 0x1CF80..0x1F400, 9344 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (see the log in the plan).
' Arrays are dynamic (REM $DYNAMIC): accessed via B$HAR1, as in the original.
DEFINT A-Z

DECLARE SUB use_map ()
DECLARE SUB update_clock_line ()
DECLARE SUB text_block_mode3 (a, b, c, d)
DECLARE SUB clear_window_clock ()
DECLARE SUB show_hint_line ()
DECLARE SUB draw_cells_batch ()
DECLARE SUB draw_map_view ()
DECLARE SUB init_ui_table ()
DECLARE SUB prepare_view_bases ()
DECLARE SUB dialog_frame (a, b, c, d)
DECLARE SUB text_block_mode0 ()
DECLARE SUB text_block_mode2 ()
DECLARE SUB set_graph_mode ()
DECLARE SUB talk_main ()

' --- arrays (shape - by number of dimensions in B$HAR1 calls) ---
DIM SHARED g_cell_scr_x(7)           ' DGROUP:09CE - screen X of cell
DIM SHARED g_cell_scr_y(7)           ' DGROUP:09FC - screen Y of cell
DIM SHARED g_screen_tiles(1, 7)      ' DGROUP:09A0 - PUT buffer (tiles)
DIM SHARED g_cell_x(7)               ' DGROUP:0108 - cell X of window
DIM SHARED g_cell_y(7)               ' DGROUP:0136 - cell Y of window
DIM SHARED g_map(7, 7)               ' DGROUP:007E - cell map
DIM SHARED g_tile(1, 7)              ' DGROUP:0050 - tile
DIM SHARED g_tilemap(700, 7)         ' DGROUP:036E - tileset tile table
DIM SHARED g_gm_equip$(1, 7)         ' DGROUP:0B1A - player items (strings)
DIM SHARED g_buf_a$(1, 7)            ' DGROUP:0ABE - receiver (take item)
DIM SHARED g_buf_b$(1, 7)            ' DGROUP:0944 - receiver (slot)
DIM SHARED palette_buffer(767)            ' DGROUP:0A58 - palette (3*256)

' --- DGROUP string cells (far-strings) and their indexes ---
DIM SHARED g_dlg_resp$               ' DGROUP:0192 - dialog answer ("Y"/"N")
DIM SHARED g_item_name$              ' DGROUP:0196 - item name ("GREY.ITM")
DIM SHARED g_ui_a                    ' DGROUP:019A - receiver index (off)
DIM SHARED g_ui_b                    ' DGROUP:019C - receiver index (seg)
DIM SHARED kWalkCells             ' DGROUP:0A86 - list of cell codes

' --- scalars ---
DIM SHARED cursor_hit_y            ' DGROUP:039C
DIM SHARED cursor_hit_x           ' DGROUP:039E
DIM SHARED cursor_y              ' DGROUP:03A0
DIM SHARED cursor_x             ' DGROUP:03A2
DIM SHARED g_screen_off&             ' DGROUP:0B76 - LONG
DIM SHARED g_view_base&              ' DGROUP:0B7E - LONG
DIM SHARED g_view_base2&             ' DGROUP:0B82 - LONG
DIM SHARED g_view_cell_base&         ' DGROUP:0B86 - LONG
DIM SHARED g_view_row_base&          ' DGROUP:0B8A - LONG
DIM SHARED g_view_stride&            ' DGROUP:0B8E - LONG
DIM SHARED view_cell_code            ' DGROUP:0B96
DIM SHARED g_map_w                   ' DGROUP:0BA0
DIM SHARED g_map_h                   ' DGROUP:0BA2
DIM SHARED g_step_a                  ' DGROUP:0BA8
DIM SHARED g_step_b                  ' DGROUP:0BAA
DIM SHARED player_frame                 ' DGROUP:0BB4
DIM SHARED cursor_shape            ' DGROUP:0BCC
DIM SHARED g_view_center_x           ' DGROUP:0BDA
DIM SHARED g_view_center_y           ' DGROUP:0BDC
DIM SHARED g_view_target_x           ' DGROUP:0BDE
DIM SHARED g_view_target_y           ' DGROUP:0BE0
DIM SHARED g_view_cell_x             ' DGROUP:0BE6
DIM SHARED g_view_cell_y             ' DGROUP:0BE8
DIM SHARED g_view_cell_src_x         ' DGROUP:0BEA
DIM SHARED g_view_cell_src_y         ' DGROUP:0BEC
DIM SHARED g_action_flag             ' DGROUP:0BF8
DIM SHARED g_monsters_active         ' DGROUP:0C08
DIM SHARED raft_view           ' DGROUP:0C0E
DIM SHARED g_parse_flag              ' DGROUP:0C24
DIM SHARED dialog_scene_flag           ' DGROUP:0C5A
DIM SHARED g_dialog_active           ' DGROUP:0C5C
DIM SHARED g_far_cnt                 ' DGROUP:0A8E
DIM SHARED g_write_seg               ' DGROUP:39D5

' --- DATA tables (original source lines 70..77, 8 DATA statements) ---
' 70..72: 32 cell codes of water/fish (RESTORE 70: BUCKE watering, FPOLE fishing)
70 DATA 41,42,43,44,51,52,53,54,61,62,63,64,65,66
71 DATA 67,68,69,70,71,72,81,82,83,84,85,86,87,88
72 DATA 89,90,91,92
' 73..77: 25 pairs of scroll world coordinates (RESTORE 73: READ r&, c&, SCROLL<i3>.DAT)
73 DATA 850,990,821,889,822,889,813,859,828,863,821,886
74 DATA 822,886,818,879,819,879,815,873,959,925,960,928
75 DATA 961,938,962,938,972,925,959,954,972,954,973,954
76 DATA 974,954,970,958,174,814,346,957,151,808,176,815
77 DATA 1003,825

SUB use_map
' BC assigns locals on first mention (see log 4.1):
' k -> [bp-0x16], v2 -> -0x18, v3 -> -0x1a, i -> -0x1c, j -> -0x1e,
' t -> -0x20, h -> -0x22, a& -> -0x24..-0x27, b& -> -0x28..-0x2b ...

' === 0x1CFDC: redraw cell 4, sound, clock ===
PUT (g_cell_scr_x(4), g_cell_scr_y(4)), g_screen_tiles(1, 4), PSET
SOUND 3000, .5
update_clock_line
k = 0
cursor_shape = 10

' === 0x1D037: wait for text block (DO ... LOOP exiting on v2 <> 0) ===
DO
text_block_mode3 cursor_y, cursor_x, v2, v3
cursor_hit_x = cursor_x + 8
cursor_hit_y = cursor_y + 8
clear_window_clock
IF v2 <> 0 THEN GOTO wait_done
LOOP
wait_done:

' === 0x1D06B: find window cell (i, j = 5..7) ===
FOR j = 5 TO 7
    FOR i = 5 TO 7
        IF g_cell_x(i) <= cursor_hit_x THEN
            IF g_cell_x(i) + 15 >= cursor_hit_x THEN
                IF g_cell_y(j) <= cursor_hit_y THEN
                    IF g_cell_y(j) + 15 >= cursor_hit_y THEN GOTO found_cell
                END IF
            END IF
        END IF
    NEXT i
NEXT j
show_hint_line
PRINT "Out of reach!";
BEEP
update_clock_line
PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
GOTO map_done

' === 0x1D147: cell found ===
found_cell:
IF i = 6 AND j = 6 THEN
    IF raft_view <> 1 THEN GOTO bleep_only
END IF
IF i = g_view_cell_src_x AND j = g_view_cell_src_y THEN GOTO bleep_only
cell_code = g_map(i, j)

' --- 0x1D184: cell transitions (pairs "code -> code after step") ---
IF cell_code = &H6B THEN
    h = &H6D
    GOSUB scroll_delay_seq_a
    GOSUB refresh_view
ELSEIF cell_code = &H6D THEN
    h = &H6B
    GOSUB scroll_delay_seq_a
    GOSUB refresh_view
ELSEIF cell_code = &H6F THEN
    h = &H70
    GOSUB scroll_delay_seq_a
    GOSUB refresh_view
ELSEIF cell_code = &H70 THEN
    h = &H6F
    GOSUB scroll_delay_seq_a
    GOSUB refresh_view
ELSEIF cell_code = &H94 THEN
    h = &H93
    GOSUB scroll_delay_seq_b
    GOSUB refresh_view
ELSEIF cell_code = &H93 THEN
    h = &H94
    GOSUB scroll_delay_seq_b
    GOSUB refresh_view
ELSEIF cell_code = &H96 THEN
    h = &H95
    GOSUB scroll_delay_seq_b
    GOSUB refresh_view
ELSEIF cell_code = &H95 THEN
    h = &H96
    GOSUB scroll_delay_seq_b
    GOSUB refresh_view
ELSEIF cell_code = &HE0 THEN
    h = &HDF
    GOSUB scroll_delay_seq_c
    GOSUB refresh_view
ELSEIF cell_code = &HDF THEN
    h = &HE0
    GOSUB scroll_delay_seq_c
    GOSUB refresh_view
ELSEIF cell_code = &HEC THEN
    h = &HEB
    GOSUB scroll_delay_seq_c
    GOSUB refresh_view
ELSEIF cell_code = &HEB THEN
    h = &HEC
    GOSUB scroll_delay_seq_c
    GOSUB refresh_view
ELSEIF cell_code = &HE3 THEN
    h = &HE4
    GOSUB refresh_view
ELSEIF cell_code = &HE4 OR cell_code = &HE5 OR cell_code = &HE6 THEN
    h = &HE3
    GOSUB refresh_view
ELSEIF cell_code = &HED THEN
    h = &HEE
    GOSUB refresh_view
ELSEIF cell_code = &HEE OR cell_code = &HEF OR cell_code = &HF0 THEN
    h = &HED
    GOSUB refresh_view
ELSE
    ' === 0x1D2FF: other cells ===
    a& = i + g_view_center_x - 1
    b& = j + g_view_center_y - 1
    IF (g_gm_equip$(1, 2) = "GOBLET.ITM") AND (cell_code = &H29) AND (a& = &H260) AND (b& = &H19A) THEN
        CLS
        SHELL "JJ15D"
    END IF
    IF cell_code = 9 AND raft_view = 0 AND view_cell_code = 9 THEN
        show_hint_line
        PRINT "Losi might fall! Exit other raft!";
        BEEP
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        GOTO map_done
    END IF
    ' === 0x1D3E2: cell 9 (view "map") ===
    IF cell_code = 9 AND raft_view = 0 THEN
        raft_view = 1
        IF g_monsters_active = 1 THEN draw_cells_batch
        g_view_cell_base& = g_view_cell_x
        g_view_row_base& = g_view_cell_y
        g_view_stride& = g_view_cell_base& + (g_view_row_base& - 1) * 1024
        GET #5, g_view_stride&, view_cell_code
        PUT #1, g_view_stride&, view_cell_code
        g_map(g_view_cell_src_x, g_view_cell_src_y) = view_cell_code
        PUT (g_cell_x(g_view_cell_src_x), g_cell_y(g_view_cell_src_y)), g_tile(1, g_map(g_view_cell_src_x, g_view_cell_src_y)), PSET
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
        g_view_target_x = g_view_center_x + i - 1
        g_view_target_y = g_view_center_y + j - 1
        g_view_center_x = g_view_target_x - 5
        g_view_center_y = g_view_target_y - 5
        g_step_b = 0
        FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10
            g_step_a = 0
            g_step_b = g_step_b + 1
            FOR g_view_base& = g_view_center_x TO g_view_center_x + 10
                g_step_a = g_step_a + 1
                g_screen_off& = g_view_base& + (g_view_base2& - 1) * 1024
                GET #1, g_screen_off&, g_map(g_step_a, g_step_b)
            NEXT g_view_base&
        NEXT g_view_base2&
        ' === 0x1D682: redraw 11x11 cells ===
        FOR g_map_h = 1 TO 11
            FOR g_map_w = 1 TO 11
                PUT (g_cell_x(g_map_w), g_cell_y(g_map_h)), g_tile(1, g_map(g_map_w, g_map_h)), PSET
            NEXT g_map_w
        NEXT g_map_h
        SOUND 3000, .5
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        update_clock_line
        GOTO map_done
    END IF
END IF

' === 0x1D6D5: cell 9 in map view mode, center (6, 6) ===
IF cell_code = 9 AND raft_view = 1 AND i = 6 AND j = 6 THEN
    FOR jj = 5 TO 7
        FOR ii = 5 TO 7
            t2 = g_map(ii, jj)
            IF INSTR(kWalkCells, STR$(t2) + " ") THEN
                IF t2 = 9 THEN GOTO next_cell
            g_view_cell_src_x = ii
            g_view_cell_src_y = jj
            g_view_cell_x = ii + g_view_center_x - 1
            g_view_cell_y = jj + g_view_center_y - 1
            g_view_cell_base& = g_view_cell_x
            g_view_row_base& = g_view_cell_y
            g_view_stride& = g_view_cell_base& + (g_view_row_base& - 1) * 1024
            GET #5, g_view_stride&, view_cell_code
            draw_map_view
            PUT (g_cell_x(g_view_cell_src_x), g_cell_y(g_view_cell_src_y)), g_tile(1, g_map(g_view_cell_src_x, g_view_cell_src_y)), PSET
            PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
            k2 = 0
            FOR y2 = 89 TO 104
                FOR x2 = 89 TO 104
                    k2 = k2 + 1
                    IF g_tilemap(k2, player_frame) <> &H53 THEN
                        PSET (x2, y2), g_tilemap(k2, player_frame)
                    END IF
                NEXT x2
            NEXT y2
            PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
            update_clock_line
            raft_view = 0
            GOTO map_done
            END IF
next_cell:
        NEXT ii
    NEXT jj
    show_hint_line
    PRINT "Must be near land or port!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1D96C: take item (cell_code = &H38, &H5D, &H64) ===
IF cell_code = &H38 OR cell_code = &H5D OR cell_code = &H64 THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "Y" THEN
        g_buf_a$(g_ui_a, g_ui_b) = "BERRYA.ITM"
        SOUND 3000, .5
        show_hint_line
        PRINT "Picked!";
        update_clock_line
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        GOTO map_done
    END IF
    show_hint_line
    COLOR 19
    PRINT "Can't pick any. My pack's full!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1DA79: shovel ===
IF cell_code = &H3C AND g_gm_equip$(1, 2) = "SHOVEL.ITM" THEN
    h = &H153
    GOSUB refresh_view
    SOUND 3000, .5
    GOTO map_done
END IF

' === 0x1DAB5: "No time to sit, Guildmaster!" (&H84..&H87) ===
IF cell_code > &H83 AND cell_code < &H88 THEN
    show_hint_line
    COLOR 200
    PRINT "No time to sit, Guildmaster!";
    SOUND 3000, .5
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1DB33: "Just some clothes I don't need." (&HB5, &HB6) ===
IF cell_code = &HB5 OR cell_code = &HB6 THEN
    show_hint_line
    COLOR 19
    PRINT "Just some clothes I don't need.";
    SOUND 3000, .5
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1DBAE: view transitions (recalc bases and parse flag) ===
IF cell_code = &HD2 OR cell_code = &HDB OR cell_code = &HDC OR cell_code = &HFA OR cell_code = &H10B OR cell_code = &H117 OR cell_code = &HF4 OR cell_code = &HFE THEN
    g_view_base& = i + g_view_center_x - 1
    g_view_base2& = j + g_view_center_y - 1
    prepare_view_bases
    g_parse_flag = 1
    GOTO map_done
END IF

' === 0x1DC14: "What ART thou suggesting??" (&H109, &H10A) ===
IF cell_code = &H109 OR cell_code = &H10A THEN
    show_hint_line
    COLOR 200
    PRINT "What ART thou suggesting??";
    SOUND 3000, .5
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1DC90: "Just some junk I don't need." (&HFB) ===
IF cell_code = &HFB THEN
    show_hint_line
    COLOR 19
    PRINT "Just some junk I don't need.";
    SOUND 3000, .5
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1DD04: scroll (cell_code = &H112, &H12B) ===
IF cell_code = &H112 OR cell_code = &H12B THEN
    g_action_flag = 0
    g_view_base& = i + g_view_center_x - 1
    g_view_base2& = j + g_view_center_y - 1
    RESTORE 73
    FOR i3 = 1 TO 25
        READ r&, c&
        IF r& = g_view_base& AND c& = g_view_base2& THEN
            s1$ = STR$(i3)
            s1$ = RIGHT$(s1$, LEN(s1$) - 1)
            nm$ = "SCROLL" + s1$ + ".DAT"
        END IF
    NEXT i3
    CLOSE #2
    IF nm$ = "SCROLL11.DAT" THEN g_action_flag = 1
    IF nm$ = "SCROLL23.DAT" THEN g_action_flag = 2
    OPEN nm$ FOR RANDOM AS #2 LEN = 962
    GET #2, 1, sv$
    CLOSE #2
    CLS
    PALETTE 0, &H1923&
    PALETTE 7, &HB15&
    COLOR 7
    PRINT sv$;
    update_clock_line
    update_clock_line
    update_clock_line
    DO
        text_block_mode3 cursor_y, cursor_x, v2, v3
    LOOP WHILE v2 = 0
    CLS
    k4 = 0
    DEF SEG = VARSEG(palette_buffer(0))
    FOR i2 = 0 TO 255
        OUT &H3C8, i2
        OUT &H3C9, PEEK(k4)
        OUT &H3C9, PEEK(k4 + 1)
        OUT &H3C9, PEEK(k4 + 2)
        k4 = k4 + 3
    NEXT i2
    DEF SEG
    text_block_mode0
    d1 = 2
    d2 = 2
    d3 = &HBA
    d4 = &H12F
    dialog_frame d1, d2, d3, d4
    text_block_mode2
    set_graph_mode
    IF g_action_flag = 1 THEN
        show_hint_line
        COLOR 200
        PRINT "Whoever wrote that is a jerk!!";
        SOUND 2000, 1
        SOUND 12000, 1
        SOUND 2000, 1
        update_clock_line
        g_action_flag = 0
    END IF
    IF g_action_flag = 2 THEN
        show_hint_line
        COLOR 200
        PRINT "Oops! I forgot I left that here.";
        SOUND 2000, 1
        SOUND 12000, 1
        SOUND 2000, 1
        update_clock_line
        g_action_flag = 0
    END IF
    GOTO map_done
END IF

' === 0x1DFE8: douse/wet (cell_code = &H100..&H102) ===
IF cell_code = &H100 OR cell_code = &H101 OR cell_code = &H102 THEN
    IF g_gm_equip$(1, 2) = "BUCKW.ITM" THEN
        g_gm_equip$(1, 2) = "BUCKE.ITM"
        h = INT(RND(1) * 5 + 1)
        GOSUB refresh_view
        show_hint_line
        PRINT "Doused!";
        SOUND 3000, .5
        GOTO map_done
    END IF
END IF

' === 0x1E078: flare outdoors (cell_code = 1..5) ===
IF cell_code > 0 AND cell_code < 6 AND g_gm_equip$(1, 2) = "FLARE.ITM" AND g_view_target_y < &H300 THEN
    show_hint_line
    PRINT "Flares work only indoors!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1E104: flare underground (cell_code = 1..5) ===
IF cell_code > 0 AND cell_code < 6 AND g_gm_equip$(1, 2) = "FLARE.ITM" AND g_view_target_y >= &H300 THEN
    g_buf_b$(1, 2) = g_gm_equip$(1, 2)
    h = &H100
    GOSUB refresh_view
    show_hint_line
    PRINT "It worked!";
    SOUND 3000, .5
    GOTO map_done
END IF

' === 0x1E186: bucket with water (cell_code = &H108) ===
IF cell_code = &H108 AND g_gm_equip$(1, 2) = "BUCKW.ITM" THEN
    g_gm_equip$(1, 2) = "BUCKE.ITM"
    h = INT(RND(1) * 2 + 1)
    IF h = 1 THEN
        h = &H11C
        GOSUB refresh_view
    END IF
    IF h = 2 THEN
        h = &H126
        GOSUB refresh_view
    END IF
    show_hint_line
    PRINT "It grew!";
    SOUND 3000, .5
    GOTO map_done
END IF

' === 0x1E225: Worvenroot (cell_code = &H11C) ===
IF cell_code = &H11C THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "Y" THEN
        g_buf_a$(g_ui_a, g_ui_b) = "HERB1.ITM"
        h = &H108
        GOSUB refresh_view
        SOUND 3000, .5
        show_hint_line
        PRINT "Worvenroot picked!";
        update_clock_line
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        GOTO map_done
    END IF
    show_hint_line
    COLOR 19
    PRINT "Can't pick any. My pack's full!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1E32F: Ingplant (cell_code = &H126) ===
IF cell_code = &H126 THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "Y" THEN
        g_buf_a$(g_ui_a, g_ui_b) = "HERB2.ITM"
        h = &H108
        GOSUB refresh_view
        SOUND 3000, .5
        show_hint_line
        PRINT "Ingplant picked!";
        update_clock_line
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        GOTO map_done
    END IF
    show_hint_line
    COLOR 19
    PRINT "Can't pick any. My pack's full!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1E439: "hidden" coordinates of chests/scrolls ===
hidden_flag = 0
g_view_base& = i + g_view_center_x - 1
g_view_base2& = j + g_view_center_y - 1
IF g_view_base& = &H1B1 AND g_view_base2& = &H37D THEN hidden_flag = 1
IF g_view_base& = &H196 AND g_view_base2& = &H33F THEN hidden_flag = 1
IF g_view_base& = &H91 AND g_view_base2& = &H28D THEN hidden_flag = 1
IF g_view_base& = &H272 AND g_view_base2& = &H322 THEN hidden_flag = 1
IF g_view_base& = &H273 AND g_view_base2& = &H322 THEN hidden_flag = 1
IF g_view_base& = &H272 AND g_view_base2& = &H323 THEN hidden_flag = 1
IF g_view_base& = &H273 AND g_view_base2& = &H323 THEN hidden_flag = 1
IF g_view_base& = &HCC AND g_view_base2& = &H10A THEN hidden_flag = 1
IF g_view_base& = &H7A AND g_view_base2& = &H6B THEN hidden_flag = 1
IF g_view_base& = &H18A AND g_view_base2& = &H82 THEN hidden_flag = 1
IF g_view_base& = &H15A AND g_view_base2& = &H3BB THEN hidden_flag = 1
IF g_view_base& = &H5E AND g_view_base2& = &H2A2 THEN hidden_flag = 1

' === 0x1E63F: dig with shovel ===
IF g_gm_equip$(1, 2) = "SHOVEL.ITM" AND (cell_code = 1 OR cell_code = 2 OR cell_code = 3 OR cell_code = 4 OR cell_code = 5 OR cell_code = &H153) THEN
    IF hidden_flag = 1 THEN
        show_hint_line
        COLOR 19
        PRINT "A buried chest!";
        SOUND 4000, 1
        update_clock_line
        h = &HDB
        GOSUB refresh_view
        GOTO map_done
    END IF
    h = &H3C
    GOSUB refresh_view
    SOUND 3000, .5
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1E71A: wet the bucket (cell_code = 1..5, &H153) ===
IF g_gm_equip$(1, 2) = "BUCKW.ITM" AND (cell_code = 1 OR cell_code = 2 OR cell_code = 3 OR cell_code = 4 OR cell_code = 5 OR cell_code = &H153) THEN
    g_gm_equip$(1, 2) = "BUCKE.ITM"
    h = &H10F
    show_hint_line
    COLOR 19
    PRINT "'Tis wet, now!";
    SOUND 3000, .5
    update_clock_line
    h = &H10F
    GOSUB refresh_view
    GOTO map_done
END IF

' === 0x1E7AD: wet the bucket in water (cell_code = 11..20) ===
IF g_gm_equip$(1, 2) = "BUCKW.ITM" AND cell_code < 21 AND cell_code > 10 THEN
    g_gm_equip$(1, 2) = "BUCKE.ITM"
    h = &H10F
    show_hint_line
    COLOR 19
    PRINT "'Tis wet, now!";
    SOUND 3000, .5
    update_clock_line
    h = &H62
    GOSUB refresh_view
    GOTO map_done
END IF

' === 0x1E829: clover (cell_code = &H12F) - dialog with TALK ===
IF cell_code = &H12F THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "Y" THEN
        g_buf_a$(g_ui_a, g_ui_b) = "CLOVER1.ITM"
        h = &H144
        GOSUB refresh_view
        SOUND 3000, .5
        show_hint_line
        PRINT "Picked!";
        update_clock_line
        update_clock_line
        g_dialog_active = 1
        dialog_scene_flag = 2
        talk_main
        text_block_mode0
        d5 = 2
        d6 = 2
        d7 = &HBA
        d8 = &H12F
        dialog_frame d5, d6, d7, d8
        text_block_mode2
        dialog_scene_flag = 1
        update_clock_line
        GOTO map_done
    END IF
    show_hint_line
    COLOR 19
    PRINT "No use! My pack's full!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1E94A: PICK.ITM - hidden cave (&H163, &H184) ===
hidden_flag = 0
g_view_base& = i + g_view_center_x - 1
g_view_base2& = j + g_view_center_y - 1
IF g_view_base& = &H364 AND g_view_base2& = &H179 THEN hidden_flag = 2
IF g_view_base& = &H8C AND g_view_base2& = &H64 THEN hidden_flag = 2
IF g_gm_equip$(1, 2) = "PICK.ITM" AND cell_code = &H163 AND hidden_flag = 1 THEN
    h = &H161
    GOSUB refresh_view
    show_hint_line
    COLOR 19
    PRINT "A hidden cave!!";
    SOUND 4000, 1
    update_clock_line
    GOTO map_done
END IF
IF g_gm_equip$(1, 2) = "PICK.ITM" AND cell_code = &H184 AND hidden_flag = 2 THEN
    h = &H182
    GOSUB refresh_view
    show_hint_line
    COLOR 19
    PRINT "A hidden cave!!";
    SOUND 4000, 1
    update_clock_line
    GOTO map_done
END IF
IF g_gm_equip$(1, 2) = "PICK.ITM" THEN
    show_hint_line
    PRINT "Nothing loose to chop!";
    BEEP
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1EAF2: locked lock (&H13A) ===
IF g_gm_equip$(1, 2) <> "LOCKPICK.ITM" AND cell_code = &H13A THEN
    show_hint_line
    PRINT "Locked!";
    SOUND 700, 1
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF
IF g_gm_equip$(1, 2) = "LOCKPICK.ITM" AND cell_code = &H13A THEN
    IF INT(RND(1) * 9 + 1) = 1 THEN
        SOUND 1000, 1
        SOUND 500, 1
        SOUND 200, 1
        SOUND 47, 1
        show_hint_line
        g_buf_b$(1, 2) = g_gm_equip$(1, 2)
        PRINT "Pick broke!";
        update_clock_line
        PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
        GOTO map_done
    END IF
    IF INT(RND(1) * 3 + 1) <> 1 THEN
        h = &HDF
        GOSUB refresh_view
        show_hint_line
        PRINT "Unlocked!";
        SOUND 3000, .5
        update_clock_line
        GOTO map_done
    END IF
    show_hint_line
    SOUND 400, 1
    PRINT "Pick attempt failed!";
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF

' === 0x1ED37: artifact ARTIFA1.ITM on cell 10 ===
g_view_base& = i + g_view_center_x - 1
g_view_base2& = j + g_view_center_y - 1
IF cell_code = 10 AND g_gm_equip$(1, 2) = "ARTIFA1.ITM" THEN
    IF (g_view_base& = &H1A6 AND g_view_base2& = &H362) _
        OR (g_view_base& = &H1A5 AND g_view_base2& = &H363) _
        OR (g_view_base& = &H1A6 AND g_view_base2& = &H363) _
        OR (g_view_base& = &H1A7 AND g_view_base2& = &H363) _
        OR (g_view_base& = &H1A6 AND g_view_base2& = &H364) THEN
        h = &H100
        GOSUB refresh_view
        g_buf_b$(1, 2) = g_gm_equip$(1, 2)
        g_far_cnt = g_far_cnt + 1
        FOR k5 = 100 TO 3000 STEP 80
            SOUND k5, 1
        NEXT k5
        IF g_far_cnt = 5 THEN
            h = &HD2
            i = &H1A6 - g_view_center_x + 1
            j = &H363 - g_view_center_y + 1
            GOSUB refresh_view
            FOR k5 = 3000 TO 100 STEP -80
                SOUND k5, .5
            NEXT k5
        END IF
        GOTO map_done
    END IF
END IF

' === 0x1EED3: fill bucket with water ===
RESTORE 70
FOR k6 = 1 TO 32
    READ rd%
    IF cell_code = rd% AND g_gm_equip$(1, 2) = "BUCKE.ITM" THEN GOTO got_bucket
NEXT k6
GOTO try_fpole

got_bucket:
g_gm_equip$(1, 2) = "BUCKW.ITM"
show_hint_line
PRINT "Bucket now filled!";
SOUND 3000, .5
update_clock_line
PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
GOTO map_done

' === 0x1EF96: fishing (FPOLE) ===
try_fpole:
RESTORE 70
FOR k6 = 1 TO 32
    READ rd%
    IF cell_code = rd% AND g_gm_equip$(1, 2) = "FPOLE.ITM" THEN GOTO got_fish
NEXT k6
GOTO bleep_only

got_fish:
IF INT(RND(1) * 3 + 1) <> 1 THEN
    show_hint_line
    SOUND 600, 1
    PRINT "They're not biting!";
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF
h2 = INT(RND(1) * 2 + 1)
IF h2 = 1 THEN fish$ = "FISH1.ITM"
IF h2 = 2 THEN fish$ = "FISH2.ITM"
g_item_name$ = "GREY.ITM"
init_ui_table
IF g_dlg_resp$ = "Y" THEN
    g_buf_a$(g_ui_a, g_ui_b) = fish$
    SOUND 3000, .5
    show_hint_line
    IF h2 = 1 THEN PRINT "A trout!";
    IF h2 = 2 THEN PRINT "A bluefish!";
    update_clock_line
    PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
    GOTO map_done
END IF
show_hint_line
COLOR 19
PRINT "Got one but my pack's full!";
BEEP
update_clock_line
PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
GOTO map_done

' LEN=&H3C2, GET #2, palette DEF SEG=VARSEG + OUT &H3C8/&H3C9, text_block),
' BUCKW.ITM/BUCKE.ITM (&H100..&H102), HERB1/2.ITM (&H11C, &H126),
' CLOVER1.ITM + blTALK_main (&H12F), PICK/LOCKPICK (&H13A, &H153, &H163,
' &H182, &H184), FPOLE/FISH (&H1A5..&H1A7)
GOTO map_done

bleep_only:
BEEP
PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
GOTO map_done

' === 0x1F20C: GOSUB sound sequence "a" ===
scroll_delay_seq_a:
SOUND 1200, .5
SOUND 12000, .5
SOUND 300, .5
SOUND 12000, .5
SOUND 150, .5
RETURN

' === 0x1F253: GOSUB sound sequence "b" ===
scroll_delay_seq_b:
SOUND 2200, .5
SOUND 12000, .5
SOUND 1300, .5
SOUND 12000, .5
SOUND 850, .5
RETURN

' === 0x1F29A: GOSUB sound sequence "c" (3 repeats of .3) ===
scroll_delay_seq_c:
FOR q = 1 TO 3
    SOUND 1700, .3
    SOUND 12000, .3
    SOUND 700, .3
    SOUND 12000, .3
    SOUND 350, .3
NEXT q
RETURN

' === 0x1F2F3: GOSUB redraw cell (i, j), putting h into it ===
refresh_view:
g_view_base& = i + g_view_center_x - 1
g_view_base2& = j + g_view_center_y - 1
p& = g_view_base& + (g_view_base2& - 1) * 1024
g_map(i, j) = h
PUT #1, p&, h
PUT (g_cell_x(i), g_cell_y(j)), g_tile(1, h), PSET
PUT (g_cell_scr_x(3), g_cell_scr_y(3)), g_screen_tiles(1, 3), PSET
update_clock_line
RETURN

map_done:
END SUB

' DATA tables (source lines 70..77) are at the top of the file:
'   70..72 - 32 water cell codes for RESTORE 70 (BUCKE / FPOLE);
'   73..77 - 25 scroll coordinate pairs for RESTORE 73 (SCROLL<i3>.DAT).
