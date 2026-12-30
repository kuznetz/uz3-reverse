REM $DYNAMIC
' INVNTORY - module image of original\ULTIZURK.EXE (window 0x0EA00..0x132B0, 18608 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' One large body inv_main (frame 0xA8 = 84 slots, 16 string locals)
' and GOSUB block print_hint_line (0x13260: near call/ret; it must be preceded by
' GOTO final_exit, otherwise BC does not emit jmp to the epilogue 0x1329B).
' No DIM declarations in the module: arrays and scalars are declared in GAME,
' here - COMMON SHARED. DATA lines 70..87 (18 records) are numbered.
DEFINT A-Z

DECLARE SUB inv_main ()
DECLARE SUB clear_window_clock ()
DECLARE SUB text_block_mode3 (a, b, c, d)
DECLARE SUB update_view_sizes ()
DECLARE SUB update_clock_line ()
DECLARE SUB anim_phase_key_2ef9 ()
DECLARE SUB scan_map_cells ()
DECLARE SUB parse_option_tokens ()
DECLARE SUB text_block_mode0 ()
DECLARE SUB dialog_frame (a, b, c, d)
DECLARE SUB text_block_mode2 ()
DECLARE SUB anim_tick ()
DECLARE SUB prepare_view_bases ()
DECLARE SUB shift_text_block_back ()
DECLARE SUB shift_text_block_fwd ()
DECLARE SUB set_vga_palette ()
DECLARE SUB talk_main ()

' --- arrays (declared in GAME) ---
COMMON SHARED g_tile()               ' DGROUP:0050 - tiles 130x480 (2D)
COMMON SHARED g_map()                ' DGROUP:007E - map 12x12 (2D)
COMMON SHARED g_marker_buf()         ' DGROUP:00DA - cell buffer (1D, 256)
COMMON SHARED g_cell_x()             ' DGROUP:0108 - screen X of cell (1D, 11)
COMMON SHARED g_cell_y()             ' DGROUP:0136 - screen Y of cell (1D, 11)
COMMON SHARED g_tiles_3()            ' DGROUP:01A2 - random tiles (2D 130x2)
COMMON SHARED g_tilemap()            ' DGROUP:036E - tileset tile table (2D)
COMMON SHARED g_wx_a()               ' DGROUP:0778 - X of GM window cells (1D, 4)
COMMON SHARED g_wy_a()               ' DGROUP:07A6 - Y of GM window cells (1D, 4)
COMMON SHARED g_wx_b()               ' DGROUP:07D4 - X of LO window cells (1D, 4)
COMMON SHARED g_wy_b()               ' DGROUP:0802 - Y of LO window cells (1D, 4)
COMMON SHARED g_wx_c()               ' DGROUP:0830 - X of BO window cells (1D, 3)
COMMON SHARED g_wy_c()               ' DGROUP:085E - Y of BO window cells (1D, 3)
COMMON SHARED g_wx_d()               ' DGROUP:088C - X of GM slots (1D, 3)
COMMON SHARED g_wy_d()               ' DGROUP:08BA - Y of GM slots (1D, 3)
COMMON SHARED g_wx_e()               ' DGROUP:08E8 - X of LO slots (1D, 3)
COMMON SHARED g_wy_e()               ' DGROUP:0916 - Y of LO slots (1D, 3)
COMMON SHARED g_tmp$()               ' DGROUP:0944 - swap buffer (2D, strings)
COMMON SHARED g_pal&()               ' DGROUP:0972 - palette (1D, 30 LONG)
COMMON SHARED g_screen_tiles()       ' DGROUP:09A0 - PUT buffer (2D 130x23)
COMMON SHARED g_cell_scr_x()         ' DGROUP:09CE - screen X of cell (1D, 23)
COMMON SHARED g_cell_scr_y()         ' DGROUP:09FC - screen Y of cell (1D, 23)
COMMON SHARED g_sprite()             ' DGROUP:0A2A - item picture (2D 130x1)
COMMON SHARED g_pal_buf()            ' DGROUP:0A58 - palette buffer (1D)
COMMON SHARED g_invlo$()             ' DGROUP:0A90 - inventory INVLO (2D)
COMMON SHARED g_buf_a$()             ' DGROUP:0ABE - inventory INVGM (2D)
COMMON SHARED g_invbox$()            ' DGROUP:0AEC - inventory INVBOX (2D)
COMMON SHARED g_gm_equip$()          ' DGROUP:0B1A - worn INVARMGM (2D)
COMMON SHARED g_losi_equip$()        ' DGROUP:0B48 - worn INVARMLO (2D)

' --- DGROUP strings ---
COMMON SHARED g_walk_cells$          ' DGROUP:0A86 - list of cell codes
COMMON SHARED g_clock$               ' DGROUP:03D4 - time string
COMMON SHARED g_dlg_resp$            ' DGROUP:0192
COMMON SHARED g_item_name$           ' DGROUP:0196

' --- scalars ---
COMMON SHARED g_ui_a                 ' DGROUP:019A
COMMON SHARED g_ui_b                 ' DGROUP:019C
COMMON SHARED g_crt_bound_lo         ' DGROUP:039C
COMMON SHARED g_crt_bound_lo2        ' DGROUP:039E
COMMON SHARED g_crt_src_lo           ' DGROUP:03A0
COMMON SHARED g_crt_src_lo2          ' DGROUP:03A2
COMMON SHARED g_work_buf_3d2         ' DGROUP:03D2 - X of text block
COMMON SHARED g_view_base&           ' DGROUP:0B7E
COMMON SHARED g_view_base2&          ' DGROUP:0B82
COMMON SHARED g_view_stride&         ' DGROUP:0B8E
COMMON SHARED g_window_state         ' DGROUP:0B96
COMMON SHARED g_anim_phase           ' DGROUP:0B98
COMMON SHARED g_anim_aux             ' DGROUP:0B9C
COMMON SHARED g_tileset              ' DGROUP:0BB4
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_view_target_x        ' DGROUP:0BDE
COMMON SHARED g_view_target_y        ' DGROUP:0BE0
COMMON SHARED g_view_cell_src_x      ' DGROUP:0BEA
COMMON SHARED g_view_cell_src_y      ' DGROUP:0BEC
COMMON SHARED g_step_a               ' DGROUP:0BA8
COMMON SHARED g_step_b               ' DGROUP:0BAA
COMMON SHARED g_cursor_shape         ' DGROUP:0BCC
COMMON SHARED g_monsters_unlocked    ' DGROUP:0BE4
COMMON SHARED g_gm_attack            ' DGROUP:0C02
COMMON SHARED g_losi_attack          ' DGROUP:0C04
COMMON SHARED g_monsters_active      ' DGROUP:0C08
COMMON SHARED g_map_view_mode        ' DGROUP:0C0E
COMMON SHARED g_parse_flag           ' DGROUP:0C24
COMMON SHARED g_gm_ac                ' DGROUP:0C26 - GM defense total
COMMON SHARED g_losi_ac              ' DGROUP:0C28 - LO defense total
COMMON SHARED g_gm_str               ' DGROUP:0C2E
COMMON SHARED g_gm_int               ' DGROUP:0C30
COMMON SHARED g_gm_hp                ' DGROUP:0C32 - GM mana
COMMON SHARED g_gm_mana              ' DGROUP:0C34
COMMON SHARED g_gm_face              ' DGROUP:0C38
COMMON SHARED g_losi_str             ' DGROUP:0C3A
COMMON SHARED g_losi_int             ' DGROUP:0C3C
COMMON SHARED g_losi_hp              ' DGROUP:0C3E - LO mana
COMMON SHARED g_losi_mana            ' DGROUP:0C42
COMMON SHARED g_losi_kills           ' DGROUP:0C44
COMMON SHARED g_losi_face            ' DGROUP:0C46
COMMON SHARED g_gm_str_lvl           ' DGROUP:0C48
COMMON SHARED g_gm_int_lvl           ' DGROUP:0C4A
COMMON SHARED g_gm_mana_max          ' DGROUP:0C4C
COMMON SHARED g_gm_hp_max            ' DGROUP:0C4E
COMMON SHARED g_losi_str_lvl         ' DGROUP:0C50
COMMON SHARED g_losi_int_lvl         ' DGROUP:0C52
COMMON SHARED g_losi_mana_max        ' DGROUP:0C54
COMMON SHARED g_losi_hp_max          ' DGROUP:0C56
COMMON SHARED g_dialog_flag_a        ' DGROUP:0C5A
COMMON SHARED g_dialog_active        ' DGROUP:0C5C
COMMON SHARED g_timeout!             ' DGROUP:0C64 - SINGLE, purse

' --- DATA: armor/weapons/food ---
' 70..83 - item tables (defense/prices), 84..87 - food (15 records).
70 DATA BAGBOX,HELMBOX,ARMORBOX,WEAPBOX,GREY,SHEBOX,BAGBOX,SHOEBOX,BAGBOX
71 DATA HELM1,1,HELM2,3,HELM3,5,HELM4,7,HELM5,1,HELM6,3,HELM7,5
72 DATA SHEILD1,1,SHEILD2,3,SHEILD3,5,SHEILD4,7,SHEILD5,1,SHEILD6,3,SHEILD7,5
73 DATA ARMOR1,1,ARMOR2,3,ARMOR3,5,ARMOR4,7,ARMOR5,1,ARMOR6,3,ARMOR7,5
74 DATA SHOES1,1,SHOES2,3,SHOES3,4,SHOES4,7,JACKCAP,9
75 DATA BOOMA1,5,BOOMA2,10,BOOMA3,20,CLUB,8,SWORD1,10
76 DATA SWORD2,18,MACE,9,AXE,20,KNIFE1,2,PIKE1,25
77 DATA STAR1,3,STAR2,8,STAR3,15,RANSEUR,14,SWORD3,60,SWORD4,20
78 DATA SWORD5,30,SWORD6,27,SWORD7,18,BARDICHE,15,BECDEC,18
79 DATA BILL,15,FAUCHARD,12,GLAIVE,14,GUISARME,12,HALBERD,20
80 DATA HOOKF,20,LUCERN,15,PARTISAN,20,SPETUM,12,VOULGE,12
81 DATA SCOURGE,7,MORN1,20,JAVELIN,12,FLAIL,18,LANCE,50,TRIDENT,30
82 DATA WHIP,7,SUNFIRE,100
83 DATA ENDLIST,0
84 DATA FOOD1.ITM,GRAPES1.ITM,BANBAN.ITM,APPLE.ITM
85 DATA MUTTON.ITM,CHEESE.ITM,WATERMEL.ITM
86 DATA JERKY.ITM,FISH1.ITM,FISH2.ITM,FOOD2.ITM,BERRYA.ITM
87 DATA LOLLIPOP.ITM,HERB1.ITM,HERB2.ITM

SUB inv_main
' === 0xEA66: soft sound on first entry ===
IF g_parse_flag = 0 THEN SOUND 4000, .5

' === 0xEA7D: splash: random tiles of cells 1..14, tiles 15..21, 23 ===
FOR i = 1 TO 14
    PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_tiles_3(1, INT(RND(1) * 3)), PSET
NEXT i
FOR i = 15 TO 21 STEP 2
    PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_screen_tiles(1, i), PSET
NEXT i
PUT (g_cell_scr_x(23), g_cell_scr_y(23)), g_screen_tiles(1, 23), PSET

' === 0xEB81: frames of GM and LO windows ===
redraw_all:
LINE (g_wx_a(1) - 2, g_wy_a(1) - 2)-(g_wx_a(4) + 17, g_wy_a(4) + 17), 111, B
LINE (g_wx_a(1) - 3, g_wy_a(1) - 3)-(g_wx_a(4) + 18, g_wy_a(4) + 18), 109, B
LINE (g_wx_a(1) - 4, g_wy_a(1) - 4)-(g_wx_a(4) + 19, g_wy_a(4) + 19), 111, B
LINE (g_wx_a(1) - 1, g_wy_a(1) - 1)-(g_wx_a(4) + 16, g_wy_a(4) + 16), 7, BF
LINE (g_wx_b(1) - 2, g_wy_b(1) - 2)-(g_wx_b(4) + 17, g_wy_b(4) + 17), 111, B
LINE (g_wx_b(1) - 3, g_wy_b(1) - 3)-(g_wx_b(4) + 18, g_wy_b(4) + 18), 109, B
LINE (g_wx_b(1) - 4, g_wy_b(1) - 4)-(g_wx_b(4) + 19, g_wy_b(4) + 19), 111, B
LINE (g_wx_b(1) - 1, g_wy_b(1) - 1)-(g_wx_b(4) + 16, g_wy_b(4) + 16), 7, BF

' === 0xEE81: contents of GM window (4x4) ===
FOR jj = 1 TO 4
    FOR ii = 1 TO 4
        CLOSE #7
        f$ = g_buf_a$(ii, jj)
        IF g_buf_a$(ii, jj) = "GREY.ITM" THEN
            LINE (g_wx_a(ii), g_wy_a(jj))-(g_wx_a(ii) + 15, g_wy_a(jj) + 15), 7, BF
        ELSE
            OPEN f$ FOR RANDOM AS #7 LEN = 2
            FOR k = 1 TO 130
                GET #7, k, g_sprite(k, 1)
            NEXT k
            PUT (g_wx_a(ii), g_wy_a(jj)), g_sprite(1, 1), PSET
        END IF
    NEXT ii
NEXT jj
CLOSE #7

' === 0xEFCD: contents of LO window (4x4) ===
FOR jj = 1 TO 4
    FOR ii = 1 TO 4
        CLOSE #8
        f$ = g_invlo$(ii, jj)
        IF g_invlo$(ii, jj) = "GREY.ITM" THEN
            LINE (g_wx_b(ii), g_wy_b(jj))-(g_wx_b(ii) + 15, g_wy_b(jj) + 15), 7, BF
        ELSE
            OPEN f$ FOR RANDOM AS #8 LEN = 2
            FOR k = 1 TO 130
                GET #8, k, g_sprite(k, 1)
            NEXT k
            PUT (g_wx_b(ii), g_wy_b(jj)), g_sprite(1, 1), PSET
        END IF
    NEXT ii
NEXT jj
CLOSE #8

' === 0xF119: inventory menu main loop ===
menu_loop:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes

' cell 23 - inventory/armor screen
IF g_cell_scr_x(23) <= g_crt_bound_lo2 AND g_cell_scr_x(23) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(23) <= g_crt_bound_lo AND g_cell_scr_y(23) + 15 >= g_crt_bound_lo AND v2 <> 0 THEN GOTO armor_screen

' cell 17 - "move item"
IF g_cell_scr_x(17) <= g_crt_bound_lo2 AND g_cell_scr_x(17) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(17) <= g_crt_bound_lo AND g_cell_scr_y(17) + 15 >= g_crt_bound_lo AND v2 <> 0 THEN
    PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 18), PSET
    SOUND 4000, .5
    update_clock_line
    GOTO map_screen
END IF

' cell 19 - "wear/take"
IF g_cell_scr_x(19) <= g_crt_bound_lo2 AND g_cell_scr_x(19) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(19) <= g_crt_bound_lo AND g_cell_scr_y(19) + 15 >= g_crt_bound_lo AND v2 <> 0 THEN
    PUT (g_cell_scr_x(19), g_cell_scr_y(19)), g_screen_tiles(1, 20), PSET
    SOUND 4000, .5
    update_clock_line
    GOTO move_screen
END IF

' cell 21 - "wear/remove"
IF g_cell_scr_x(21) <= g_crt_bound_lo2 AND g_cell_scr_x(21) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(21) <= g_crt_bound_lo AND g_cell_scr_y(21) + 15 >= g_crt_bound_lo AND v2 <> 0 THEN
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 22), PSET
    SOUND 4000, .5
    update_clock_line
    GOTO wear_screen
END IF

' cell 15 - "take from map"
IF g_cell_scr_x(15) <= g_crt_bound_lo2 AND g_cell_scr_x(15) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(15) <= g_crt_bound_lo AND g_cell_scr_y(15) + 15 >= g_crt_bound_lo AND v2 <> 0 THEN
    PUT (g_cell_scr_x(15), g_cell_scr_y(15)), g_screen_tiles(1, 16), PSET
    SOUND 4000, .5
    update_clock_line
    GOTO take_screen
END IF
IF v3 <> 0 THEN
    PUT (g_cell_scr_x(16), g_cell_scr_y(16)), g_screen_tiles(1, 16), PSET
    GOTO take_screen
END IF
GOTO menu_loop

' === 0xF4E7: "Select item to move" screen ===
move_screen:
GOSUB print_hint_line
PRINT "Select item to move:";
move_pick:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_a(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_a(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_a(j3) <= g_crt_bound_lo THEN
                    IF g_wy_a(j3) + 17 >= g_crt_bound_lo THEN
                        IF LEFT$(g_buf_a$(i3, j3), 4) <> "GREY" THEN
                            IF v2 <> 0 THEN
                                s$ = g_buf_a$(i3, j3)
                                t$ = "GM"
                                SOUND 4000, 1
                                GOSUB print_hint_line
                                PRINT "Select spot to move to:";
                                update_clock_line
                                GOTO move_dest
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_b(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_b(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_b(j3) <= g_crt_bound_lo THEN
                    IF g_wy_b(j3) + 17 >= g_crt_bound_lo THEN
                        IF LEFT$(g_invlo$(i3, j3), 4) <> "GREY" THEN
                            IF v2 <> 0 THEN
                                s$ = g_invlo$(i3, j3)
                                t$ = "LO"
                                SOUND 4000, 1
                                GOSUB print_hint_line
                                PRINT "Select spot to move to:";
                                update_clock_line
                                GOTO move_dest
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
FOR j3 = 1 TO 3
    FOR i3 = 1 TO 3
        IF g_parse_flag <> 1 THEN GOTO move_no_bo
        IF g_wx_c(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_c(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_c(j3) <= g_crt_bound_lo THEN
                    IF g_wy_c(j3) + 17 >= g_crt_bound_lo THEN
                        IF LEFT$(g_invbox$(i3, j3), 4) <> "GREY" THEN
                            IF v2 <> 0 THEN
                                s$ = g_invbox$(i3, j3)
                                t$ = "BO"
                                SOUND 4000, 1
                                GOSUB print_hint_line
                                PRINT "Select spot to move to:";
                                update_clock_line
                                GOTO move_dest
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
move_no_bo:
    NEXT i3
NEXT j3
IF v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "Nothing!";
    BEEP
    PUT (g_cell_scr_x(19), g_cell_scr_y(19)), g_screen_tiles(1, 19), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
GOTO move_pick

' === 0xF882: "Select spot to move to" screen ===
move_dest:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes
FOR j4 = 1 TO 4
    FOR i4 = 1 TO 4
        IF g_wx_a(i4) <= g_crt_bound_lo2 AND g_wx_a(i4) + 17 >= g_crt_bound_lo2 AND g_wy_a(j4) <= g_crt_bound_lo AND g_wy_a(j4) + 17 >= g_crt_bound_lo AND LEFT$(g_buf_a$(i4, j4), 4) = "GREY" AND v2 <> 0 THEN
            s2$ = g_buf_a$(i4, j4)
            t2$ = "GM"
            GOTO move_commit
        END IF
    NEXT i4
NEXT j4
FOR j4 = 1 TO 4
    FOR i4 = 1 TO 4
        IF g_wx_b(i4) <= g_crt_bound_lo2 AND g_wx_b(i4) + 17 >= g_crt_bound_lo2 AND g_wy_b(j4) <= g_crt_bound_lo AND g_wy_b(j4) + 17 >= g_crt_bound_lo AND LEFT$(g_invlo$(i4, j4), 4) = "GREY" AND v2 <> 0 THEN
            s2$ = g_invlo$(i4, j4)
            t2$ = "LO"
            GOTO move_commit
        END IF
    NEXT i4
NEXT j4
FOR j4 = 1 TO 3
    FOR i4 = 1 TO 3
        IF g_parse_flag = 1 AND g_wx_c(i4) <= g_crt_bound_lo2 AND g_wx_c(i4) + 17 >= g_crt_bound_lo2 AND g_wy_c(j4) <= g_crt_bound_lo AND g_wy_c(j4) + 17 >= g_crt_bound_lo AND LEFT$(g_invbox$(i4, j4), 4) = "GREY" AND v2 <> 0 THEN
            s2$ = g_invbox$(i4, j4)
            t2$ = "BO"
            GOTO move_commit
        END IF
    NEXT i4
NEXT j4
IF v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "Blocked!";
    BEEP
    PUT (g_cell_scr_x(19), g_cell_scr_y(19)), g_screen_tiles(1, 19), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
GOTO move_dest

' === 0xFB9A: move item ===
move_commit:
CLOSE #7
SOUND 3600, .5
OPEN "GREY.ITM" FOR RANDOM AS #7 LEN = 2
FOR k2 = 1 TO 130
    GET #7, k2, g_sprite(k2, 1)
NEXT k2
CLOSE #7
IF t$ = "GM" THEN
    g_buf_a$(i3, j3) = "GREY.ITM"
    PUT (g_wx_a(i3), g_wy_a(j3)), g_sprite(1, 1), PSET
END IF
IF t$ = "LO" THEN
    g_invlo$(i3, j3) = "GREY.ITM"
    PUT (g_wx_b(i3), g_wy_b(j3)), g_sprite(1, 1), PSET
END IF
IF t$ = "BO" THEN
    g_invbox$(i3, j3) = "GREY.ITM"
    PUT (g_wx_c(i3), g_wy_c(j3)), g_sprite(1, 1), PSET
END IF
IF t2$ = "GM" THEN
    IF s$ = "COIN1.ITM" OR s$ = "NUG1.ITM" OR s$ = "BAR1.ITM" THEN
        g_buf_a$(i4, j4) = "GREY.ITM"
        PUT (g_wx_a(i4), g_wy_a(j4)), g_sprite(1, 1), PSET
        IF s$ = "COIN1.ITM" THEN g_timeout! = g_timeout! + 1
        IF s$ = "NUG1.ITM" THEN g_timeout! = g_timeout! + 10
        IF s$ = "BAR1.ITM" THEN g_timeout! = g_timeout! + 100
        GOSUB print_hint_line
        COLOR 19
        PRINT "I'll add this to our purse.";
        GOTO move_done
    END IF
END IF
IF t2$ = "LO" THEN
    IF s$ = "COIN1.ITM" OR s$ = "NUG1.ITM" OR s$ = "BAR1.ITM" THEN
        g_invlo$(i4, j4) = "GREY.ITM"
        PUT (g_wx_b(i4), g_wy_b(j4)), g_sprite(1, 1), PSET
        IF s$ = "COIN1.ITM" THEN g_timeout! = g_timeout! + 1
        IF s$ = "NUG1.ITM" THEN g_timeout! = g_timeout! + 10
        IF s$ = "BAR1.ITM" THEN g_timeout! = g_timeout! + 100
        GOSUB print_hint_line
        COLOR 200
        PRINT "I'll add this to our purse.";
        GOTO move_done
    END IF
END IF
OPEN s$ FOR RANDOM AS #7 LEN = 2
FOR k2 = 1 TO 130
    GET #7, k2, g_sprite(k2, 1)
NEXT k2
CLOSE #7
IF t2$ = "GM" THEN
    g_buf_a$(i4, j4) = s$
    PUT (g_wx_a(i4), g_wy_a(j4)), g_sprite(1, 1), PSET
END IF
IF t2$ = "LO" THEN
    g_invlo$(i4, j4) = s$
    PUT (g_wx_b(i4), g_wy_b(j4)), g_sprite(1, 1), PSET
END IF
IF t2$ = "BO" THEN
    g_invbox$(i4, j4) = s$
    PUT (g_wx_c(i4), g_wy_c(j4)), g_sprite(1, 1), PSET
END IF
GOSUB print_hint_line
move_done:
SOUND 4500, .5
PUT (g_cell_scr_x(19), g_cell_scr_y(19)), g_screen_tiles(1, 19), PSET
SOUND 3800, .5
GOTO menu_loop

' === 0x10110: "Select item to wear" screen ===
wear_screen:
GOSUB print_hint_line
PRINT "Select item to wear, blank to remove:";
wear_pick:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_a(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_a(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_a(j3) <= g_crt_bound_lo THEN
                    IF g_wy_a(j3) + 17 >= g_crt_bound_lo THEN
                        IF v2 <> 0 THEN
                            s$ = g_buf_a$(i3, j3)
                            t$ = "GM"
                            SOUND 4000, 1
                            update_clock_line
                            x = i3
                            y = j3
                            GOTO wear_do
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_b(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_b(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_b(j3) <= g_crt_bound_lo THEN
                    IF g_wy_b(j3) + 17 >= g_crt_bound_lo THEN
                        IF v2 <> 0 THEN
                            s$ = g_invlo$(i3, j3)
                            t$ = "LO"
                            SOUND 4000, 1
                            update_clock_line
                            x = i3
                            y = j3
                            GOTO wear_do
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
IF v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "Must be from inventory!";
    BEEP
    FOR d = 1 TO 3
        update_clock_line
    NEXT d
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
GOTO wear_pick

' === 0x10373: item selected for wear/remove ===
wear_do:
IF s$ = "GREY.ITM" THEN
    GOSUB print_hint_line
    PRINT "Select item to take off, or X.IT:";
END IF
IF s$ <> "GREY.ITM" THEN
    GOSUB print_hint_line
    PRINT "Select a spot to wear it, or X.IT:";
END IF
IF t$ = "GM" THEN
    FOR ii = g_wx_a(1) - 5 TO g_wx_a(4) + 5 STEP 16
        FOR jj = g_wy_a(1) - 5 TO g_wy_a(4) + 5 STEP 16
            PUT (ii, jj), g_tiles_3(1, INT(RND(1) * 3)), PSET
        NEXT jj
    NEXT ii
    LINE (g_wx_d(1) - 2, g_wy_d(1) - 2)-(g_wx_d(3) + 18, g_wy_d(3) + 18), 108, B
    LINE (g_wx_d(1) - 3, g_wy_d(1) - 3)-(g_wx_d(3) + 19, g_wy_d(3) + 19), 110, B
    LINE (g_wx_d(1) - 4, g_wy_d(1) - 4)-(g_wx_d(3) + 20, g_wy_d(3) + 20), 112, B
    LINE (g_wx_d(1) - 1, g_wy_d(1) - 1)-(g_wx_d(3) + 17, g_wy_d(3) + 17), 7, BF
END IF
IF t$ = "LO" THEN
    FOR ii = g_wx_b(1) - 5 TO g_wx_b(4) + 5 STEP 16
        FOR jj = g_wy_b(1) - 5 TO g_wy_b(4) + 5 STEP 16
            PUT (ii, jj), g_tiles_3(1, INT(RND(1) * 3)), PSET
        NEXT jj
    NEXT ii
    LINE (g_wx_e(1) - 2, g_wy_e(1) - 2)-(g_wx_e(3) + 18, g_wy_e(3) + 18), 108, B
    LINE (g_wx_e(1) - 3, g_wy_e(1) - 3)-(g_wx_e(3) + 19, g_wy_e(3) + 19), 110, B
    LINE (g_wx_e(1) - 4, g_wy_e(1) - 4)-(g_wx_e(3) + 20, g_wy_e(3) + 20), 112, B
    LINE (g_wx_e(1) - 1, g_wy_e(1) - 1)-(g_wx_e(3) + 17, g_wy_e(3) + 17), 7, BF
END IF

' --- draw worn items (3x3) ---
FOR jj = 1 TO 3
    FOR ii = 1 TO 3
        IF t$ = "GM" THEN
            CLOSE #7
            OPEN g_gm_equip$(ii, jj) FOR RANDOM AS #7 LEN = 2
            FOR k2 = 1 TO 130
                GET #7, k2, g_sprite(k2, 1)
            NEXT k2
            CLOSE #7
            PUT (g_wx_d(ii), g_wy_d(jj)), g_sprite(1, 1), PSET
        END IF
        IF t$ = "LO" THEN
            CLOSE #7
            OPEN g_losi_equip$(ii, jj) FOR RANDOM AS #7 LEN = 2
            FOR k2 = 1 TO 130
                GET #7, k2, g_sprite(k2, 1)
            NEXT k2
            CLOSE #7
            PUT (g_wx_e(ii), g_wy_e(jj)), g_sprite(1, 1), PSET
        END IF
    NEXT ii
NEXT jj

' --- slot selection (remove or wear) ---
wear_slot:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes
IF g_wx_d(2) <= g_crt_bound_lo2 AND g_wx_d(2) + 17 >= g_crt_bound_lo2 AND g_wy_d(2) <= g_crt_bound_lo AND g_wy_d(2) + 17 >= g_crt_bound_lo AND t$ = "GM" AND v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "Not there!";
    BEEP
    update_clock_line
    update_clock_line
    update_clock_line
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO redraw_all
END IF
IF g_wx_e(2) <= g_crt_bound_lo2 AND g_wx_e(2) + 17 >= g_crt_bound_lo2 AND g_wy_e(2) <= g_crt_bound_lo AND g_wy_e(2) + 17 >= g_crt_bound_lo AND t$ = "LO" AND v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "Not there!";
    BEEP
    update_clock_line
    update_clock_line
    update_clock_line
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO redraw_all
END IF
FOR j3 = 1 TO 3
    FOR i3 = 1 TO 3
        IF g_wx_d(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_d(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_d(j3) <= g_crt_bound_lo THEN
                    IF g_wy_d(j3) + 17 >= g_crt_bound_lo THEN
                        IF t$ = "GM" THEN
                            IF v2 <> 0 THEN
                                w$ = "GM"
                                v1$ = g_gm_equip$(i3, j3)
                                g_gm_equip$(i3, j3) = g_buf_a$(x, y)
                                g_buf_a$(x, y) = v1$
                                msg$ = ""
                                FOR b = 1 TO 3
                                    FOR a = 1 TO 3
                                        IF g_gm_equip$(i3, j3) = "GREY.ITM" AND a = i3 AND b = j3 THEN
                                            g_gm_equip$(i3, j3) = g_tmp$(a, b)
                                            msg$ = "GREY"
                                        END IF
                                    NEXT a
                                NEXT b
                                nam$ = g_buf_a$(x, y)
                                FOR b = 1 TO 3
                                    FOR a = 1 TO 3
                                        IF g_tmp$(a, b) = nam$ THEN
                                            g_buf_a$(x, y) = "GREY.ITM"
                                        END IF
                                    NEXT a
                                NEXT b
                                GOTO wear_swap_done
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
FOR j3 = 1 TO 3
    FOR i3 = 1 TO 3
        IF g_wx_e(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_e(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_e(j3) <= g_crt_bound_lo THEN
                    IF g_wy_e(j3) + 17 >= g_crt_bound_lo THEN
                        IF t$ = "LO" THEN
                            IF v2 <> 0 THEN
                                w$ = "LO"
                                v1$ = g_losi_equip$(i3, j3)
                                g_losi_equip$(i3, j3) = g_invlo$(x, y)
                                f! = 0
                                n$ = g_losi_equip$(i3, j3)
                                n$ = LEFT$(n$, LEN(n$) - 4)
                                IF i3 = 1 AND j3 = 2 THEN
                                    IF n$ = "BOOMA1" OR n$ = "BOOMA2" OR n$ = "BOOMA3" OR n$ = "STAR1" OR n$ = "STAR2" OR n$ = "STAR3" OR n$ = "SUNFIRE" OR n$ = "LIGHTEN" OR n$ = "TUNING" OR n$ = "DEATH" THEN f! = 1
                                END IF
                                g_invlo$(x, y) = v1$
                                msg$ = ""
                                FOR b = 1 TO 3
                                    FOR a = 1 TO 3
                                        IF g_losi_equip$(i3, j3) = "GREY.ITM" AND a = i3 AND b = j3 THEN
                                            g_losi_equip$(i3, j3) = g_tmp$(a, b)
                                            msg$ = "GREY"
                                        END IF
                                    NEXT a
                                NEXT b
                                nam$ = g_invlo$(x, y)
                                FOR b = 1 TO 3
                                    FOR a = 1 TO 3
                                        IF g_tmp$(a, b) = nam$ THEN
                                            g_invlo$(x, y) = "GREY.ITM"
                                        END IF
                                    NEXT a
                                NEXT b
                                GOTO wear_swap_done
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
IF v2 <> 0 THEN
    GOSUB print_hint_line
    PRINT "No change.";
    BEEP
    update_clock_line
    update_clock_line
    update_clock_line
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
GOTO wear_slot

' === 0x11104: swap done ===
wear_swap_done:
IF w$ = "GM" THEN
    CLOSE #7
    OPEN g_gm_equip$(i3, j3) FOR RANDOM AS #7 LEN = 2
    FOR k2 = 1 TO 130
        GET #7, k2, g_sprite(k2, 1)
    NEXT k2
    CLOSE #7
    PUT (g_wx_d(i3), g_wy_d(j3)), g_sprite(1, 1), PSET
    GOSUB print_hint_line
    COLOR 15
    IF LEN(msg$) = 0 THEN PRINT "Fits me well!";
    IF msg$ = "GREY" THEN PRINT "I'll just remove this for now.";
    SOUND 3000, 1.5
    SOUND 1000, 1.5
    FOR d2 = 1 TO 4
        update_clock_line
    NEXT d2
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
IF w$ = "LO" THEN
    CLOSE #7
    OPEN g_losi_equip$(i3, j3) FOR RANDOM AS #7 LEN = 2
    FOR k2 = 1 TO 130
        GET #7, k2, g_sprite(k2, 1)
    NEXT k2
    CLOSE #7
    PUT (g_wx_e(i3), g_wy_e(j3)), g_sprite(1, 1), PSET
    GOSUB print_hint_line
    COLOR 200
    IF f! = 0 AND LEN(msg$) = 0 THEN PRINT "Fits me well!";
    IF f! = 1 AND LEN(msg$) = 0 THEN PRINT "I can't use this thing!";
    IF msg$ = "GREY" THEN PRINT "I'll just remove this for now.";
    SOUND 3000, 1.5
    SOUND 1000, 1.5
    FOR d2 = 1 TO 4
        update_clock_line
    NEXT d2
    PUT (g_cell_scr_x(21), g_cell_scr_y(21)), g_screen_tiles(1, 21), PSET
    GOSUB print_hint_line
    GOTO menu_loop
END IF
GOTO menu_loop

' === 0x113F9: "Select inven item or container on map" screen ===
map_screen:
GOSUB print_hint_line
PRINT "Select inven item or container on map:";
map_pick:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_a(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_a(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_a(j3) <= g_crt_bound_lo THEN
                    IF g_wy_a(j3) + 17 >= g_crt_bound_lo THEN
                        IF LEFT$(g_buf_a$(i3, j3), 4) <> "GREY" THEN
                            IF v2 <> 0 THEN
                                s$ = g_buf_a$(i3, j3)
                                w3$ = "GM"
                                SOUND 4000, 1
                                GOSUB print_hint_line
                                update_clock_line
                                GOTO item_use
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
FOR j3 = 1 TO 4
    FOR i3 = 1 TO 4
        IF g_wx_b(i3) <= g_crt_bound_lo2 THEN
            IF g_wx_b(i3) + 17 >= g_crt_bound_lo2 THEN
                IF g_wy_b(j3) <= g_crt_bound_lo THEN
                    IF g_wy_b(j3) + 17 >= g_crt_bound_lo THEN
                        IF LEFT$(g_invlo$(i3, j3), 4) <> "GREY" THEN
                            IF v2 <> 0 THEN
                                s$ = g_invlo$(i3, j3)
                                w3$ = "LO"
                                SOUND 4000, 1
                                GOSUB print_hint_line
                                update_clock_line
                                GOTO item_use
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT i3
NEXT j3
update_view_sizes
IF v2 <> 0 THEN
    FOR gy = 5 TO 7
        FOR gx = 5 TO 7
            tv = g_map(gx, gy)
            IF g_cell_x(gx) <= g_crt_bound_lo2 AND g_cell_x(gx) + 15 >= g_crt_bound_lo2 AND _
               g_cell_y(gy) <= g_crt_bound_lo AND g_cell_y(gy) + 15 >= g_crt_bound_lo AND _
               (tv = &HD2 OR tv = &HDC OR tv = &HDB OR tv = &HFA OR tv = &HF4 OR tv = &HFE OR tv = &H117 OR tv = &H10B) THEN GOTO map_object
        NEXT gx
    NEXT gy
    GOTO map_nothing
END IF
GOTO map_pick

' === 0x11712: use selected item ===
item_use:
IF s$ = "BEDROLL.ITM" THEN
    IF g_monsters_active = 1 THEN
        GOSUB print_hint_line
        PRINT "Foes are near!";
        BEEP
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        update_clock_line
        GOTO menu_loop
    END IF
    IF g_map_view_mode = 1 THEN
        GOSUB print_hint_line
        PRINT "Can't sleep at sea!";
        BEEP
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        update_clock_line
        GOTO menu_loop
    END IF
    IF g_view_target_y > &H300 THEN
        GOSUB print_hint_line
        PRINT "Camp only outdoors!";
        BEEP
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        update_clock_line
        GOTO menu_loop
    END IF
    IF g_anim_aux = 1 THEN
        GOSUB print_hint_line
        PRINT "'Tis too early to sleep!";
        BEEP
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        update_clock_line
        GOTO menu_loop
    END IF
    c1 = g_map(6, 6)
    c2 = g_map(7, 6)
    c3 = g_map(6, 7)
    c4 = g_map(7, 7)
    IF INSTR(g_walk_cells$ + "401 ", STR$(c1) + " ") <> 0 AND INSTR(g_walk_cells$ + "401 ", STR$(c2) + " ") <> 0 AND INSTR(g_walk_cells$ + "401 ", STR$(c3) + " ") <> 0 AND INSTR(g_walk_cells$ + "401 ", STR$(c4) + " ") <> 0 THEN GOTO tent_ok
tent_blocked:
    GOSUB print_hint_line
    PRINT "Not clear to set up tent!";
    BEEP
    PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
    update_clock_line
    GOTO menu_loop
tent_ok:
    g_gm_face = 7
    g_losi_face = 7
    g_dialog_active = 1
    g_dialog_flag_a = 4
    talk_main
    text_block_mode0
    dlg1 = 2
    dlg2 = 2
    dlg3 = &HBA
    dlg4 = &H12F
    dialog_frame dlg1, dlg2, dlg3, dlg4
    text_block_mode2
    g_dialog_active = 0
    GOSUB print_hint_line
    PRINT "You make camp for the night...";
    PUT (g_cell_x(g_view_cell_src_x), g_cell_y(g_view_cell_src_y)), g_tile(1, g_window_state), PSET
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, 409), PSET
    PUT (g_cell_x(7), g_cell_y(6)), g_tile(1, 419), PSET
    PUT (g_cell_x(6), g_cell_y(7)), g_tile(1, 429), PSET
    PUT (g_cell_x(7), g_cell_y(7)), g_tile(1, 439), PSET
    SLEEP 3
    FOR cnt = 1 TO 2000
        anim_tick
        IF g_anim_phase = 0 THEN
            anim_phase_key_2ef9
            GOSUB print_hint_line
            COLOR 138
            PRINT "Sleeping... ";
            PRINT g_clock$;
            PRINT "  ";
            update_clock_line
            update_clock_line
            update_clock_line
        END IF
        IF g_anim_aux = 1 THEN
            GOSUB print_hint_line
            PRINT "Thou art refreshed.";
            scan_map_cells
            PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET
            g_gm_face = 1
            g_losi_face = 1
            g_dialog_flag_a = 1
            g_gm_hp = g_gm_hp_max
            g_losi_hp = g_losi_hp_max
            g_gm_str = g_gm_str_lvl
            g_losi_str = g_losi_str_lvl
            g_gm_int = g_gm_int_lvl
            g_losi_int = g_losi_int_lvl
            g_gm_mana = g_gm_mana_max
            g_losi_mana = g_losi_mana_max
            k = 0
            FOR py = &H59 TO &H68
                FOR px = &H59 TO &H68
                    k = k + 1
                    IF g_tilemap(k, g_tileset) = &H53 THEN
                        g_marker_buf(k) = POINT(px, py)
                    END IF
                    IF g_tilemap(k, g_tileset) <> &H53 THEN
                        g_marker_buf(k) = g_tilemap(k, g_tileset)
                    END IF
                NEXT px
            NEXT py
            k = 0
            FOR py = &H59 TO &H68
                FOR px = &H59 TO &H68
                    k = k + 1
                    IF g_tilemap(k, g_tileset) = &H53 THEN PSET (px, py), g_marker_buf(k)
                    IF g_tilemap(k, g_tileset) <> &H53 THEN PSET (px, py), g_tilemap(k, g_tileset)
                NEXT px
            NEXT py
            GOTO armor_screen
        END IF
    NEXT cnt
END IF
IF s$ = "SEXTANT.ITM" THEN
    IF g_view_target_y >= &H300 THEN
        GOSUB print_hint_line
        PRINT "Only outdoors.";
        BEEP
        update_clock_line
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        GOTO menu_loop
    END IF
END IF
IF s$ = "SEXTANT.ITM" THEN
    IF g_view_target_y < &H300 THEN
        FOR fq = 100 TO 2000 STEP 100
            SOUND fq, .3
        NEXT fq
        GOSUB print_hint_line
        PRINT g_view_target_x; "East,";
        PRINT g_view_target_y; "South.";
        PRINT "  ";
        update_clock_line
        PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
        GOTO menu_loop
    END IF
END IF
IF s$ = "PWATCH.ITM" THEN
    FOR fq = 100 TO 2000 STEP 100
        SOUND fq, .3
    NEXT fq
    anim_phase_key_2ef9
    GOSUB print_hint_line
    PRINT "The time is: ";
    PRINT g_clock$;
    PRINT "  ";
    update_clock_line
    PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
    GOTO menu_loop
END IF

' === 0x11F9F: other items - search the food table ===
RESTORE 84
FOR fq = 1 TO 15
    READ nm$
    IF s$ = nm$ THEN
        IF w3$ = "GM" THEN
            COLOR 19
            g_gm_hp = g_gm_hp + INT(RND(1) * 5 + 1)
            IF nm$ = "LOLLIPOP.ITM" THEN
                g_gm_hp = g_gm_hp_max
                g_losi_hp = g_losi_hp_max
                PALETTE 0, &H3C3F&
                SLEEP 1
                PALETTE 0, 0
            END IF
            IF nm$ = "HERB1.ITM" OR nm$ = "HERB2.ITM" THEN
                g_gm_mana = g_gm_mana + INT(RND(1) * 3 + 1)
                IF g_gm_mana >= g_gm_mana_max THEN g_gm_mana = g_gm_mana_max
                GOSUB print_hint_line
                PRINT "Guildmaster's mana up!";
                g_buf_a$(i3, j3) = "GREY.ITM"
                LINE (g_wx_a(i3), g_wy_a(j3))-(g_wx_a(i3) + 15, g_wy_a(j3) + 15), 7, BF
                SOUND 2000, .5
                update_clock_line
                PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
                GOTO menu_loop
            END IF
            IF nm$ = "BERRYA.ITM" THEN g_gm_hp = g_gm_hp + INT(RND(1) * 5 + 1)
            IF g_gm_hp >= g_gm_hp_max THEN g_gm_hp = g_gm_hp_max
            PRINT "Delicious!";
            g_buf_a$(i3, j3) = "GREY.ITM"
            LINE (g_wx_a(i3), g_wy_a(j3))-(g_wx_a(i3) + 15, g_wy_a(j3) + 15), 7, BF
            SOUND 2000, .5
            update_clock_line
            PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
            GOTO menu_loop
        END IF
        IF w3$ = "LO" THEN
            COLOR 200
            g_losi_hp = g_losi_hp + INT(RND(1) * 5 + 1)
            IF nm$ = "LOLLIPOP.ITM" THEN
                g_losi_hp = g_losi_hp_max
                g_gm_hp = g_gm_hp_max
                PALETTE 0, &H3C3F&
                SLEEP 1
                PALETTE 0, 0
            END IF
            IF nm$ = "HERB1.ITM" OR nm$ = "HERB2.ITM" THEN
                g_losi_mana = g_losi_mana + INT(RND(1) * 3 + 1)
                IF g_losi_mana >= g_losi_mana_max THEN g_losi_mana = g_losi_mana_max
                GOSUB print_hint_line
                PRINT "Losi's mana up!";
                g_invlo$(i3, j3) = "GREY.ITM"
                LINE (g_wx_b(i3), g_wy_b(j3))-(g_wx_b(i3) + 15, g_wy_b(j3) + 15), 7, BF
                SOUND 2000, .5
                update_clock_line
                PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
                GOTO menu_loop
            END IF
            IF nm$ = "BERRYA.ITM" THEN g_losi_hp = g_losi_hp + INT(RND(1) * 5 + 1)
            IF g_losi_hp >= g_losi_hp_max THEN g_losi_hp = g_losi_hp_max
            PRINT "Delicious!";
            g_invlo$(i3, j3) = "GREY.ITM"
            LINE (g_wx_b(i3), g_wy_b(j3))-(g_wx_b(i3) + 15, g_wy_b(j3) + 15), 7, BF
            SOUND 2000, .5
            update_clock_line
            PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
            GOTO menu_loop
        END IF
    END IF
NEXT fq
COLOR 138
IF g_wx_a(1) > g_crt_bound_lo2 THEN PRINT "Can't be used from there.";
IF g_wx_a(1) <= g_crt_bound_lo2 THEN PRINT "Not usable.";
update_clock_line
PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
GOTO menu_loop

' === 0x12608: "take item from map" screen ===
take_screen:
clear_window_clock
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, v2, v3
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
update_view_sizes
take_pick:
FOR j4 = 1 TO 4
    FOR i4 = 1 TO 4
        IF (v2 OR v3) AND g_wx_a(i4) <= g_crt_bound_lo2 AND g_wx_a(i4) + 17 >= g_crt_bound_lo2 AND g_wy_a(j4) <= g_crt_bound_lo AND g_wy_a(j4) + 17 >= g_crt_bound_lo THEN
            s3$ = g_buf_a$(i4, j4)
            GOTO take_found
        END IF
    NEXT i4
NEXT j4
FOR j4 = 1 TO 4
    FOR i4 = 1 TO 4
        IF (v2 OR v3) AND g_wx_b(i4) <= g_crt_bound_lo2 AND g_wx_b(i4) + 17 >= g_crt_bound_lo2 AND g_wy_b(j4) <= g_crt_bound_lo AND g_wy_b(j4) + 17 >= g_crt_bound_lo THEN
            s3$ = g_invlo$(i4, j4)
            GOTO take_found
        END IF
    NEXT i4
NEXT j4
FOR j4 = 1 TO 3
    FOR i4 = 1 TO 3
        IF (v2 OR v3) AND g_parse_flag = 1 AND g_wx_c(i4) <= g_crt_bound_lo2 AND g_wx_c(i4) + 17 >= g_crt_bound_lo2 AND g_wy_c(j4) <= g_crt_bound_lo AND g_wy_c(j4) + 17 >= g_crt_bound_lo THEN
            s3$ = g_invbox$(i4, j4)
            GOTO take_found
        END IF
    NEXT i4
NEXT j4
IF (v2 OR v3) THEN
    GOSUB print_hint_line
    PRINT "I see nothing special.";
    BEEP
    PUT (g_cell_scr_x(15), g_cell_scr_y(15)), g_screen_tiles(1, 15), PSET
    GOTO menu_loop
END IF
GOTO take_pick

' === 0x128A4: cell name -> OBJTLOOK.DAT record ===
take_found:
IF RIGHT$(s3$, 1) = " " THEN
    s3$ = LEFT$(s3$, LEN(s3$) - 1)
    GOTO take_found
END IF
CLOSE #2
OPEN "OBJTLOOK.DAT" FOR RANDOM AS #2 LEN = &H36
FOR i = 1 TO 500
    GET #2, i, r$
    a$ = LEFT$(r$, INSTR(r$, "*") - 1)
    b$ = RIGHT$(r$, LEN(r$) - INSTR(r$, "*"))
    a$ = RTRIM$(a$)
    b$ = RTRIM$(b$)
    COLOR 19
    IF RIGHT$(a$, 1) = "*" THEN
        a$ = LEFT$(a$, LEN(a$) - 1)
    END IF
    IF LEFT$(a$, 4) = "GREY" THEN
        b$ = "'Tis an empty spot."
    END IF
    IF a$ = s3$ THEN
        GOSUB print_hint_line
        COLOR 19
        PRINT b$;
        SOUND 4000, .5
        update_clock_line
        PUT (g_cell_scr_x(15), g_cell_scr_y(15)), g_screen_tiles(1, 15), PSET
        CLOSE #2
        GOTO menu_loop
    END IF
NEXT i
GOSUB print_hint_line
PRINT "I see nothing special.";
BEEP
PUT (g_cell_scr_x(15), g_cell_scr_y(15)), g_screen_tiles(1, 15), PSET
CLOSE #2
GOTO menu_loop

' === 0x12ADD: click on map object ===
map_object:
PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
IF g_parse_flag = 1 THEN parse_option_tokens
g_view_base& = gx + g_view_center_x - 1
g_view_base2& = gy + g_view_center_y - 1
zz = 0
prepare_view_bases
g_parse_flag = 1
update_clock_line
GOSUB print_hint_line
GOTO menu_loop

' === 0x12B62: nothing under cursor on map ===
map_nothing:
GOSUB print_hint_line
IF g_wx_a(1) > g_crt_bound_lo2 THEN PRINT "Can't be used from there.";
IF g_wx_a(1) <= g_crt_bound_lo2 THEN PRINT "Not usable.";
PUT (g_cell_scr_x(17), g_cell_scr_y(17)), g_screen_tiles(1, 17), PSET
BEEP
update_clock_line
GOSUB print_hint_line
GOTO menu_loop

' === 0x12BEC: armor/defense screen ===
armor_screen:
g_gm_ac = 0
g_losi_ac = 0
FOR jj = 1 TO 3
    FOR ii = 1 TO 3
        RESTORE 71
        FOR i = 1 TO 26
            READ r$
            READ vv
            IF g_gm_equip$(ii, jj) = r$ + ".ITM" AND (ii = 2 AND jj = 1 OR ii = 3 AND jj = 1 OR ii = 3 AND jj = 2 OR ii = 2 AND jj = 3) THEN g_gm_ac = g_gm_ac + vv
            IF g_losi_equip$(ii, jj) = r$ + ".ITM" AND (ii = 2 AND jj = 1 OR ii = 3 AND jj = 1 OR ii = 3 AND jj = 2 OR ii = 2 AND jj = 3) THEN g_losi_ac = g_losi_ac + vv
        NEXT i
    NEXT ii
NEXT jj
IF g_gm_equip$(3, 3) = "JACK.ITM" THEN g_gm_ac = g_gm_ac + 10
IF g_losi_equip$(3, 3) = "JACK.ITM" THEN g_losi_ac = g_losi_ac + 10
RESTORE 75
g_gm_attack = g_gm_str
g_losi_attack = g_losi_str
FOR i = 1 TO 200
    READ r$
    READ vv
    IF r$ = "ENDLIST" THEN GOTO armor_list_done
    IF g_gm_equip$(1, 2) = r$ + ".ITM" THEN g_gm_attack = g_gm_attack + vv
    IF g_losi_equip$(1, 2) = r$ + ".ITM" THEN g_losi_attack = g_losi_attack + vv
NEXT i
armor_list_done:
IF g_gm_equip$(1, 1) = "FUNNY.ITM" THEN g_gm_attack = g_gm_attack + 10
IF g_losi_equip$(1, 1) = "FUNNY.ITM" THEN g_losi_attack = g_losi_attack + 10
IF g_parse_flag = 1 THEN
    scan_map_cells
    g_parse_flag = 0
    parse_option_tokens
END IF
SOUND 4000, .5
FOR ii = g_wx_a(1) - 5 TO g_wx_a(4) + 5 STEP 16
    FOR jj = g_wy_a(1) - 5 TO g_wy_a(4) + 5 STEP 16
        PUT (ii, jj), g_tiles_3(1, INT(RND(1) * 3)), PSET
    NEXT jj
NEXT ii
FOR ii = g_wx_b(1) - 5 TO g_wx_b(4) + 5 STEP 16
    FOR jj = g_wy_b(1) - 5 TO g_wy_b(4) + 5 STEP 16
        PUT (ii, jj), g_tiles_3(1, INT(RND(1) * 3)), PSET
    NEXT jj
NEXT ii
IF g_losi_hp >= &H28 THEN g_losi_face = 1
IF g_losi_hp < &H28 THEN g_losi_face = 3
IF g_losi_hp < &H19 THEN g_losi_face = 4
IF g_losi_hp < &HF THEN g_losi_face = 5
IF g_losi_hp <= 0 THEN g_losi_face = 6
shift_text_block_back
LINE (237, g_work_buf_3d2)-(294, g_work_buf_3d2 + 62), 111, B
LINE (236, g_work_buf_3d2 - 1)-(295, g_work_buf_3d2 + 63), 109, B
LINE (235, g_work_buf_3d2 - 2)-(296, g_work_buf_3d2 + 64), 111, B
IF g_gm_hp >= &H28 THEN g_gm_face = 1
IF g_gm_hp < &H28 THEN g_gm_face = 3
IF g_gm_hp < &H19 THEN g_gm_face = 4
IF g_gm_hp < &HF THEN g_gm_face = 5
IF g_gm_hp <= 0 THEN g_gm_face = 6
shift_text_block_fwd
LINE (237, g_work_buf_3d2)-(294, g_work_buf_3d2 + 62), 111, B
LINE (236, g_work_buf_3d2 - 1)-(295, g_work_buf_3d2 + 63), 109, B
LINE (235, g_work_buf_3d2 - 2)-(296, g_work_buf_3d2 + 64), 111, B
IF g_gm_hp >= g_gm_hp_max THEN g_gm_hp = g_gm_hp_max
IF g_losi_hp >= g_losi_hp_max THEN g_losi_hp = g_losi_hp_max
FOR i = 1 TO 5 STEP 2
    PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_screen_tiles(1, i), PSET
NEXT i
FOR i = 6 TO 14 STEP 2
    PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_screen_tiles(1, i), PSET
NEXT i
IF g_gm_equip$(1, 3) = "WINK.ITM" OR g_losi_equip$(1, 3) = "WINK.ITM" THEN
    FOR fw = 100 TO 1000 STEP 100
        SOUND fw, .5
    NEXT fw
    set_vga_palette
END IF
GOTO final_exit
print_hint_line:
LOCATE 25, 1
PRINT STRING$(39, " ");
LOCATE 25, 1
COLOR 138
RETURN
final_exit:
END SUB
