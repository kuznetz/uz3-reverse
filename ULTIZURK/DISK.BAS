REM $DYNAMIC
' DISK - module image of original\ULTIZURK.EXE (window 0x1B100..0x1CF80, 7808 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' No DIM arrays in the module (prologue is empty): everything is declared in GAME,
' here - COMMON SHARED (like MOUSPREZ).
DEFINT A-Z

DECLARE SUB menu ()
DECLARE SUB load_game ()
DECLARE SUB save_game ()
DECLARE SUB show_hint_line ()
DECLARE SUB text_block_mode0 ()
DECLARE SUB text_block_mode2 ()
DECLARE SUB dialog_frame (a, b, c, d)
DECLARE SUB set_graph_mode ()

' --- arrays (declared in GAME) ---
COMMON SHARED g_tile()               ' DGROUP:0050 - tiles (2D)
COMMON SHARED g_map()                ' DGROUP:007E - map 12x12 (2D)
COMMON SHARED g_sprite_buf()         ' DGROUP:00AC - sprite buffer (1D, 1..100)
COMMON SHARED g_marker_buf()         ' DGROUP:00DA - cursor buffer (1D, 1..100)
COMMON SHARED g_pal_buf()            ' DGROUP:0A58 - palette (1D, 0..770)
COMMON SHARED g_invlo$()             ' DGROUP:0A90 - inventory INVLO (2D)
COMMON SHARED g_buf_a$()             ' DGROUP:0ABE - inventory INVGM (2D)
COMMON SHARED g_invbox$()            ' DGROUP:0AEC - inventory INVBOX (2D)
COMMON SHARED g_gm_equip$()          ' DGROUP:0B1A - inventory INVARMGM (2D)
COMMON SHARED g_losi_equip$()        ' DGROUP:0B48 - inventory INVARMLO (2D)

' --- LONG cells ---
COMMON SHARED g_screen_off&          ' DGROUP:0B76
COMMON SHARED g_tiles_off&           ' DGROUP:0B7A - Z3TILES read counter
COMMON SHARED g_view_base&           ' DGROUP:0B7E
COMMON SHARED g_view_base2&          ' DGROUP:0B82
COMMON SHARED g_view_cell_base&      ' DGROUP:0B86
COMMON SHARED g_view_row_base&       ' DGROUP:0B8A
COMMON SHARED g_view_stride&         ' DGROUP:0B8E
COMMON SHARED g_frame_counter&       ' DGROUP:0B92

' --- SINGLE and far-string ---
COMMON SHARED g_timeout!             ' DGROUP:0C64 - timeout (SINGLE)
COMMON SHARED g_pal_name$            ' DGROUP:0C60 - palette name (far-string)

' --- scalars (order - order of REGINTS.SAV records) ---
COMMON SHARED g_window_state         ' DGROUP:0B96
COMMON SHARED g_anim_phase           ' DGROUP:0B98
COMMON SHARED g_reg_0b9a             ' DGROUP:0B9A
COMMON SHARED g_anim_aux             ' DGROUP:0B9C
COMMON SHARED g_redraw_selector      ' DGROUP:0B9E
COMMON SHARED g_marker_frame_x       ' DGROUP:0BA4
COMMON SHARED g_marker_frame_y       ' DGROUP:0BA6
COMMON SHARED g_step_a               ' DGROUP:0BA8
COMMON SHARED g_step_b               ' DGROUP:0BAA
COMMON SHARED g_marker_code0         ' DGROUP:0BAC
COMMON SHARED g_marker_code1         ' DGROUP:0BAE
COMMON SHARED g_marker_code2         ' DGROUP:0BB0
COMMON SHARED g_marker_code3         ' DGROUP:0BB2
COMMON SHARED g_tileset              ' DGROUP:0BB4
COMMON SHARED g_look_flag_bba        ' DGROUP:0BBA
COMMON SHARED g_view_toggle_bbc      ' DGROUP:0BBC
COMMON SHARED g_reg_0bc0             ' DGROUP:0BC0
COMMON SHARED g_reg_0bc2             ' DGROUP:0BC2
COMMON SHARED g_reg_0bc4             ' DGROUP:0BC4
COMMON SHARED g_reg_0bc6             ' DGROUP:0BC6
COMMON SHARED g_reg_0bc8             ' DGROUP:0BC8
COMMON SHARED g_reg_0bca             ' DGROUP:0BCA
COMMON SHARED g_cursor_shape         ' DGROUP:0BCC
COMMON SHARED g_step_variant         ' DGROUP:0BCE
COMMON SHARED g_reg_0bd0             ' DGROUP:0BD0
COMMON SHARED g_reg_0bd2             ' DGROUP:0BD2
COMMON SHARED g_step_guard           ' DGROUP:0BD4
COMMON SHARED g_game_state           ' DGROUP:0BD6
COMMON SHARED g_reg_0bd8             ' DGROUP:0BD8
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_view_target_x        ' DGROUP:0BDE
COMMON SHARED g_view_target_y        ' DGROUP:0BE0
COMMON SHARED g_reg_0be2             ' DGROUP:0BE2
COMMON SHARED g_monsters_unlocked    ' DGROUP:0BE4
COMMON SHARED g_view_cell_x          ' DGROUP:0BE6
COMMON SHARED g_view_cell_y          ' DGROUP:0BE8
COMMON SHARED g_view_cell_src_x      ' DGROUP:0BEA
COMMON SHARED g_view_cell_src_y      ' DGROUP:0BEC
COMMON SHARED g_tile_rot_ep          ' DGROUP:0BEE
COMMON SHARED g_tile_cnt_bf0         ' DGROUP:0BF0
COMMON SHARED g_tile_rot_sp          ' DGROUP:0BF2
COMMON SHARED g_tile_rot_sm          ' DGROUP:0BF4
COMMON SHARED g_move_step_tile       ' DGROUP:0BF6
COMMON SHARED g_view_iter_lo         ' DGROUP:0BFA
COMMON SHARED g_view_iter_hi         ' DGROUP:0BFC
COMMON SHARED g_view_iter_cnt        ' DGROUP:0BFE
COMMON SHARED g_win_copy_index       ' DGROUP:0C00
COMMON SHARED g_gm_attack            ' DGROUP:0C02
COMMON SHARED g_losi_attack          ' DGROUP:0C04
COMMON SHARED g_hint_counter          ' DGROUP:0C06
COMMON SHARED g_monsters_active      ' DGROUP:0C08
COMMON SHARED g_flee_timer           ' DGROUP:0C0A
COMMON SHARED g_batch_size           ' DGROUP:0C0C
COMMON SHARED g_map_view_mode        ' DGROUP:0C0E
COMMON SHARED g_init_cnt_a           ' DGROUP:0C18
COMMON SHARED g_init_cnt_b           ' DGROUP:0C1A
COMMON SHARED g_const_401            ' DGROUP:0C1C
COMMON SHARED g_reg_0c1e             ' DGROUP:0C1E
COMMON SHARED g_init_flag_a          ' DGROUP:0C20
COMMON SHARED g_init_flag_b          ' DGROUP:0C22
COMMON SHARED g_parse_flag           ' DGROUP:0C24
COMMON SHARED g_gm_ac                ' DGROUP:0C26 (table of 25 words; index 13 is not saved)
COMMON SHARED g_losi_ac              ' DGROUP:0C28
COMMON SHARED g_cursor_blink         ' DGROUP:0C2A
COMMON SHARED g_player_dead          ' DGROUP:0C2C
COMMON SHARED g_gm_str               ' DGROUP:0C2E
COMMON SHARED g_gm_int               ' DGROUP:0C30
COMMON SHARED g_gm_hp                ' DGROUP:0C32
COMMON SHARED g_gm_mana              ' DGROUP:0C34
COMMON SHARED g_gm_kills             ' DGROUP:0C36
COMMON SHARED g_gm_face              ' DGROUP:0C38
COMMON SHARED g_losi_str             ' DGROUP:0C3A
COMMON SHARED g_losi_int             ' DGROUP:0C3C
COMMON SHARED g_losi_hp              ' DGROUP:0C3E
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
COMMON SHARED g_shot_frame           ' DGROUP:0C58
COMMON SHARED g_dialog_flag_a        ' DGROUP:0C5A
COMMON SHARED g_dialog_active        ' DGROUP:0C5C
COMMON SHARED g_dialog_flag_b        ' DGROUP:0C5E
COMMON SHARED g_far_cnt              ' DGROUP:0A8E


' ===================================================================== menu
' Body blDISK_menu (0x1B149..0x1B3D7, 654 B). Frame 0x16 (11 slots),
' 1 string local: s$ (bp-0x18), n (bp-0x1a), d1..d4 (bp-0x1c..-0x22),
' d5..d8 (bp-0x24..-0x2a). PRINT with ';' - in the original a stub without
' line feed (1F40:0EFE B$PSSD), the menu is printed on one line.
SUB menu
SOUND 3000, 1
show_hint_line
COLOR 75
PRINT "S";
COLOR 138
PRINT "avegame ";
COLOR 75
PRINT "L";
COLOR 138
PRINT "oadgame ";
COLOR 75
PRINT "R";
COLOR 138
PRINT "esume ";
COLOR 75
PRINT "X";
COLOR 138
PRINT "-it game";
FOR n = 1 TO 55
    s$ = INKEY$
NEXT n
retry:
s$ = INKEY$
IF LEN(s$) = 0 THEN GOTO retry
s$ = UCASE$(s$)
IF s$ = "S" THEN
    SOUND 3500, 1
    show_hint_line
    PRINT "Saving game...";
    save_game
    text_block_mode0
    d1 = 2
    d2 = 2
    d3 = &HBA
    d4 = &H12F
    dialog_frame d1, d2, d3, d4
    text_block_mode2
    SOUND 3000, 1
    SOUND 12000, 1
    SOUND 3000, 1
    show_hint_line
ELSEIF s$ = "L" THEN
    SOUND 3500, 1
    show_hint_line
    PRINT "Loading...";
    load_game
    text_block_mode0
    d5 = 2
    d6 = 2
    d7 = &HBA
    d8 = &H12F
    dialog_frame d5, d6, d7, d8
    text_block_mode2
    SOUND 3000, 1
    show_hint_line
ELSEIF s$ = "R" THEN
    SOUND 3500, 1
    show_hint_line
ELSEIF s$ = "X" THEN
    SOUND 3500, 1
    CLS
    show_hint_line
    PRINT "Bye for now!";
    SLEEP 3
    END
ELSE
    BEEP
    GOTO retry
END IF
END SUB


' ================================================================ load_game
' Body blDISK_load_game (0x1B3D7..0x1C27D, 3750 B). Frame 0x1c (14 slots),
' 1 string local: s$ (bp-0x18), n (bp-0x1a), i (bp-0x1c),
' jj (bp-0x1e), b (bp-0x20), a (bp-0x22), temporary RTRIM (bp-0x24..-0x2c),
' k4 (bp-0x2e), i2 (bp-0x30).
SUB load_game
CLOSE #2
OPEN "HAVESAVE.DAT" FOR RANDOM AS #2 LEN = 5
GET #2, 1, s$
s$ = RTRIM$(s$)
CLOSE #2
IF s$ <> "YES" THEN
    CLS
    BEEP
    show_hint_line
    PALETTE 0, 0&
    PALETTE 7, &HB15&
    COLOR 7
    CLS
    PRINT "Thou hast not yet SAVED a game!"
    PRINT "Please re-run UZ3 and select NEW"
    PRINT "Exiting game."
    SLEEP 5
    END
END IF
IF g_monsters_active = 1 THEN
    show_hint_line
    PRINT "Not while foes are around!";
    BEEP
    SLEEP 2
    GOTO load_done
END IF
IF g_map_view_mode = 1 THEN
    show_hint_line
    PRINT "Not whilst at sea!";
    BEEP
    SLEEP 2
    GOTO load_done
END IF
SOUND 2000, 1
SOUND 12000, 1
SOUND 2000, 1
CLOSE #1
CLOSE #5
CLOSE #2
OPEN "LONGINTS.SAV" FOR RANDOM AS #2 LEN = 4

GET #2, 1, g_screen_off&
GET #2, 2, g_tiles_off&
GET #2, 3, g_view_base&
GET #2, 4, g_view_base2&
GET #2, 5, g_view_cell_base&
GET #2, 6, g_view_row_base&
GET #2, 7, g_view_stride&
GET #2, 8, g_frame_counter&
CLOSE #2
OPEN "REGINTS.SAV" FOR RANDOM AS #2 LEN = 2

GET #2, 1, g_window_state
GET #2, 2, g_anim_phase
GET #2, 3, g_reg_0b9a
GET #2, 4, g_anim_aux
GET #2, 5, g_redraw_selector
GET #2, 6, g_marker_frame_x
GET #2, 7, g_marker_frame_y
GET #2, 8, g_step_a
GET #2, 9, g_step_b
GET #2, 10, g_marker_code0
GET #2, 11, g_marker_code1
GET #2, 12, g_marker_code2
GET #2, 13, g_marker_code3
GET #2, 14, g_tileset
GET #2, 15, g_look_flag_bba
GET #2, 16, g_view_toggle_bbc
GET #2, 17, g_reg_0bc0
GET #2, 18, g_reg_0bc2
GET #2, 19, g_reg_0bc4
GET #2, 20, g_reg_0bc6
GET #2, 21, g_reg_0bc8
GET #2, 22, g_reg_0bca
GET #2, 23, g_cursor_shape
GET #2, 24, g_step_variant
GET #2, 25, g_reg_0bd0
GET #2, 26, g_reg_0bd2
GET #2, 27, g_step_guard
GET #2, 28, g_game_state
GET #2, 29, g_reg_0bd8
GET #2, 30, g_view_center_x
GET #2, 31, g_view_center_y
GET #2, 32, g_view_target_x
GET #2, 33, g_view_target_y
GET #2, 34, g_reg_0be2
GET #2, 35, g_monsters_unlocked
GET #2, 36, g_view_cell_x
GET #2, 37, g_view_cell_y
GET #2, 38, g_view_cell_src_x
GET #2, 39, g_view_cell_src_y
GET #2, 40, g_tile_rot_ep
GET #2, 41, g_tile_cnt_bf0
GET #2, 42, g_tile_rot_sp
GET #2, 43, g_tile_rot_sm
GET #2, 44, g_move_step_tile
GET #2, 45, g_view_iter_lo
GET #2, 46, g_view_iter_hi
GET #2, 47, g_view_iter_cnt
GET #2, 48, g_win_copy_index
GET #2, 49, g_gm_attack
GET #2, 50, g_losi_attack
GET #2, 51, g_hint_counter
GET #2, 52, g_monsters_active
GET #2, 53, g_flee_timer
GET #2, 54, g_batch_size
GET #2, 55, g_map_view_mode
GET #2, 56, g_init_cnt_a
GET #2, 57, g_init_cnt_b
GET #2, 58, g_const_401
GET #2, 59, g_reg_0c1e
GET #2, 60, g_init_flag_a
GET #2, 61, g_init_flag_b
GET #2, 62, g_parse_flag
GET #2, 63, g_gm_ac
GET #2, 64, g_losi_ac
GET #2, 65, g_cursor_blink
GET #2, 66, g_player_dead
GET #2, 67, g_gm_str
GET #2, 68, g_gm_int
GET #2, 69, g_gm_hp
GET #2, 70, g_gm_mana
GET #2, 71, g_gm_kills
GET #2, 72, g_gm_face
GET #2, 73, g_losi_str
GET #2, 74, g_losi_int
GET #2, 75, g_losi_hp
GET #2, 76, g_losi_mana
GET #2, 77, g_losi_kills
GET #2, 78, g_losi_face
GET #2, 79, g_gm_str_lvl
GET #2, 80, g_gm_int_lvl
GET #2, 81, g_gm_mana_max
GET #2, 82, g_gm_hp_max
GET #2, 83, g_losi_str_lvl
GET #2, 84, g_losi_int_lvl
GET #2, 85, g_losi_mana_max
GET #2, 86, g_losi_hp_max
GET #2, 87, g_shot_frame
GET #2, 88, g_dialog_flag_a
GET #2, 89, g_dialog_active
GET #2, 90, g_dialog_flag_b
GET #2, 91, g_far_cnt
CLOSE #2
OPEN "PARRAY.DAT" FOR RANDOM AS #2 LEN = 2
n = 0
FOR jj = 401 TO 480
    FOR i = 1 TO 130
        n = n + 1
        GET #2, n, g_tile(i, jj)
    NEXT i
NEXT jj
CLOSE #2
OPEN "MA.SAV" FOR RANDOM AS #2 LEN = 2
i = 0
FOR a = 0 TO 11
    FOR b = 0 TO 11
        i = i + 1
        GET #2, i, g_map(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "MOBJ.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 1 TO 100
    GET #2, b, g_sprite_buf(b)
NEXT b
CLOSE #2
OPEN "PTEMP.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 1 TO 100
    GET #2, b, g_marker_buf(b)
NEXT b
CLOSE #2
n = 0
OPEN "S1.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 0 TO 770
    n = n + 1
    GET #2, n, g_pal_buf(b)
NEXT b
CLOSE #2
OPEN "INVLO.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 4
    FOR b = 1 TO 4
        i = i + 1
        GET #2, i, g_invlo$(b, a)
        g_invlo$(b, a) = RTRIM$(g_invlo$(b, a))
    NEXT b
NEXT a
CLOSE #2
OPEN "INVGM.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 4
    FOR b = 1 TO 4
        i = i + 1
        GET #2, i, g_buf_a$(b, a)
        g_buf_a$(b, a) = RTRIM$(g_buf_a$(b, a))
    NEXT b
NEXT a
CLOSE #2
OPEN "INVBOX.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        GET #2, i, g_invbox$(b, a)
        g_invbox$(b, a) = RTRIM$(g_invbox$(b, a))
    NEXT b
NEXT a
CLOSE #2
OPEN "INVARMGM.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        GET #2, i, g_gm_equip$(b, a)
        g_gm_equip$(b, a) = RTRIM$(g_gm_equip$(b, a))
    NEXT b
NEXT a
CLOSE #2
OPEN "INVARMLO.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        GET #2, i, g_losi_equip$(b, a)
        g_losi_equip$(b, a) = RTRIM$(g_losi_equip$(b, a))
    NEXT b
NEXT a
CLOSE #2
OPEN "PALPAL.SAV" FOR RANDOM AS #2 LEN = 15
GET #2, 1, g_pal_name$
g_pal_name$ = RTRIM$(g_pal_name$)
CLOSE #2
OPEN "ZMGOLD.SAV" FOR RANDOM AS #2 LEN = 4
GET #2, 1, g_timeout!
CLOSE #2
CLS
PALETTE 7, 0&
PALETTE 0, 0&
SHELL "GETMPSV.BAT"
SHELL "GETSVIN.BAT"
CLS
SCREEN 13
OPEN "MAINMAP.DAT" FOR RANDOM AS #5 LEN = 2
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2
k4 = 0
DEF SEG = VARSEG(g_pal_buf(0))
FOR i2 = 0 TO 255
    OUT &H3C8, i2
    OUT &H3C9, PEEK(k4)
    OUT &H3C9, PEEK(k4 + 1)
    OUT &H3C9, PEEK(k4 + 2)
    k4 = k4 + 3
NEXT i2
DEF SEG
set_graph_mode
load_done:
END SUB


' ================================================================ save_game
' Body blDISK_save_game (0x1C27D..0x1CF80, 3331 B). Frame 0x12 (9 slots),
' 1 string local: s$ (bp-0x18), n (bp-0x1a), i (bp-0x1c),
' jj (bp-0x1e), b (bp-0x20), a (bp-0x22), k4 (bp-0x24), i2 (bp-0x26).
SUB save_game
IF g_monsters_active = 1 THEN
    show_hint_line
    PRINT "Not while foes are around!";
    BEEP
    SLEEP 2
    GOTO save_done
END IF
IF g_map_view_mode = 1 THEN
    show_hint_line
    PRINT "Not whilst at sea!";
    BEEP
    SLEEP 2
    GOTO save_done
END IF
CLOSE #1
CLOSE #5
CLOSE #2
OPEN "HAVESAVE.DAT" FOR RANDOM AS #2 LEN = 5
s$ = "YES"
PUT #2, 1, s$
CLOSE #2
CLOSE #2
OPEN "LONGINTS.SAV" FOR RANDOM AS #2 LEN = 4

PUT #2, 1, g_screen_off&
PUT #2, 2, g_tiles_off&
PUT #2, 3, g_view_base&
PUT #2, 4, g_view_base2&
PUT #2, 5, g_view_cell_base&
PUT #2, 6, g_view_row_base&
PUT #2, 7, g_view_stride&
PUT #2, 8, g_frame_counter&
CLOSE #2
OPEN "REGINTS.SAV" FOR RANDOM AS #2 LEN = 2

PUT #2, 1, g_window_state
PUT #2, 2, g_anim_phase
PUT #2, 3, g_reg_0b9a
PUT #2, 4, g_anim_aux
PUT #2, 5, g_redraw_selector
PUT #2, 6, g_marker_frame_x
PUT #2, 7, g_marker_frame_y
PUT #2, 8, g_step_a
PUT #2, 9, g_step_b
PUT #2, 10, g_marker_code0
PUT #2, 11, g_marker_code1
PUT #2, 12, g_marker_code2
PUT #2, 13, g_marker_code3
PUT #2, 14, g_tileset
PUT #2, 15, g_look_flag_bba
PUT #2, 16, g_view_toggle_bbc
PUT #2, 17, g_reg_0bc0
PUT #2, 18, g_reg_0bc2
PUT #2, 19, g_reg_0bc4
PUT #2, 20, g_reg_0bc6
PUT #2, 21, g_reg_0bc8
PUT #2, 22, g_reg_0bca
PUT #2, 23, g_cursor_shape
PUT #2, 24, g_step_variant
PUT #2, 25, g_reg_0bd0
PUT #2, 26, g_reg_0bd2
PUT #2, 27, g_step_guard
PUT #2, 28, g_game_state
PUT #2, 29, g_reg_0bd8
PUT #2, 30, g_view_center_x
PUT #2, 31, g_view_center_y
PUT #2, 32, g_view_target_x
PUT #2, 33, g_view_target_y
PUT #2, 34, g_reg_0be2
PUT #2, 35, g_monsters_unlocked
PUT #2, 36, g_view_cell_x
PUT #2, 37, g_view_cell_y
PUT #2, 38, g_view_cell_src_x
PUT #2, 39, g_view_cell_src_y
PUT #2, 40, g_tile_rot_ep
PUT #2, 41, g_tile_cnt_bf0
PUT #2, 42, g_tile_rot_sp
PUT #2, 43, g_tile_rot_sm
PUT #2, 44, g_move_step_tile
PUT #2, 45, g_view_iter_lo
PUT #2, 46, g_view_iter_hi
PUT #2, 47, g_view_iter_cnt
PUT #2, 48, g_win_copy_index
PUT #2, 49, g_gm_attack
PUT #2, 50, g_losi_attack
PUT #2, 51, g_hint_counter
PUT #2, 52, g_monsters_active
PUT #2, 53, g_flee_timer
PUT #2, 54, g_batch_size
PUT #2, 55, g_map_view_mode
PUT #2, 56, g_init_cnt_a
PUT #2, 57, g_init_cnt_b
PUT #2, 58, g_const_401
PUT #2, 59, g_reg_0c1e
PUT #2, 60, g_init_flag_a
PUT #2, 61, g_init_flag_b
PUT #2, 62, g_parse_flag
PUT #2, 63, g_gm_ac
PUT #2, 64, g_losi_ac
PUT #2, 65, g_cursor_blink
PUT #2, 66, g_player_dead
PUT #2, 67, g_gm_str
PUT #2, 68, g_gm_int
PUT #2, 69, g_gm_hp
PUT #2, 70, g_gm_mana
PUT #2, 71, g_gm_kills
PUT #2, 72, g_gm_face
PUT #2, 73, g_losi_str
PUT #2, 74, g_losi_int
PUT #2, 75, g_losi_hp
PUT #2, 76, g_losi_mana
PUT #2, 77, g_losi_kills
PUT #2, 78, g_losi_face
PUT #2, 79, g_gm_str_lvl
PUT #2, 80, g_gm_int_lvl
PUT #2, 81, g_gm_mana_max
PUT #2, 82, g_gm_hp_max
PUT #2, 83, g_losi_str_lvl
PUT #2, 84, g_losi_int_lvl
PUT #2, 85, g_losi_mana_max
PUT #2, 86, g_losi_hp_max
PUT #2, 87, g_shot_frame
PUT #2, 88, g_dialog_flag_a
PUT #2, 89, g_dialog_active
PUT #2, 90, g_dialog_flag_b
PUT #2, 91, g_far_cnt
CLOSE #2
OPEN "PARRAY.DAT" FOR RANDOM AS #2 LEN = 2
n = 0
FOR jj = 401 TO 480
    FOR i = 1 TO 130
        n = n + 1
        PUT #2, n, g_tile(i, jj)
    NEXT i
NEXT jj
CLOSE #2
OPEN "MA.SAV" FOR RANDOM AS #2 LEN = 2
i = 0
FOR a = 0 TO 11
    FOR b = 0 TO 11
        i = i + 1
        PUT #2, i, g_map(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "MOBJ.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 1 TO 100
    PUT #2, b, g_sprite_buf(b)
NEXT b
CLOSE #2
OPEN "PTEMP.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 1 TO 100
    PUT #2, b, g_marker_buf(b)
NEXT b
CLOSE #2
n = 0
OPEN "S1.SAV" FOR RANDOM AS #2 LEN = 2
FOR b = 0 TO 770
    n = n + 1
    PUT #2, n, g_pal_buf(b)
NEXT b
CLOSE #2
OPEN "INVLO.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 4
    FOR b = 1 TO 4
        i = i + 1
        PUT #2, i, g_invlo$(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "INVGM.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 4
    FOR b = 1 TO 4
        i = i + 1
        PUT #2, i, g_buf_a$(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "INVBOX.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        PUT #2, i, g_invbox$(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "INVARMGM.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        PUT #2, i, g_gm_equip$(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "INVARMLO.SAV" FOR RANDOM AS #2 LEN = 14
i = 0
FOR a = 1 TO 3
    FOR b = 1 TO 3
        i = i + 1
        PUT #2, i, g_losi_equip$(b, a)
    NEXT b
NEXT a
CLOSE #2
OPEN "PALPAL.SAV" FOR RANDOM AS #2 LEN = 15
PUT #2, 1, g_pal_name$
CLOSE #2
OPEN "ZMGOLD.SAV" FOR RANDOM AS #2 LEN = 4
PUT #2, 1, g_timeout!
CLOSE #2
CLS
PALETTE 7, 0&
PALETTE 0, 0&
SHELL "COPYMPSV.BAT"
SHELL "COPYSVIN.BAT"
CLS
SCREEN 13
OPEN "MAINMAP.DAT" FOR RANDOM AS #5 LEN = 2
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2
k4 = 0
DEF SEG = VARSEG(g_pal_buf(0))
FOR i2 = 0 TO 255
    OUT &H3C8, i2
    OUT &H3C9, PEEK(k4)
    OUT &H3C9, PEEK(k4 + 1)
    OUT &H3C9, PEEK(k4 + 2)
    k4 = k4 + 3
NEXT i2
DEF SEG
set_graph_mode
save_done:
END SUB
