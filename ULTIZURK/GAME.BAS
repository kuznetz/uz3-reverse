REM $DYNAMIC
' GAME - main (first) module of the original\ULTIZURK.EXE image
' (window 0x00000..0x0EA00, 59904 B; far-string pool 0x2F1E, cell DGROUP:0D70).
' BC flags of the original: /O /FPi /S /E /X /Ah /C:512 /G3 (the only module with /E /X).
'
' STRUCTURE (refined at stage 4.8 from the listing temp\ult\GAME_dis.txt, not from
' the old analysis names - those are wrong for 0x0CA3..0x362D):
'   * 0x00046..0x0362D - TOP-LEVEL CODE of the module: 952 /E operators
'     (0x36E7 B). Includes: prologue with DIM (op. 0..26), initialization,
'     main game loop and GOSUB blocks (11 B$RETA returns: 0x0D88, 0x2651,
'     0x26E1, 0x30B2, 0x3188, 0x327D, 0x33A7, 0x342D, 0x34A3, 0x3528,
'     0x3625). With /X each GOSUB is `mov ax,<address>; lcall B$GOSA`
'     (1F40:0C40), RETURN is `lcall B$RETA` (1F40:0C6D).
'   * 0x0362D - first real SUB (`mov cx,<frame>; mov bx,<N>; B$ENRA`,
'     1F40:1397); 52 SUBs total, the last is game_step (0x0A8CD..0x0BB90).
'   The /E block appearance at 0x0CA3..0x362D is a continuation of the top level,
'   not the "bodies" of the old analysis (blGAME_fill_desc_table_16x130 etc.).

DEFINT A-Z

' --- SUBs called from other modules ---
DECLARE SUB show_hint_line ()
DECLARE SUB update_clock_line ()
DECLARE SUB update_status_line ()
DECLARE SUB redraw_status_window ()
DECLARE SUB clear_window_clock ()
DECLARE SUB init_ui_table ()
DECLARE SUB set_graph_mode ()
DECLARE SUB update_view_sizes ()
DECLARE SUB anim_phase_key_2ef9 ()
DECLARE SUB anim_step_key_2efe ()
DECLARE SUB anim_tick ()
DECLARE SUB scan_map_cells ()
DECLARE SUB parse_option_tokens ()
DECLARE SUB prepare_view_bases ()
DECLARE SUB shift_text_block_fwd ()
DECLARE SUB shift_text_block_back ()
DECLARE SUB set_vga_palette ()
DECLARE SUB draw_cells_batch ()
DECLARE SUB draw_map_view ()
DECLARE SUB build_sprite_frames ()
DECLARE SUB dialog_frame (a, b, c, d)
DECLARE SUB draw_text_block (a, b, c, d)
DECLARE SUB text_block_mode0 ()
DECLARE SUB text_block_mode1 ()
DECLARE SUB text_block_mode2 ()
DECLARE SUB text_block_mode3 (a, b, c, d)
DECLARE SUB read_crt_pair (a, b)

' --- SUBs called only from GAME ---
DECLARE SUB title_logo ()
DECLARE SUB match_cmd_string ()
DECLARE SUB page_a ()
DECLARE SUB page_b ()
DECLARE SUB blink_delay ()
DECLARE SUB repaint_panels ()
DECLARE SUB fullscreen_panel ()
DECLARE SUB get_desc_a58_elem0_alt ()
DECLARE SUB count_cell_types ()
DECLARE SUB poll_device ()
DECLARE SUB recalc_view_on_scroll ()
DECLARE SUB pause_and_menu ()
DECLARE SUB switch_view_mode ()
DECLARE SUB handle_key_2eff ()
DECLARE SUB fatal_exit ()
DECLARE SUB empty_stub ()

' --- SUBs of other modules called from GAME ---
DECLARE SUB load_game ()
DECLARE SUB talk_main ()
DECLARE SUB make_monsters ()
DECLARE SUB use_map ()
DECLARE SUB inv_main ()
DECLARE SUB shift_region_melee ()
DECLARE SUB attack_main ()
DECLARE SUB mouse_step ()


' ==================== TOP-LEVEL CODE (op. 0..951) ====================
'of the original come BEFORE DIMs (verified by build: otherwise B$DDIM moves
' to the start of the GAME window and the window stops matching 0x0046).
CLS                                                    ' push -1; B$SCLS
PALETTE 7, 0&                                          ' push 7; push LONG 0; B$PAL2
SHELL "COPYMAP.BAT"                                    ' push "COPYMAP.BAT"; B$SSHL
SHELL "COPYINV.BAT"                                    ' push "COPYINV.BAT"; B$SSHL
CLS                                                    
SCREEN 13                                              ' push 1; push 13; push 2; 1F40:0000
RANDOMIZE TIMER                                        ' B$TIMR -> double -> B$RNZP

' --- op. 7..26: DIM SHARED (61 descriptors, order = B$DDIM order) ---
' Grouping follows /E records: one operator - several arrays.
DIM SHARED g_tile(130, 480), g_map(11, 11), g_cell_x(11), g_cell_y(11), g_marker_buf(256)
DIM SHARED g_marker_buf2(256)
DIM SHARED g_tiles_3(130, 2), g_a1d0(11, 11)
DIM SHARED g_a1fe(130, 7), g_a22c(130, 7), g_a25a(130, 7)
DIM SHARED g_a288(130, 7), g_a2b6(130, 7), g_a2e4(130, 7), g_a312(130, 7), g_a340(130, 7)
DIM SHARED g_sprite_buf(100), g_tilemap(256, 16)
DIM SHARED g_a3a4(256, 4)
DIM SHARED g_move_tiles(130, 16)
DIM SHARED g_mon1(130, 8), g_mon2(130, 8), g_mon3(130, 8)
DIM SHARED g_mon4(130, 8), g_mon5(130, 8), g_mon6(130, 8)
DIM SHARED g_mon7(130, 8), g_mon8(130, 8), g_mon9(130, 8)
DIM SHARED g_mon_x(7), g_mon_y(7), g_mon_hp(7), g_mon_kind(7), g_mon_dmg(7)
DIM SHARED g_pic_buf(1710), g_pal_buf(770), g_strip_a(256), g_strip_b(256)
DIM SHARED g_wintbl_a&(27), g_wintbl_b&(23)
DIM SHARED g_invlo$(4, 4), g_buf_a$(4, 4), g_invbox$(3, 3)
DIM SHARED g_wx_a(4), g_wy_a(4), g_wx_b(4), g_wy_b(4), g_wx_c(3), g_wy_c(3)
DIM SHARED g_gm_equip$(3, 3), g_wx_d(3), g_wy_d(3)
DIM SHARED g_losi_equip$(3, 3), g_wx_e(3), g_wy_e(3)
DIM SHARED g_tmp$(3, 3), g_pal&(30)
DIM SHARED g_screen_tiles(130, 23), g_cell_scr_x(23), g_cell_scr_y(23), g_sprite(130, 1)

' --- DGROUP strings ---
DIM SHARED g_dlg_resp$
DIM SHARED g_item_name$
DIM SHARED g_clock$
DIM SHARED g_walk_cells$
DIM SHARED g_naga_cells$
DIM SHARED g_pal_name$

' --- scalars (names from the 7 modules; order = DGROUP offset order) ---
DIM SHARED g_ui_a
DIM SHARED g_ui_b
DIM SHARED g_ui_a_sv
DIM SHARED g_ui_b_sv
DIM SHARED g_crt_bound_lo
DIM SHARED g_crt_bound_lo2
DIM SHARED g_crt_src_lo
DIM SHARED g_crt_src_lo2
DIM SHARED g_work_buf_3d2
DIM SHARED g_far_cnt
DIM SHARED g_screen_off&
DIM SHARED g_tiles_off&
DIM SHARED g_view_base&
DIM SHARED g_view_base2&
DIM SHARED g_view_cell_base&
DIM SHARED g_view_row_base&
DIM SHARED g_view_stride&
DIM SHARED g_frame_counter&
DIM SHARED g_window_state
DIM SHARED g_anim_phase
DIM SHARED g_reg_0b9a
DIM SHARED g_anim_aux
DIM SHARED g_redraw_selector
DIM SHARED g_map_w
DIM SHARED g_map_h
DIM SHARED g_marker_frame_x
DIM SHARED g_marker_frame_y
DIM SHARED g_step_a
DIM SHARED g_step_b
DIM SHARED g_marker_code0
DIM SHARED g_marker_code1
DIM SHARED g_marker_code2
DIM SHARED g_marker_code3
DIM SHARED g_tileset
DIM SHARED g_look_flag_bba
DIM SHARED g_view_toggle_bbc
DIM SHARED g_monsters_frozen
DIM SHARED g_reg_0bc0
DIM SHARED g_reg_0bc2
DIM SHARED g_reg_0bc4
DIM SHARED g_reg_0bc6
DIM SHARED g_reg_0bc8
DIM SHARED g_reg_0bca
DIM SHARED g_cursor_shape
DIM SHARED g_step_variant
DIM SHARED g_reg_0bd0
DIM SHARED g_reg_0bd2
DIM SHARED g_step_guard
DIM SHARED g_game_state
DIM SHARED g_reg_0bd8
DIM SHARED g_view_center_x
DIM SHARED g_view_center_y
DIM SHARED g_view_target_x
DIM SHARED g_view_target_y
DIM SHARED g_reg_0be2
DIM SHARED g_monsters_unlocked
DIM SHARED g_view_cell_x
DIM SHARED g_view_cell_y
DIM SHARED g_view_cell_src_x
DIM SHARED g_view_cell_src_y
DIM SHARED g_tile_rot_ep
DIM SHARED g_tile_cnt_bf0
DIM SHARED g_tile_rot_sp
DIM SHARED g_tile_rot_sm
DIM SHARED g_move_step_tile
DIM SHARED g_view_iter_lo
DIM SHARED g_view_iter_hi
DIM SHARED g_view_iter_cnt
DIM SHARED g_win_copy_index
DIM SHARED g_gm_attack
DIM SHARED g_losi_attack
DIM SHARED g_hint_counter
DIM SHARED g_monsters_active
DIM SHARED g_flee_timer
DIM SHARED g_batch_size
DIM SHARED g_map_view_mode
DIM SHARED g_tileset_cnt1
DIM SHARED g_tileset_cnt2
DIM SHARED g_tileset_cnt3
DIM SHARED g_tileset_cnt4
DIM SHARED g_init_cnt_a
DIM SHARED g_init_cnt_b
DIM SHARED g_const_401
DIM SHARED g_reg_0c1e
DIM SHARED g_init_flag_a
DIM SHARED g_init_flag_b
DIM SHARED g_parse_flag
DIM SHARED g_gm_ac
DIM SHARED g_losi_ac
DIM SHARED g_cursor_blink
DIM SHARED g_player_dead
DIM SHARED g_gm_str
DIM SHARED g_gm_int
DIM SHARED g_gm_hp
DIM SHARED g_gm_mana
DIM SHARED g_gm_kills
DIM SHARED g_gm_face
DIM SHARED g_losi_str
DIM SHARED g_losi_int
DIM SHARED g_losi_hp
DIM SHARED g_losi_mana
DIM SHARED g_losi_kills
DIM SHARED g_losi_face
DIM SHARED g_gm_str_lvl
DIM SHARED g_gm_int_lvl
DIM SHARED g_gm_mana_max
DIM SHARED g_gm_hp_max
DIM SHARED g_losi_str_lvl
DIM SHARED g_losi_int_lvl
DIM SHARED g_losi_mana_max
DIM SHARED g_losi_hp_max
DIM SHARED g_shot_frame
DIM SHARED g_dialog_flag_a
DIM SHARED g_dialog_active
DIM SHARED g_dialog_flag_b
DIM SHARED g_timeout!
DIM SHARED g_strike_x
DIM SHARED g_strike_y
DIM SHARED g_write_seg_selector

' --- GAME own cells (working names by DGROUP offset; names - stage 4.9) ---
DIM SHARED g_c6e
DIM SHARED g_c70
DIM SHARED g_c72
DIM SHARED g_c74$
DIM SHARED g_c78
DIM SHARED g_c7a
DIM SHARED g_c7c
DIM SHARED g_c7e$
DIM SHARED g_c82
DIM SHARED g_c84
DIM SHARED g_c86
DIM SHARED g_c88
DIM SHARED g_c8a
DIM SHARED g_c40
DIM SHARED g_rate!
DIM SHARED g_c8c
DIM SHARED g_c96$
DIM SHARED g_c9a$
DIM SHARED g_cheat_on
DIM SHARED g_ca8
DIM SHARED g_cb2$
DIM SHARED g_cb6$
DIM SHARED g_step_tick
DIM SHARED g_monster_turn_roll
DIM SHARED g_mouse_left
DIM SHARED g_mouse_right
DIM SHARED g_cc6
DIM SHARED g_cc8
DIM SHARED g_b7e&
DIM SHARED g_b82&
DIM SHARED g_cde
DIM SHARED g_ce2
DIM SHARED g_ce6
DIM SHARED g_ce8
DIM SHARED g_cea
DIM SHARED g_cec
DIM SHARED g_cee$
DIM SHARED g_cf2
DIM SHARED g_cf4
DIM SHARED g_cf6
DIM SHARED g_cf8
DIM SHARED g_cfa
DIM SHARED g_cfc
DIM SHARED g_cfe
DIM SHARED g_d00$
DIM SHARED g_d04
DIM SHARED g_d06
DIM SHARED g_d08
DIM SHARED g_d0a
DIM SHARED g_d0c
DIM SHARED g_d0e
DIM SHARED g_d10
DIM SHARED g_d12
DIM SHARED g_d14
DIM SHARED g_d16
DIM SHARED g_d18
DIM SHARED g_d22
DIM SHARED g_d24&
DIM SHARED g_d28&
DIM SHARED g_d2c
DIM SHARED g_d2e
DIM SHARED g_d30
DIM SHARED g_d32
DIM SHARED g_d34
DIM SHARED g_d36
DIM SHARED g_d38

' --- continuation of the top level (op. 27..) ---

title_logo                                             'lcall 0:4098 (BLOAD TITL.PLT/TITL.BLD)

FOR g_map_h = 1 TO 11                                  
    FOR g_map_w = 1 TO 11                              
        g_a1d0(g_map_w, g_map_h) = 10                  
    NEXT g_map_w, g_map_h                              '(NEXT with two variables - one operator)

RESTORE map_init                                       'mov ax,0x5C5; B$RSTB
FOR g_map_h = 4 TO 8                                   
    FOR g_map_w = 4 TO 8                               
        READ g_a1d0(g_map_w, g_map_h)                  
    NEXT g_map_w, g_map_h                              
'DATA line (nop at 0x5C5); content - from the original DATA dump
map_init:
DATA 5,3,3,3,6,2,5,3,6,1,2,2,9,1,1,2,7,4,8,1,7,4,4,4,8

RESTORE tbl_a                                          'mov ax,0x2F10; B$RSTB
FOR g_c6e = 1 TO 27                                    
    READ g_wintbl_a&(g_c6e)                            
NEXT g_c6e                                             
g_init_cnt_a = 0                                '(label tbl_a - at 0x2F10 in the original)
g_init_flag_a = 1                                      
FOR g_c6e = 1 TO 23                                    
    READ g_wintbl_b&(g_c6e)                            
NEXT g_c6e                                             
g_init_cnt_b = 0                                       
g_init_flag_b = 1                                      

g_walk_cells$ = " 1 2 3 4 5 9 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29"   
g_walk_cells$ = g_walk_cells$ + " 30 31 32 33 34 35 36 37 38 39 40 45 46 47 48 73 74 75 76 77 78 79"   
g_walk_cells$ = g_walk_cells$ + " 96 97 98 108 109 110 112 113 118 119 120 121 122 123 339 263 283 293" 
g_walk_cells$ = g_walk_cells$ + " 124 125 126 127 128 129 130 131 140 148 150 158 159 160 196 224 236"  
g_walk_cells$ = g_walk_cells$ + " 209 271 301 302 311 312 321 291 264 347 340"           
g_walk_cells$ = g_walk_cells$ + " 365 398 380 386 349 397 399 278 284 294 353"           
g_walk_cells$ = g_walk_cells$ + " 110 120 123 246 352 304 60 "                           
g_naga_cells$ = " 41 42 43 44 51 52 53 54 61 62 63 64 65 66 67 68 69 70 71 72 81 82 83 84 85 86 87 88 89 90 91 92 "   

g_c70 = 0                                              
FOR g_c72 = 231 TO 285 STEP 18                         '(0xE7..0x11D)
    g_c70 = g_c70 + 1                                  
    g_wx_a(g_c70) = g_c72                              
NEXT g_c72                                             
g_c70 = 0                                              
FOR g_c72 = 14 TO 68 STEP 18                           '(0x0E..0x44)
    g_c70 = g_c70 + 1                                  
    g_wy_a(g_c70) = g_c72                              
NEXT g_c72                                             
FOR g_c72 = 1 TO 4                                     
    g_wx_b(g_c72) = g_wx_a(g_c72)                      
    g_wy_b(g_c72) = g_wy_a(g_c72) + 85                 '(0x55)
NEXT g_c72                                             
g_c70 = 0                                              
FOR g_c72 = 231 TO 267 STEP 18                         '(0xE7..0x10B)
    g_c70 = g_c70 + 1                                  
    g_wx_d(g_c70) = g_c72                              
NEXT g_c72                                             
g_c70 = 0                                              
FOR g_c72 = 14 TO 50 STEP 18                           '(0x0E..0x32)
    g_c70 = g_c70 + 1                                  
    g_wy_d(g_c70) = g_c72                              
NEXT g_c72                                             
FOR g_c72 = 1 TO 3                                     '(cmp ax,3 in the original)
    g_wx_e(g_c72) = g_wx_d(g_c72)                      
    g_wy_e(g_c72) = g_wy_d(g_c72) + 85                 
NEXT g_c72                                             

RESTORE scr_tab                                        'mov ax,0x8D8; B$RSTB
FOR g_c6e = 1 TO 23                                    
    g_cell_scr_x(g_c6e) = 196                          '(0xC4)
    READ g_c74$, g_cell_scr_y(g_c6e)                   
    CLOSE #1                                           
    OPEN g_c74$ FOR RANDOM AS #1 LEN = 2               
    FOR g_c78 = 1 TO 130                               
        GET #1, g_c78, g_screen_tiles(g_c6e, g_c78)    
    NEXT g_c78                                         
NEXT g_c6e                                             
CLOSE #1                                               

'- 6 DATA lines (nops 0x8D8..0x8DE); content - from the DATA dump
scr_tab:
DATA EYEOFF,14,EYEON,14,USEICONX,34,USEICONR,34
DATA INVENBOX,54,TALKOFF,74,TALKON,74
DATA ATTOFF,94,ATTON,94,BOOKOFF,114,BOOKON,114
DATA WALKOFF,134,WALKON,134,DISKICON,154
DATA SEEICON,14,SEEON,14,INVUSE,34,INVON,34,MOVEICON,54
DATA MOVEON,54,PUTICON,74,PUTON,74,EXITICON,94

g_c7a = 0                                              
FOR g_c6e = 125 TO 178 STEP 18                         '(0x7D..0xB2)
    g_c7a = g_c7a + 1                                  
    g_wx_c(g_c7a) = g_c6e                              
NEXT g_c6e                                             
g_c7c = 0                                              
FOR g_c6e = 16 TO 69 STEP 18                           '(0x10..0x45)
    g_c7c = g_c7c + 1                                  
    g_wy_c(g_c7c) = g_c6e                              
NEXT g_c6e                                             
g_parse_flag = 0                                       
g_far_cnt = 0                                          
FOR g_c6e = 1 TO 4                                     
    FOR g_c72 = 1 TO 4                                 
        g_buf_a$(g_c6e, g_c72) = "GREY.ITM"            
        g_invlo$(g_c6e, g_c72) = "GREY.ITM"            
    NEXT g_c72, g_c6e                                  
g_invlo$(4, 4) = "KNIFE1.ITM"                          
g_invlo$(3, 1) = "FOOD2.ITM"                           
g_buf_a$(1, 1) = "HELM1.ITM"                           
g_buf_a$(2, 1) = "FOOD1.ITM"                           
g_dialog_active = 0                                    
g_dialog_flag_a = 1                                    
RESTORE inv_data                                       '(original: address 0x2F1D)
FOR g_map_h = 1 TO 3                         
    FOR g_map_w = 1 TO 3                               
        READ g_gm_equip$(g_map_w, g_map_h)                
        g_losi_equip$(g_map_w, g_map_h) = g_gm_equip$(g_map_w, g_map_h)   
        g_tmp$(g_map_w, g_map_h) = g_gm_equip$(g_map_w, g_map_h)        
    NEXT g_map_w, g_map_h                              
g_gm_equip$(2, 2) = "GMBOX"                               
g_losi_equip$(2, 2) = "LOSIBOX"                          
CLOSE #1                                               
RESTORE scr_data                                       '(original: address 0xB83)
FOR g_c6e = 1 TO 16                          
    READ g_c7e$                                        
    OPEN g_c7e$ FOR RANDOM AS #1 LEN = 2               
    g_c72 = 0                                          
    FOR g_c84 = 1 TO 16                                
        FOR g_c82 = 1 TO 16                            
            g_c72 = g_c72 + 1                          
            GET #1, g_c72, g_tilemap(g_c72, g_c6e)     
        NEXT g_c82                                     
    NEXT g_c84                                         
    CLOSE #1                                           
NEXT g_c6e                                             
CLOSE #1                                               
scr_data:
DATA DUPR1.PXS,DUPRS.PXS,DUPR2.PXS,DUPRS.PXS
DATA DUPL1.PXS,DUPLS.PXS,DUPL2.PXS,DUPLS.PXS
DATA DUPB1.PXS,DUPBS.PXS,DUPB2.PXS,DUPBS.PXS
DATA DUPF1.PXS,DUPFS.PXS,DUPF2.PXS,DUPFS.PXS
CLOSE #1                                               
RESTORE a3_data                                        '(original: address 0xC29)
FOR g_c6e = 1 TO 4                            
    READ g_c7e$                                        
    OPEN g_c7e$ FOR RANDOM AS #1 LEN = 2               
    g_c72 = 0                                          
    FOR g_c84 = 1 TO 16                                
        FOR g_c82 = 1 TO 16                            
            g_c72 = g_c72 + 1                          
            GET #1, g_c72, g_a3a4(g_c72, g_c6e)        
        NEXT g_c82                                     
    NEXT g_c84                                         
    CLOSE #1                                           
NEXT g_c6e                                             
CLOSE #1                                               
a3_data:
DATA BOOM1.PXS,BOOM2.PXS,BOOM3.PXS,BOOM4.PXS
GET (1, 1)-(16, 16), g_move_tiles(1, 1)                
FOR g_c6e = 1 TO 480                                   
    GET (1, 1)-(16, 16), g_tile(1, g_c6e)              
NEXT g_c6e                                             
g_c86 = -1                                             
GOSUB load_panels                                      'mov ax,0xCA3; B$GOSA
GOTO after_panels                                      'jmp 0xD8D (jump over the block)

' --- GOSUB block 0x0CA3..0x0D8D (op. 176..201) ---
load_panels:
g_const_401 = 401                                      '(0x191)
CLOSE #4                                               
IF g_c86 = -1 THEN RESTORE gm_data_a                   '(original: 0xD40)
IF g_c86 = 0 THEN RESTORE gm_data_b                    '(original: 0xD44)
FOR g_c88 = 1 TO 16                                    
    READ g_c7e$                                        
    OPEN g_c7e$ FOR RANDOM AS #4 LEN = 2               
    FOR g_c72 = 1 TO 130                               
        GET #4, g_c72, g_move_tiles(g_c72, g_c88)      
    NEXT g_c72                                         
    CLOSE #4                                           
NEXT g_c88                                             
gm_data_a: DATA LOSIRS,LOSIR1,LOSIRS,LOSIR2
DATA LOSILS,LOSIL1,LOSILS,LOSIL2
DATA LOSIFS,LOSIF1,LOSIFS,LOSIF2
DATA LOSIBS,LOSIB1,LOSIBS,LOSIB2
gm_data_b: DATA LOSINDRS,LOSINDR1,LOSINDRS,LOSINDR2
DATA LOSINDLS,LOSINDL1,LOSINDLS,LOSINDL2
DATA LOSINDFS,LOSINDF1,LOSINDFS,LOSINDF2
DATA LOSINDBS,LOSINDB1,LOSINDBS,LOSINDB2
FOR g_c72 = 1 TO 130                                   
    g_tile(g_c72, g_c1c) = g_move_tiles(g_c72, 13)     
NEXT g_c72                                             
RETURN                                                 'lcall B$RETA
after_panels:

' --- continuation of the top level after GOSUB (op. 202..) ---
repaint_panels                                         'lcall 0:5909
CLOSE #1                                               
OPEN "Z3TILES" FOR RANDOM AS #1 LEN = 2                
g_tiles_off& = 0                                       
FOR g_c6e = 1 TO 400                                   '(0x190)
    FOR g_c72 = 1 TO 130                               
        g_tiles_off& = g_tiles_off& + 1                '(LONG: add ax,1; adc dx,0)
        GET #1, g_tiles_off&, g_tile(g_c72, g_c6e)     
    NEXT g_c72                                         
NEXT g_c6e                                             
CLOSE #1                                               
CLOSE #1                                               
OPEN "BACKW1" FOR RANDOM AS #1 LEN = 2                 
FOR g_c78 = 1 TO 130                                   
    GET #1, g_c78, g_tiles_3(g_c78, 0)                 
NEXT g_c78                                             
CLOSE #1                                               
RESTORE invy_data                                      '(original: address 0xEF2)
FOR g_c6e = 1 TO 4                                     
    READ g_c7e$, g_c8a                                
    CLOSE #1                                           
    OPEN g_c7e$ FOR RANDOM AS #1 LEN = 2               
    FOR g_c78 = 1 TO 130                               
        GET #1, g_c78, g_tile(g_c78, g_c8a)            
    NEXT g_c78                                         
NEXT g_c6e                                             
CLOSE #1                                               
invy_data: DATA TENTUL,409,TENTUR,419,TENTLL,429,TENTLR,439
OPEN "BACKW2" FOR RANDOM AS #1 LEN = 2                 
FOR g_c78 = 1 TO 130                                   
    GET #1, g_c78, g_tiles_3(g_c78, 1)                 
NEXT g_c78                                             
CLOSE #1                                               
OPEN "BACKW3" FOR RANDOM AS #1 LEN = 2                 
FOR g_c78 = 1 TO 130                                   
    GET #1, g_c78, g_tiles_3(g_c78, 2)                 
NEXT g_c78                                             
CLOSE #1                                               

g_map_w = 0                                            
FOR g_c6e = 9 TO 169 STEP 16                           '(0x09..0xA9)
    g_map_w = g_map_w + 1                              
    g_cell_x(g_map_w) = g_c6e                          
    g_cell_y(g_map_w) = g_c6e                          
NEXT g_c6e                                             
g_view_center_y = 0                                    
CLOSE #1                                               
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2            
FOR g_view_base2& = 634 TO 644                         '(0x27A..0x284)
    g_view_center_y = g_view_center_y + 1              
    g_view_center_x = 0                                
    FOR g_view_base& = 138 TO 148                      '(0x08A..0x094)
        g_view_center_x = g_view_center_x + 1          
        g_screen_off& = (g_view_base2& - 1) * 1024 + g_view_base&   
        GET #1, g_screen_off&, g_map(g_view_center_x, g_view_center_y)   
    NEXT g_view_base&, g_view_base2&                   
CLOSE #1                                               
g_view_center_x = 138                                  
g_view_center_y = 634                                  
g_view_target_x = g_view_center_x + 5                  
g_view_target_y = g_view_center_y + 5                  
g_game_state = 50                                      '(0x32)
g_step_guard = 1                                       
g_reg_0bd8 = 150                                       '(0x96)
g_anim_aux = 1                                         
g_anim_phase = 0                                       
g_frame_counter& = 1                                   
g_reg_0bc4 = 4                                         
g_rate! = .9                                           '(dword 0x3F666666)
g_pal_name$ = "NORM"                                   
g_flee_timer = 0                                      
g_monsters_active = 0                                     
g_batch_size = 0                                      
g_map_view_mode = 0                                        
g_c40 = 0                                              
g_reg_0be2 = 1                                         
g_monsters_unlocked = 0                                      
g_reg_0bc0 = 1                                         
g_reg_0bc2 = 1                                         
g_tileset_cnt1 = 1                                     
g_tileset_cnt2 = 5                                     
g_tileset_cnt3 = 10                                    
g_tileset_cnt4 = 13                                    
g_step_variant = 1                                     
g_tileset = g_tileset_cnt3                             
g_view_cell_x = g_view_target_x                        
g_view_cell_y = g_view_target_y + 1                    
g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1    
g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1    
g_tile_rot_ep = 1                                      
g_tile_cnt_bf0 = 5                                     
g_tile_rot_sp = 9                                      
g_tile_rot_sm = 13                                     
g_move_step_tile = 13                                  
g_marker_frame_x = g_view_target_x                     
g_marker_frame_y = g_view_target_y + 1                 
g_gm_str = 9                                         
g_gm_int = 20                                        
g_gm_hp = 60                                        
g_gm_mana = 12                                        
g_gm_ac = 0                                         
g_gm_attack = g_gm_str                          
g_gm_kills = 25                                        
g_losi_str = 7                                         
g_losi_int = 10                                        
g_losi_hp = 50                                        
g_losi_mana = 10                                        
g_losi_ac = 0                                         
g_losi_attack = g_losi_str                          
g_losi_kills = 0                                         
g_gm_str_lvl = g_gm_str                                
g_gm_int_lvl = g_gm_int                                
g_gm_mana_max = g_gm_mana                                
g_gm_hp_max = g_gm_hp                                
g_losi_str_lvl = g_losi_str                                
g_losi_int_lvl = g_losi_int                                
g_losi_mana_max = g_losi_mana                                
g_losi_hp_max = g_losi_hp                                
g_timeout! = 500                                       '(dword 0x43FA0000)
g_cursor_blink = 1                                         
g_redraw_selector = 4                                  
g_gm_face = 1                                         
g_losi_face = 1                                         
g_player_dead = 0                                         
g_monsters_frozen = 0                                        
handle_key_2eff                                        'lcall 0:A487
CLOSE #1                                               
CLOSE #5                                               
OPEN "MAINMAP.DAT" FOR RANDOM AS #5 LEN = 2            
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2            
g_c8c = 9                                              
g_view_stride& = 1029866                               '(0xFB6EA)
PUT #1, g_view_stride&, g_c8c                          
g_view_stride& = 58461                                 '(0xE45D)
PUT #1, g_view_stride&, g_c8c                          
g_view_stride& = 986163                                '(0xF0C33)
PUT #1, g_view_stride&, g_c8c                          
text_block_mode0                                       
dialog_frame 2, 2, &HBA, &H12F                         
text_block_mode2                                       
g_c72 = 401                                            '(0x191)
g_const_401 = 401                                      
g_view_cell_base& = g_view_cell_x                      
g_view_row_base& = g_view_cell_y                       
g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&   
GET #1, g_view_stride&, g_window_state                 
GET #1, g_view_stride&, g_const_401                    
g_map(g_view_cell_src_x, g_view_cell_src_y) = g_const_401    
g_win_copy_index = -1                                  
DEF SEG = VARSEG(g_tile(1, g_const_401))               
FOR g_c72 = 3 TO 130                                   
    g_win_copy_index = g_win_copy_index + 2            
    g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(g_c72, g_const_401)))       
    g_strip_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(g_c72, g_const_401)) + 1)   
NEXT g_c72                                             
g_win_copy_index = -1                                  
DEF SEG = VARSEG(g_tile(1, g_tile(1, g_window_state))) 
FOR g_c72 = 3 TO 130                                   
    g_win_copy_index = g_win_copy_index + 2            
    g_strip_b(g_win_copy_index) = PEEK(VARPTR(g_tile(g_c72, g_window_state)))    
    g_strip_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(g_c72, g_window_state)) + 1)   
NEXT g_c72                                             
DEF SEG                                                
FOR g_c72 = 1 TO 256                                   
    IF g_strip_a(g_c72) = 83 THEN g_strip_a(g_c72) = g_strip_b(g_c72)
NEXT g_c72                                             
g_c72 = 2                                              
DEF SEG = VARSEG(g_tile(1, g_const_401))               
FOR g_win_copy_index = 1 TO 255 STEP 2                 
    g_c72 = g_c72 + 1                                  
    POKE VARPTR(g_tile(g_c72, g_const_401)), g_strip_a(g_win_copy_index)         
    POKE VARPTR(g_tile(g_c72, g_const_401)) + 1, g_strip_a(g_win_copy_index + 1) 
NEXT g_win_copy_index                                  
DEF SEG                                                
FOR g_rate! = .9 TO 0 STEP -.01                        
    match_cmd_string                                   
NEXT g_rate!                                           
g_c96$ = "D"                                           
g_rate! = .01                                          
match_cmd_string                                       
CLS                                                    
get_desc_a58_elem0_alt                                 
g_rate! = .01                                          
match_cmd_string                                       
set_graph_mode                                         
draw_map_view                                          'lcall 0:4DB1
GOSUB 4000                                             'mov ax,0x2656; B$GOSA
PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET      
g_c72 = 0                                              
FOR g_c84 = 89 TO 104                                  '(0x59..0x68)
    FOR g_c82 = 89 TO 104                              
        g_c72 = g_c72 + 1                              
        IF g_tilemap(g_c72, g_tileset) <> 83 THEN PSET (g_c82, g_c84), g_tilemap(g_c72, g_tileset)   '(0x53)
    NEXT g_c82                                         
NEXT g_c84                                             
g_cursor_shape = 1                                     
g_hint_counter = 0                                      
CLOSE #2                                               
OPEN "MENU.DAT" FOR RANDOM AS #2 LEN = 6               
GET #2, 1, g_c9a$                                      
CLOSE #2                                               
g_c9a$ = RTRIM$(g_c9a$)                                
IF g_c9a$ = "LOAD" THEN                                
    load_game                                          'lcall 1B10:02D7
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    g_cheat_on = 0                                          
    GOTO menu_again                                    'jmp 0x1857
END IF                                                 ' (record /E at 0x17B0)
FOR g_rate! = .01 TO .9 STEP .01                       
    match_cmd_string                                   
NEXT g_rate!                                           
g_rate! = .9                                           
FOR g_ca8 = 1 TO 25                                    
    update_clock_line                                  
NEXT g_ca8                                             
g_dialog_active = 1                                    
g_losi_face = 1                                         
g_dialog_flag_a = 3                                    
talk_main                                              'lcall 18C1:00A6
text_block_mode0                                       
dialog_frame 2, 2, &HBA, &H12F                         
text_block_mode2                                       
g_dialog_flag_a = 1                                    
g_cheat_on = 0                                              
menu_again: g_cb2$ = INKEY$                            '(0x1857)
input_loop: g_cb2$ = INKEY$                            '(0x1864)
clear_window_clock                                     
IF g_cb2$ = "~" AND g_cheat_on = 0 THEN                     
    g_cheat_on = 1                                          
    show_hint_line                                     
    PRINT "T-ele,!-lite,D-mons,L-lev,%-hour,I-tem";    
    BEEP                                               
    SLEEP 1                                            
    g_cb2$ = ""                                        
    GOTO input_loop                                    
END IF                                                 ' (record /E at 0x18B9)
IF g_cb2$ = "~" AND g_cheat_on = 1 THEN                     
    g_cheat_on = 0                                          
    show_hint_line                                     
    PRINT "Cheat off!";                                
    BEEP                                               
    SLEEP 1                                            
    g_cb2$ = ""                                        
    GOTO input_loop                                    
END IF                                                 ' (0x18FD)
IF g_cb2$ = "T" AND g_cheat_on = 1 THEN pause_and_menu: GOTO menu_again   
IF g_cb2$ = "^" THEN GOSUB coords_block: GOTO input_loop   '(block 0x2607)
IF g_cb2$ = "%" AND g_cheat_on = 1 THEN                     '(block form: has END IF)
    show_hint_line                                     
    PRINT "COUNT=58   ";                               
    g_anim_phase = 58                                  '(0x3A)
END IF                                                 ' (0x1962)
IF g_cb2$ = "1" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's run!";: g_redraw_selector = 0   
IF g_cb2$ = "2" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk fast!";: g_redraw_selector = 2   
IF g_cb2$ = "3" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk normally.";: g_redraw_selector = 4   
IF g_cb2$ = "4" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk slowly...";: g_redraw_selector = 7   
IF g_cb2$ = "5" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "We must proceed great caution!";: g_redraw_selector = 10   
IF g_cb2$ = "@" THEN g_c86 = NOT g_c86: SOUND 3000, 1: GOSUB load_panels   '(0xCA3)
IF g_cb2$ = "!" AND g_cheat_on = 1 THEN set_vga_palette     ' lcall 0:5853
IF g_cb2$ = "D" AND g_cheat_on = 1 THEN BEEP: make_monsters  
IF g_cb2$ = "L" AND g_cheat_on = 1 THEN                     
    LOCATE 1, 1                                        
    PRINT "GMKILL,LOKILL"; g_gm_kills; g_losi_kills      
    INPUT "Cheat off!"; g_gm_kills, g_losi_kills         
    GOTO input_loop                                    
END IF
IF g_cb2$ = "I" AND g_cheat_on = 1 THEN                     
    show_hint_line                                     
    LOCATE 1, 1                                        
    PRINT "Item ID w/o .ITM: goes to 4,4";             
    INPUT "Cheat off!"; g_cb6$                         
    g_cb6$ = UCASE$(g_cb6$)                            
    g_buf_a$(4, 4) = g_cb6$ + ".ITM"                   
    BEEP                                               
END IF
IF g_cb2$ = "Q" THEN                                   
    load_game                                          
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    GOTO input_loop                                    
END IF
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, g_mouse_left, g_mouse_right   
g_crt_bound_lo2 = g_crt_src_lo2 + 8                  
g_crt_bound_lo = g_crt_src_lo + 8                    
FOR g_cc8 = 4 TO 8                                     
    FOR g_cc6 = 4 TO 8                                 
        IF g_cell_x(g_cc6) <= g_crt_bound_lo2 AND g_cell_x(g_cc6) + 15 >= g_crt_bound_lo2 AND g_cell_y(g_cc8) <= g_crt_bound_lo AND g_cell_y(g_cc8) + 15 >= g_crt_bound_lo THEN   
            g_cursor_shape = g_a1d0(g_cc6, g_cc8)      
            GOTO cc_fatal                              
        END IF
    NEXT g_cc6, g_cc8                                  
IF g_crt_bound_lo2 > 121 OR g_crt_bound_lo2 < 73 OR g_crt_bound_lo > 121 OR g_crt_bound_lo < 73 THEN   
    g_cursor_shape = 10                                
    GOTO cc_fatal                                      
END IF
cc_fatal:
fatal_exit                                             
IF g_crt_bound_lo > 190 AND g_mouse_left <> 0 THEN            
    SOUND 4000, 1                                      
    show_hint_line                                     
END IF
IF g_crt_bound_lo2 > 237 AND g_crt_bound_lo2 < 294 AND g_crt_bound_lo > 17 AND g_crt_bound_lo < 78 AND g_mouse_left <> 0 THEN   
    SOUND 3000, 1                                      
    page_a                                             
    update_clock_line                                  
    GOTO input_loop                                    
END IF
IF g_crt_bound_lo2 > 237 AND g_crt_bound_lo2 < 294 AND g_crt_bound_lo > 102 AND g_crt_bound_lo < 164 AND g_mouse_left <> 0 THEN   
    SOUND 3000, 1                                      
    page_b                                             
    update_clock_line                                  
    GOTO input_loop                                    
END IF
IF g_cell_scr_x(3) <= g_crt_bound_lo2 AND g_cell_scr_x(3) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(3) <= g_crt_bound_lo AND g_cell_scr_y(3) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    use_map                                              
    IF g_parse_flag = 1 THEN update_clock_line: inv_main 
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(5) <= g_crt_bound_lo2 AND g_cell_scr_x(5) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(5) <= g_crt_bound_lo AND g_cell_scr_y(5) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    inv_main                                             
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(12) <= g_crt_bound_lo2 AND g_cell_scr_x(12) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(12) <= g_crt_bound_lo AND g_cell_scr_y(12) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    GOTO after_block_4000                                
END IF
IF g_cell_scr_x(11) <= g_crt_bound_lo2 AND g_cell_scr_x(11) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(11) <= g_crt_bound_lo AND g_cell_scr_y(11) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    PUT (g_cell_scr_x(11), g_cell_scr_y(11)), g_screen_tiles(1, 11), PSET   
    SOUND 4000, 1                                        
    show_hint_line                                       
    COLOR 200                                            '(push 1; push 200; push 2; B$COLR)
    PRINT "We hath"; g_timeout!; "gold pieces, Guildmaster."   
    update_clock_line                                    
    update_clock_line                                    
    PUT (g_cell_scr_x(10), g_cell_scr_y(10)), g_screen_tiles(1, 10), PSET   
END IF
IF g_cell_scr_x(6) <= g_crt_bound_lo2 AND g_cell_scr_x(6) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(6) <= g_crt_bound_lo AND g_cell_scr_y(6) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    talk_main                                            
    text_block_mode0                                     
    dialog_frame 2, 2, &HBA, &H12F                       
    text_block_mode2                                     
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(1) <= g_crt_bound_lo2 AND g_cell_scr_x(1) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(1) <= g_crt_bound_lo AND g_cell_scr_y(1) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    GOSUB pik_block                                      
    GOTO input_loop                                      
END IF
IF g_monsters_active = 0 AND g_mouse_right <> 0 THEN              
    show_hint_line                                     
    GOSUB pik_block                                    
    GOTO input_loop                                    
END IF
IF g_monsters_active = 1 AND INT(RND(1) * 35 + 1) = 3 THEN   
    shift_region_melee                                 
END IF
IF g_cell_scr_x(8) <= g_crt_bound_lo2 AND g_cell_scr_x(8) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(8) <= g_crt_bound_lo AND g_cell_scr_y(8) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    attack_main                                        
END IF
IF g_monsters_active = 1 AND g_mouse_right <> 0 THEN              
    attack_main                                        
END IF
IF g_monsters_active = 1 THEN                             
    fullscreen_panel                                   
END IF
IF g_cell_scr_x(14) <= g_crt_bound_lo2 AND g_cell_scr_x(14) + 15 >= g_crt_bound_lo2 AND g_cell_scr_y(14) <= g_crt_bound_lo AND g_cell_scr_y(14) + 15 >= g_crt_bound_lo AND g_mouse_left <> 0 THEN   
    load_game                                          
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    GOTO input_loop                                    
END IF
g_step_tick = 0                                              
IF g_map_view_mode = 0 AND g_mouse_left <> 0 THEN                 
    g_step_tick = 1                                          
    redraw_status_window                               
    mouse_step                                         
END IF
IF g_map_view_mode = 1 AND g_mouse_left <> 0 THEN                 
    redraw_status_window                               
    mouse_step                                         
END IF
switch_view_mode                                       
IF g_view_toggle_bbc = 2 THEN                          
    recalc_view_on_scroll                              
END IF
IF g_step_tick = 1 AND INT(RND(1) * 99) = 3 THEN             
    make_monsters                                      
END IF
IF g_step_tick = 1 AND g_monsters_active = 1 THEN               
    g_flee_timer = g_flee_timer - 1                  
END IF
IF g_step_tick = 1 AND g_monsters_active = 1 AND g_flee_timer <= 0 THEN   
    draw_cells_batch                                   
END IF
IF g_step_tick = 1 AND INT(RND(1) * 45 + 1) = 2 AND (g_gm_hp < 25 OR g_losi_hp < 25) THEN   
    blink_delay                                        
    g_hint_counter = 0                                  
END IF
IF g_step_tick = 1 THEN                                      
    g_hint_counter = g_hint_counter + 1                  
    IF g_hint_counter > 30 THEN                         
        g_hint_counter = 0                              
        show_hint_line                                 
    END IF
END IF
g_monster_turn_roll = INT(RND(1) * 9 + 1)                            
IF g_monsters_active = 1 AND g_monster_turn_roll = 2 THEN               
    g_player_dead = 0                                     
END IF
IF g_monsters_active = 1 AND g_monster_turn_roll = 2 THEN               
    fullscreen_panel                                   
END IF
IF g_player_dead = 1 THEN                                 
    PALETTE 0, &H3F                                    
    CLS                                                
    FOR g_c6e = 8000 TO 100 STEP -100                  
        SOUND g_c6e, 1                                 
    NEXT g_c6e                                         
    FOR g_c6e = 63 TO 0 STEP -1                        
        PALETTE 0, g_c6e                               
    NEXT g_c6e                                         
    g_gm_face = 1                                     
    g_losi_face = 1                                     
    g_c8c = 9                                          
    g_view_stride& = 1029866                           '(0xFB6EA)
    PUT #1, g_view_stride&, g_c8c                      
    g_view_stride& = 58461                             '(0xE45D)
    PUT #1, g_view_stride&, g_c8c                      
    g_view_stride& = 986163                            '(0xF0C33)
    PUT #1, g_view_stride&, g_c8c                      
    g_gm_hp = g_gm_hp_max                            
    g_losi_hp = g_losi_hp_max                            
    g_gm_str = g_gm_str_lvl                            
    g_losi_str = g_losi_str_lvl                            
    g_gm_int = g_gm_int_lvl                            
    g_losi_int = g_losi_int_lvl                            
    g_gm_mana = g_gm_mana_max                            
    g_losi_mana = g_losi_mana_max                            
    IF g_monsters_active = 1 THEN draw_cells_batch        
    switch_view_mode                                   
    recalc_view_on_scroll                              
    set_graph_mode                                     
    g_player_dead = 0                                     
    show_hint_line                                     
    PRINT "Thou art lucky I found thee!";              
    SLEEP 3                                            
    show_hint_line                                     
    PRINT "Please be more careful!";                   
    SLEEP 2                                            
    show_hint_line                                     
    GOTO input_loop                                    
END IF

' --- GOSUB block coords_block (original 0x2607..0x2651, op. 658..661) ---
coords_block:
    anim_phase_key_2ef9                                          
    show_hint_line                                               
    PRINT "XU,YU"; g_view_target_x; g_view_target_y; " "; g_clock$; FRE(-1); "  "   
    RETURN                                                       

' --- line 4000 (original GOSUB block 0x2656..0x26E1, op. 662..669) ---
4000 REM  block 4000: redraw map (except cell 6,6)
FOR g_map_h = 1 TO 11                                            
    FOR g_map_w = 1 TO 11                                        
        IF g_map_w = 6 AND g_map_h = 6 THEN GOTO cc4000_next   '(skip cell 6,6)
        PUT (g_cell_x(g_map_w), g_cell_y(g_map_h)), g_tile(1, g_map(g_map_w, g_map_h)), PSET   
cc4000_next:
    NEXT g_map_w                                                 
NEXT g_map_h                                                     
RETURN                                                           
after_block_4000:
IF g_view_center_x >= 51 AND g_view_center_x <= 974 AND g_view_center_y >= 51 AND g_view_center_y <= 974 THEN GOTO coords_ok   
BEEP                                                        
show_hint_line                                              
PRINT "Too near edge of world!"                             
SLEEP 2                                                     
show_hint_line                                              
GOTO menu_again                                             
coords_ok:
IF g_view_target_y > 768 THEN                               
    show_hint_line                                          
    PRINT "Use only outdoors!"                              
    SLEEP 2                                                 
    show_hint_line                                          
    GOTO menu_again                                         
END IF
SOUND 4000, 0.5                                             
PUT (g_cell_scr_x(12), g_cell_scr_y(12)), g_screen_tiles(1, 13), PSET   
LINE (53,58)-(135,140), 135, B                              
LINE (52,57)-(136,141), 30, B                               
g_cde = 53                                                  
FOR g_ce8 = g_view_target_y - 40 TO g_view_target_y + 40    
g_cde = g_cde + 1                                           
g_ce2 = 58                                                  
FOR g_ce6 = g_view_target_x - 40 TO g_view_target_x + 40    
g_b7e& = g_ce6                                              
g_b82& = g_ce8                                              
g_ce2 = g_ce2 + 1                                           
g_screen_off& = (g_b82& - 1) * 1024 + g_b7e&                
GET #1, g_screen_off&, g_c72                                              
IF g_c72 > 0 AND g_c72 < 6 THEN PSET (g_cde, g_ce2), 112: GOTO cc696_end   
IF g_c72 > 40 AND g_c72 < 45 THEN PSET (g_cde, g_ce2), INT(RND(1) * 10 + 1) + 48: GOTO cc696_end   
IF g_c72 > 50 AND g_c72 < 55 THEN PSET (g_cde, g_ce2), 41: GOTO cc696_end   
IF g_c72 > 10 AND g_c72 < 21 THEN PSET (g_cde, g_ce2), INT(RND(1) * 10 + 1) + 71: GOTO cc696_end   
IF g_c72 > 100 AND g_c72 < 121 THEN PSET (g_cde, g_ce2), 17: GOTO cc696_end   
IF g_c72 > 157 AND g_c72 < 161 THEN PSET (g_cde, g_ce2), 107: GOTO cc696_end   
IF g_c72 > 140 AND g_c72 < 168 THEN PSET (g_cde, g_ce2), 17: GOTO cc696_end   
IF g_c72 > 72 AND g_c72 < 80 THEN PSET (g_cde, g_ce2), INT(RND(1) * 10 + 1) + 19: GOTO cc696_end   
IF g_c72 > 157 AND g_c72 < 161 THEN PSET (g_cde, g_ce2), 105: GOTO cc696_end   
IF g_c72 = 209 THEN PSET (g_cde, g_ce2), 83: GOTO cc696_end   
IF g_c72 = 275 OR g_c72 = 276 OR g_c72 = 280 OR g_c72 = 285 OR g_c72 = 290 OR g_c72 = 295 OR g_c72 = 296 OR g_c72 = 300 THEN PSET (g_cde, g_ce2), 9: GOTO cc696_end   
IF g_c72 = 373 OR g_c72 = 374 OR g_c72 = 375 OR g_c72 = 383 OR g_c72 = 385 OR g_c72 = 393 OR g_c72 = 394 OR g_c72 = 395 THEN PSET (g_cde, g_ce2), 9: GOTO cc696_end   
IF g_c72 = 122 THEN PSET (g_cde, g_ce2), 161: GOTO cc696_end   
IF g_c72 = 371 OR g_c72 = 372 OR g_c72 = 381 OR g_c72 = 382 THEN PSET (g_cde, g_ce2), 75: GOTO cc696_end   
IF g_c72 = 56 OR g_c72 = 93 OR g_c72 = 100 THEN PSET (g_cde, g_ce2), 75: GOTO cc696_end   
IF g_c72 = 264 OR g_c72 = 284 OR g_c72 = 294 THEN PSET (g_cde, g_ce2), INT(RND(1) * 7 + 105): GOTO cc696_end   
IF g_c72 = 304 THEN PSET (g_cde, g_ce2), INT(RND(1) * 3 + 112): GOTO cc696_end   
PSET (g_cde, g_ce2), 0                                  
cc696_end:
NEXT g_ce6                                              
NEXT g_ce8                                              
g_cea = 99                                              
g_cec = 94                                              
PSET (g_cea, g_cec), 152                                
PSET (g_cea + 1, g_cec), 152                            
PSET (g_cea - 1, g_cec), 152                            
PSET (g_cea, g_cec + 1), 152                            
PSET (g_cea, g_cec - 1), 152                            
FOR g_c6e = 1 TO 50                                     
g_cee$ = INKEY$                                          
NEXT g_c6e                                              
cc762:
ptc_wait:
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, g_mouse_left, g_mouse_right   
clear_window_clock                                     
IF INKEY$ <> "" OR g_mouse_left <> 0 THEN GOTO ptc_done        
GOTO ptc_wait                                          
ptc_done:
SOUND 4000, 0.5                                           
PUT (g_cell_scr_x(12), g_cell_scr_y(12)), g_screen_tiles(1, 12), PSET   
scan_map_cells                                           
PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
IF g_map_view_mode = 1 THEN GOTO menu_again                   
g_c72 = 0                                                 
FOR g_c84 = 89 TO 104                                     
  FOR g_c82 = 89 TO 104                                   
    g_c72 = g_c72 + 1                                     
    IF g_tilemap(g_c72, g_tileset) = 83 THEN g_marker_buf(g_c72) = POINT(g_c82, g_c84) ELSE g_marker_buf(g_c72) = g_tilemap(g_c72, g_tileset)   
  NEXT g_c82                                              
NEXT g_c84                                                
g_c72 = 0                                                 
FOR g_c84 = 89 TO 104                                     
  FOR g_c82 = 89 TO 104                                   
    g_c72 = g_c72 + 1                                     
    IF g_tilemap(g_c72, g_tileset) = 83 THEN PSET (g_c82, g_c84), g_marker_buf(g_c72) ELSE PSET (g_c82, g_c84), g_tilemap(g_c72, g_tileset)   
  NEXT g_c82                                              
NEXT g_c84                                                
update_clock_line                                        
GOTO menu_again                                           
anim_ph_a: DATA 8,AM,9,AM,10,AM,11,AM,12,PM,1,PM,2,PM,3,PM,4,PM,5,PM,6,PM,7,PM
DATA 8,PM,9,PM,10,PM,11,PM,12,AM,1,AM,2,AM,3,AM,4,AM,5,AM,6,AM,7,AM
anim_ph_b:
DATA 00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23
DATA 24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46
DATA 47,48,49,50,51,52,53,54,55,56,57,58,59
anim_data:
DATA 01,02,03,04,05,05,05,05,05,04,02,06,07,08,09,10,11,11,11,11,12,13,14,15
hk2eff_data:
DATA PW1A,PW1B,PW1C,PW1D,PW1E,PW1F,PW1G
DATA PW2A,PW2B,PW2C,PW2D,PW2E,PW2F,PW2G
DATA PW3A,PW3B,PW3C,PW3D,PW3E,PW3F,PW3G
DATA PW4A,PW4B,PW4C,PW4D,PW4E,PW4F,PW4G
DATA PW5A,PW5B,PW5C,PW5D,PW5E,PW5F,PW5G
DATA PW6A,PW6B,PW6C,PW6D,PW6E,PW6F,PW6G
DATA PW7A,PW7B,PW7C,PW7D,PW7E,PW7F,PW7G
DATA PW8A,PW8B,PW8C,PW8D,PW8E,PW8F,PW8G
rp_data:
DATA REAP1,REAP2,REAP3,REAP4,REAP5,REAP6,REAP7,REAP8
DATA SPID1,SPID2,SPID3,SPID4,SPID5,SPID6,SPID7,SPID8
DATA WOLF1,WOLF2,WOLF3,WOLF4,WOLF5,WOLF6,WOLF7,WOLF8
DATA ABOM1,ABOM2,ABOM3,ABOM4,ABOM5,ABOM6,ABOM7,ABOM8
DATA SKEL1,SKEL2,SKEL3,SKEL4,SKEL5,SKEL6,SKEL7,SKEL8
DATA GAZ1,GAZ2,GAZ3,GAZ4,GAZ5,GAZ6,GAZ7,GAZ8
DATA LICHE1,LICHE2,LICHE3,LICHE4,LICHE5,LICHE6,LICHE7,LICHE8
DATA ROBO1,ROBO2,ROBO3,ROBO4,ROBO5,ROBO6,ROBO7,ROBO8
DATA NAGA1,NAGA2,NAGA3,NAGA4,NAGA5,NAGA6,NAGA7,NAGA8
tbl_a:
DATA 786444,917518,1048592,1310740,1441814,1572888,1703962
DATA 1835036,1966110,2162721,2293795,2424869,2555943
DATA 2687017,2818091,2949165,3211313,3342387,3473461
DATA 3604535,3932220,4135231,4136511,4137791,4138303
DATA 4139071,4139583
DATA 1310720,1441792
DATA 1572864,1703936,1835008
DATA 1966080,2097152,2228224
DATA 2359296,2490368,2621440
DATA 2752512,2883584,3014656
DATA 3145728,3276800,3342336
DATA 3407872,3538944,3670016


' --- GOSUB block pik_block (original 0x2F1F..0x32E0, op. 833..892) ---
DATA 3801088,3932160,4128768
inv_data:
DATA BAGBOX,HELMBOX,ARMORBOX,WEAPBOX,GREY,SHEBOX,BAGBOX,SHOEBOX,BAGBOX
rw_data:
DATA -1,-1,0,-1,1,-1,-1,0,1,0,-1,1,0,1,1,1
pik_block:
g_cursor_shape = 10                                          
PUT (g_cell_scr_x(2), g_cell_scr_y(2)), g_screen_tiles(1, 2), PSET   
SOUND 5000, .5                                               
IF g_mouse_right <> 0 THEN GOTO pik_after_clock                  
update_clock_line                                        
pik_after_clock:
pik_text_block: text_block_mode3 g_crt_src_lo, g_crt_src_lo2, g_mouse_left, g_mouse_right   
g_crt_bound_lo2 = g_crt_src_lo2 + 8                          
g_crt_bound_lo = g_crt_src_lo + 8                            
clear_window_clock                                           
FOR g_cf4 = 1 TO 11                                          
    FOR g_cf2 = 1 TO 11                                      
        IF (g_mouse_right OR g_mouse_left) AND g_cell_x(g_cf2) <= g_crt_bound_lo2 AND g_cell_x(g_cf2) + 15 >= g_crt_bound_lo2 AND g_cell_y(g_cf4) <= g_crt_bound_lo AND g_cell_y(g_cf4) + 15 >= g_crt_bound_lo THEN GOTO pik_found   
    NEXT g_cf2, g_cf4                                        
IF g_mouse_right OR g_mouse_left THEN
    show_hint_line                                           
    PRINT "Nothing special!";                                 
    SOUND 1000, .5                                           
    update_clock_line                                        
    update_clock_line                                        
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET   
    show_hint_line                                           
    RETURN                                                   
END IF
GOTO pik_text_block                                          
pik_found:
g_cf6 = g_cf2 + g_view_center_x - 1                          
g_cf8 = g_cf4 + g_view_center_y - 1                          
g_cfa = g_a1d0(g_cf2, g_cf4)                                 
IF g_cf6 = 125 AND g_cf8 = 994 THEN
    show_hint_line                                           
    PRINT CHR$(34); "GM & Losi Forever"; CHR$(34);           
    SLEEP 2                                                  
    show_hint_line                                           
    COLOR 200                                                
    PRINT "Ahhh....I didn't put that there...";              
    SLEEP 2                                                  
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET   
    RETURN                                                   
END IF
IF g_cf6 = 828 AND g_cf8 = 185 THEN
    show_hint_line                                           
    COLOR 19                                                 
    PRINT CHR$(34); "Wow! A naked lady! Hello miss..."; CHR$(34);   
    SLEEP 3                                                  
    show_hint_line                                           
    COLOR 200                                                
    SOUND 2000, 1                                            
    SOUND 12000, 1                                           
    SOUND 2000, 1                                            
    PRINT CHR$(34); "Don't you DARE talk to her!!!"; CHR$(34);   
    SLEEP 3                                                  
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET   
    RETURN                                                   
END IF
IF g_cfa = 297 OR g_cfa = 298 THEN
    CLOSE #9                                                 
    CLOSE #10                                                
    CLOSE #11                                                
    OPEN "LOOKSNGX.DAT" FOR RANDOM AS #9 LEN = 2             
    OPEN "LOOKSNGY.DAT" FOR RANDOM AS #10 LEN = 2            
    OPEN "LOOKSIGN.DAT" FOR RANDOM AS #11 LEN = 42           
    FOR g_cf2 = 1 TO 200                                      
        GET #9, g_cf2, g_cfc                                                  
        GET #10, g_cf2, g_cfe                                                 
        GET #11, g_cf2, g_d00$                                                
        IF g_cfc = g_cf6 AND g_cfe = g_cf8 THEN                               
            show_hint_line                                                    
            PRINT g_d00$;                                                     
            update_clock_line                                                 
            update_clock_line                                                 
            PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET
            CLOSE #9                                                          
            CLOSE #10                                                         
            CLOSE #11                                                         
            RETURN                                                            
        END IF
    NEXT g_cf2
END IF
IF g_cf6 = 836 AND g_cf8 = 994 THEN                                           
    show_hint_line                                                            
    COLOR 19                                                                  
    PRINT "King Eldor?! I must talk to him!";                                 
    update_clock_line                                                         
    update_clock_line                                                         
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET        
    RETURN                                                                    
END IF
IF g_cf2 = 6 AND g_cf4 = 6 THEN                                               
    show_hint_line                                                            
    COLOR 19                                                                  
    PRINT "Aye! 'Tis me!";                                                    
    update_clock_line                                                         
    update_clock_line                                                         
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET        
    RETURN                                                                    
END IF
CLOSE #2                                                                      
OPEN "LOOK.DAT" FOR RANDOM AS #2 LEN = 42                                     
IF g_cfa > 401 THEN                                                           
    show_hint_line                                                            
    COLOR 19                                                                  
    PRINT "A monstrosity like I've never seen!";                              
    update_clock_line                                                         
    update_clock_line                                                         
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET        
    RETURN                                                                    
END IF
GET #2, g_cfa, g_cb2$                                                         
g_cb2$ = RTRIM$(g_cb2$)                                                       
show_hint_line                                                                
COLOR 19                                                                      
PRINT g_cb2$; " ";                                                            
IF g_cfa = 123 THEN                                                           
    SLEEP 2                                                                   
    show_hint_line                                                            
    COLOR 200                                                                 
    PRINT "Oh, shut up!";                                                     
    SLEEP 2                                                                   
    show_hint_line                                                            
END IF
IF g_cfa = 117 OR g_cfa = 118 OR g_cfa = 119 THEN                             
    anim_phase_key_2ef9                                                       
    PRINT "The time is "; g_clock$; "  ";                                     
END IF
update_clock_line                                                             
update_clock_line                                                             
PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET            
RETURN                                                                        

' ==================== SUBs (52 pcs., stubs) ====================

SUB empty_stub ()                                      ' 0x0362D
END SUB

SUB build_sprite_frames ()                             ' 0x03643
    bsf_c = 0                                          
    FOR bsf_j = g_rate! - 7 TO g_rate! + 8   
        FOR bsf_k = g_timeout! - 7 TO g_timeout! + 8 
            bsf_c = bsf_c + 1                           
            g_marker_buf2(bsf_c) = POINT(bsf_k, bsf_j) 
        NEXT bsf_k                                      
    NEXT bsf_j                                          
    bsf_c = 0                                          
    FOR bsf_j = g_rate! - 7 TO g_rate! + 8   
        FOR bsf_k = g_timeout! - 7 TO g_timeout! + 8 
            bsf_c = bsf_c + 1                           
            IF g_a3a4(bsf_c, g_shot_frame) <> 83 THEN PSET (bsf_k, bsf_j), g_a3a4(bsf_c, g_shot_frame) 
        NEXT bsf_k                                      
    NEXT bsf_j                                          
    SOUND 3000, 0.1                                     
    SOUND 50, 0.1                                       
    update_status_line                                  
    bsf_c = 0                                          
    FOR bsf_j = g_rate! - 7 TO g_rate! + 8   
        FOR bsf_k = g_timeout! - 7 TO g_timeout! + 8 
            bsf_c = bsf_c + 1                           
            PSET (bsf_k, bsf_j), g_marker_buf2(bsf_c)  
        NEXT bsf_k                                      
    NEXT bsf_j                                          
END SUB

SUB prepare_view_bases ()                              ' 0x03830
    g_map_w = g_view_base&                             
    g_map_h = g_view_base2&                            
    LINE (g_wx_c(1)-2, g_wy_c(1)-2)-(g_wx_c(3)+18, g_wy_c(3)+18), 108, B   
    LINE (g_wx_c(1)-3, g_wy_c(1)-3)-(g_wx_c(3)+19, g_wy_c(3)+19), 110, B   
    LINE (g_wx_c(1)-4, g_wy_c(1)-4)-(g_wx_c(3)+20, g_wy_c(3)+20), 112, B   
    LINE (g_wx_c(2)+6, g_wy_c(3)+18)-(g_wx_c(2)+11, g_wy_c(3)+18), 137     
    LINE (g_wx_c(2)+6, g_wy_c(3)+19)-(g_wx_c(2)+11, g_wy_c(3)+19), 137     
    LINE (g_wx_c(2)+6, g_wy_c(3)+20)-(g_wx_c(2)+11, g_wy_c(3)+20), 137     
    LINE (g_wx_c(1)-1, g_wy_c(1)-1)-(g_wx_c(3)+17, g_wy_c(3)+17), 7, BF    
    CLOSE #9                                           
    CLOSE #10                                          
    CLOSE #11                                          
    OPEN "INVX.USE" FOR RANDOM AS #9 LEN = 2           
    OPEN "INVY.USE" FOR RANDOM AS #10 LEN = 2          
    OPEN "INVEN.USE" FOR RANDOM AS #11 LEN = 74        
    FOR g_view_iter_cnt = 1 TO 1000                     
        GET #9, g_view_iter_cnt, g_view_iter_lo         
        GET #10, g_view_iter_cnt, g_view_iter_hi        
        GET #11, g_view_iter_cnt, pv_s$                 
        IF g_map_w = g_view_iter_lo AND g_map_h = g_view_iter_hi THEN 
            SOUND 1000, .5                              
            GOTO pv_found                               
        END IF
    NEXT g_view_iter_cnt                                
    CLOSE #9                                           
    CLOSE #10                                          
    CLOSE #11                                          
    BEEP                                               
    LOCATE 25, 1                                       
    PRINT "WHERE'S THE BLASTED BOX???"                 
    SLEEP 3                                            
    END                                                
pv_found:
    CLOSE #9                                           
    CLOSE #10                                          
    CLOSE #11                                          
    FOR pv_j = 1 TO 3                                  
        FOR pv_i = 1 TO 3                              
            g_invbox$(pv_i, pv_j) = "FAKE"             
        NEXT pv_i, pv_j                                
    FOR pv_k = 1 TO 65 STEP 8                          
        pv_t$ = MID$(pv_s$, pv_k, 8)                   
pv_trim:
        IF RIGHT$(pv_t$, 1) = "*" THEN                 
            pv_t$ = LEFT$(pv_t$, LEN(pv_t$) - 1)       
            GOTO pv_trim                               
        END IF
        pv_t$ = pv_t$ + ".ITM"                         
        GOSUB copy_3x3_block                           
    NEXT pv_k                                          
    CLOSE #12                                          
    FOR pv_j = 1 TO 3                                  
        FOR pv_i = 1 TO 3                              
            IF g_invbox$(pv_i, pv_j) = "GREY.ITM" THEN 
                LINE (g_wx_c(pv_i), g_wy_c(pv_j))-(g_wx_c(pv_i)+15, g_wy_c(pv_j)+15), 7, BF 
            ELSE                                       
                OPEN g_invbox$(pv_i, pv_j) FOR RANDOM AS #12 LEN = 2 
                FOR pv_m = 1 TO 130                    
                    GET #12, pv_m, g_sprite(pv_m, 1)   
                NEXT pv_m                              
                CLOSE #12                              
                PUT (g_wx_c(pv_i), g_wy_c(pv_j)), g_sprite(1, 1), PSET 
            END IF
        NEXT pv_i, pv_j                                
    EXIT SUB                                           
copy_3x3_block:
    FOR pv_j = 1 TO 3                                  
        FOR pv_i = 1 TO 3                              
            IF g_invbox$(pv_i, pv_j) = "FAKE" THEN     
                g_invbox$(pv_i, pv_j) = pv_t$          
                RETURN                                 
            END IF
        NEXT pv_i, pv_j                                
    BEEP                                               
    PRINT "WHERE'S THE DURN FAKE SPACE???"             
    END                                                
END SUB

SUB anim_step_key_2efe ()                              ' 0x03E8B
    RESTORE anim_data                                  
    FOR i = 1 TO g_anim_aux                            
        READ s$                                        
    NEXT i                                             
    s$ = "SCREEN" + s$ + ".PLT"                     
    DEF SEG = VARSEG(g_pal_buf(0))                     
     BLOAD s$, VARPTR(g_pal_buf(0))                     
    g_c2e = 0                                          
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(g_c2e)                         
        OUT &H3C9, PEEK(g_c2e + 1)                     
        OUT &H3C9, PEEK(g_c2e + 2)                     
        g_c2e = g_c2e + 3                              
    NEXT j                                             
    DEF SEG                                            
END SUB

SUB redraw_status_window ()                            ' 0x03F89
    IF g_redraw_selector = 0 THEN EXIT SUB             
    FOR i = 1 TO g_redraw_selector                     
        clear_window_clock                             
    NEXT i                                             
END SUB                                                

SUB update_status_line ()                              ' 0x03FCC
    t! = TIMER                                         
usl_wait:
    IF TIMER < 5.0! THEN EXIT SUB                      
    IF TIMER < t! + 0.01! THEN GOTO usl_wait           
END SUB                                                

SUB update_clock_line ()                               ' 0x04032
    t! = TIMER                                         
ucl_wait:
    IF TIMER >= t! + 0.2! OR TIMER < 5.0! THEN EXIT SUB   
    GOTO ucl_wait                                      
END SUB                                                

SUB title_logo ()                                      ' 0x04098 (BLOAD "TITL.PLT"/"TITL.BLD")
    DEF SEG = VARSEG(g_pal_buf(0))                     
    BLOAD "TITL.PLT", VARPTR(g_pal_buf(0))             
    idx = 0                                            
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
    DEF SEG = &HA000                                   
    BLOAD "TITL.BLD", 0                                
    DEF SEG                                            
END SUB                                                

SUB match_cmd_string ()                                ' 0x04166
    IF g_pal_name$ = "DARK" OR g_pal_name$ = "RED" THEN EXIT SUB  
    DEF SEG = VARSEG(g_pal_buf(0))                     
    idx = 0                                            
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx) * g_rate!                 
        OUT &H3C9, PEEK(idx + 1) * g_rate!             
        OUT &H3C9, PEEK(idx + 2) * g_rate!             
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
END SUB                                                

SUB init_ui_table ()                                   ' 0x04240
    g_dlg_resp$ = "N"                                 
    g_dialog_flag_b = 0                               
    FOR g_ui_a = 1 TO 4                               
    FOR g_ui_b = 1 TO 4                               
    IF g_buf_a$(g_ui_a, g_ui_b) = g_item_name$ THEN   
        g_dlg_resp$ = "Y"                             
        g_dialog_flag_b = g_dialog_flag_b + 1         
        g_ui_a_sv = g_ui_a                            
        g_ui_b_sv = g_ui_b                            
    END IF
    NEXT g_ui_b                                       
    NEXT g_ui_a                                       
    g_ui_a = g_ui_a_sv                                
    g_ui_b = g_ui_b_sv                                
END SUB                                               

SUB scan_map_cells ()                                  ' 0x042CB
    FOR g_map_h = 1 TO 11                             
    FOR g_map_w = 1 TO 11                             
    IF g_map_w = 6 AND g_map_h = 6 THEN GOTO smc_skip 
    PUT (g_cell_x(g_map_w), g_cell_y(g_map_h)), g_tile(1, g_map(g_map_w, g_map_h)), PSET 
    smc_skip:
    NEXT g_map_w                                      
    NEXT g_map_h                                      
END SUB                                               

SUB anim_phase_key_2ef9 ()                             ' 0x0436C
    RESTORE anim_ph_a                                  
    FOR i = 1 TO g_anim_aux                            
        READ s1$, s2$                                  
    NEXT i                                             
    RESTORE anim_ph_b                                  
    FOR i = 1 TO g_anim_phase + 1                      
        READ s3$                                       
    NEXT i                                             
    g_clock$ = s1$ + ":" + s3$ + " " + s2$ + " "      
END SUB                                                

SUB update_view_sizes ()                               ' 0x0441D
    IF g_init_flag_a = 1 THEN g_init_cnt_a = g_init_cnt_a + 1   
    IF g_init_flag_a = 2 THEN g_init_cnt_a = g_init_cnt_a - 1   
    IF g_init_cnt_a > 27 THEN g_init_cnt_a = 27: g_init_flag_a = 2   
    IF g_init_cnt_a < 1 THEN g_init_cnt_a = 1: g_init_flag_a = 1   
    PALETTE 3, g_wintbl_a&(g_init_cnt_a)              
    IF g_init_flag_b = 1 THEN g_init_cnt_b = g_init_cnt_b + 1   
    IF g_init_flag_b = 2 THEN g_init_cnt_b = g_init_cnt_b - 1   
    IF g_init_cnt_b > 23 THEN g_init_cnt_b = 23: g_init_flag_b = 2   
    IF g_init_cnt_b < 1 THEN g_init_cnt_b = 1: g_init_flag_b = 1   
    PALETTE 2, g_wintbl_b&(g_init_cnt_b)              
END SUB                                                

SUB shift_text_block_fwd ()                            ' 0x044DD
    CLOSE #2                                           
    tmp$ = "DAVE" + RIGHT$(STR$(g_gm_face), 1)      
    OPEN tmp$ FOR RANDOM AS #2 LEN = 2              
    FOR i = 1 TO 1710                                  
        GET #2, i, g_pic_buf(i)                        
    NEXT i                                             
    CLOSE #2                                           
    g_work_buf_3d2 = 17                                
    PUT (238, g_work_buf_3d2 + 1), g_pic_buf(1), PSET 
END SUB                                                


SUB page_a ()                                          ' 0x04591
    GOSUB show_hint_line_a                             
    COLOR 50                                           
    PRINT "GMASTER: "                                  
    COLOR 138                                          
    PRINT "STR"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_gm_attack),LEN(STR$(g_gm_attack))-1);" "   
    COLOR 138                                          
    PRINT "INT"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_gm_int),LEN(STR$(g_gm_int))-1);" "   
    COLOR 138                                          
    PRINT "AC+"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_gm_ac),LEN(STR$(g_gm_ac))-1);" "   
    COLOR 138                                          
    PRINT "HPT"                                        
    COLOR 79                                           
    IF g_gm_hp < 40 THEN COLOR 128                  
    IF g_gm_hp < 15 THEN COLOR 160                  
    PRINT RIGHT$(STR$(g_gm_hp),LEN(STR$(g_gm_hp))-1);" "   
    COLOR 138                                          
    PRINT "MNA"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_gm_mana),LEN(STR$(g_gm_mana))-1)   
    COLOR 138                                          
    EXIT SUB                                           
show_hint_line_a:
    LOCATE 25, 1                                       
    PRINT STRING$(39, " ")                             
    LOCATE 25, 1                                       
    COLOR 138                                          
    RETURN                                             
END SUB                                                


SUB blink_delay ()                                     ' 0x047B4
    ON INT(RND(1) * 2 + 1) GOTO bd_a, bd_b            
bd_a:
    IF g_gm_hp < 25 THEN                           
        SOUND 2000, 1                                 
        SOUND 12000, 1                                
        SOUND 2000, 1                                 
        bd_rnd = INT(RND(1) * 3 + 1)                  
        show_hint_line                                
        COLOR 19                                      
        IF bd_rnd = 1 THEN PRINT "Oh, Losi, it hurts!"  
        IF bd_rnd = 2 THEN PRINT "Losi! I'm dyin'!"     
        IF bd_rnd = 3 THEN PRINT "Oh the pain! The pain!" 
        EXIT SUB                                      
    END IF
    EXIT SUB                                          
bd_b:
    IF g_losi_hp < 25 THEN                           
        SOUND 2000, 1                                 
        SOUND 12000, 1                                
        SOUND 2000, 1                                 
        bd_rnd = INT(RND(1) * 3 + 1)                  
        show_hint_line                                
        COLOR 200                                     
        IF bd_rnd = 1 THEN PRINT "Oh, Guildmaster! Help me!"   
        IF bd_rnd = 2 THEN PRINT "Guildmaster, I'm near death!" 
        IF bd_rnd = 3 THEN PRINT "I'm bleeding bad, Guildmaster!" 
        EXIT SUB                                      
    END IF
END SUB                                               

SUB draw_cells_batch ()                                ' 0x0493D
    g_monsters_frozen = 0                                    
    FOR dcb_i = 1 TO g_batch_size                     
        IF g_mon_x(dcb_i) = 0 AND g_mon_y(dcb_i) = 0 THEN GOTO dcb_next  
        dcb_r& = g_mon_x(dcb_i)                        
        dcb_c& = g_mon_y(dcb_i)                        
        dcb_x = g_mon_x(dcb_i) - g_view_center_x + 1   
        dcb_y = g_mon_y(dcb_i) - g_view_center_y + 1   
        dcb_off& = (dcb_c& - 1) * 1024 + dcb_r&        
        GET #5, dcb_off&, dcb_val                      
        PUT #1, dcb_off&, dcb_val                      
        IF g_player_dead = 1 THEN GOTO dcb_next           
        IF g_mon_x(dcb_i) > g_view_center_x - 1 AND g_mon_x(dcb_i) < g_view_center_x + 11 AND g_mon_y(dcb_i) > g_view_center_y - 1 AND g_mon_y(dcb_i) < g_view_center_y + 11 THEN  
            g_map(dcb_x, dcb_y) = dcb_val              
            FOR dcb_j = 1 TO 12                        
                dcb_freq = INT(RND(1) * 2000) + 1000   
                dcb_px = g_cell_x(dcb_x) + INT(RND(1) * 15 + 1)  
                dcb_py = g_cell_y(dcb_y) + INT(RND(1) * 15 + 1)  
                dcb_col = INT(RND(1) * 256)            
                PSET (dcb_px, dcb_py), dcb_col         
                SOUND dcb_freq, 0.6                    
            NEXT dcb_j                                 
            PUT (g_cell_x(dcb_x), g_cell_y(dcb_y)), g_tile(1, dcb_val), PSET  
        END IF                                         
dcb_next:
    NEXT dcb_i                                         
    g_monsters_active = 0                                 
    g_flee_timer = 0                                  
    FOR dcb_i = 1 TO 7                                 
        g_mon_kind(dcb_i) = 0                          
        g_mon_x(dcb_i) = 0                             
        g_mon_y(dcb_i) = 0                             
        g_mon_hp(dcb_i) = 0                            
        g_mon_dmg(dcb_i) = 0                           
    NEXT dcb_i                                         
    g_batch_size = 0                                  
    show_hint_line                                     
    IF g_player_dead = 0 THEN                             
        COLOR 200                                      
        PRINT "Monsters have fled, Guildmaster!"       
        g_hint_counter = 0                              
    END IF
    SLEEP 1                                            
    show_hint_line                                     
    IF g_gm_face <> 8 THEN GOTO dcb_skip1             
    g_gm_face = 1                                     
    CLOSE #2                                           
    shift_text_block_fwd                               
dcb_skip1:
    IF g_losi_face <> 8 THEN EXIT SUB                   
    g_losi_face = 1                                     
    CLOSE #2                                           
    shift_text_block_back                              
END SUB                                                

SUB shift_text_block_back ()                           ' 0x04CFD
    CLOSE #2                                           
    tmp$ = "LOSI" + RIGHT$(STR$(g_losi_face), 1)      
    OPEN tmp$ FOR RANDOM AS #2 LEN = 2              
    FOR i = 1 TO 1710                                  
        GET #2, i, g_pic_buf(i)                        
    NEXT i                                             
    CLOSE #2                                           
    g_work_buf_3d2 = 102                               
    PUT (238, g_work_buf_3d2 + 1), g_pic_buf(1), PSET 
END SUB                                                


SUB draw_map_view ()                                   ' 0x04DB1
    g_const_401 = 401                                  
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    PUT #1, g_view_stride&, g_window_state             
    IF g_view_center_x - 1 < g_view_cell_x AND g_view_center_x + 11 > g_view_cell_x AND g_view_center_y - 1 < g_view_cell_y AND g_view_center_y + 11 > g_view_cell_y THEN  
        g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
        g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
        g_map(g_view_cell_src_x, g_view_cell_src_y) = g_window_state  
    END IF
    IF g_map_view_mode = 1 THEN GOTO dmv_skip_gosubs      
    IF g_view_cell_x < g_marker_frame_x AND g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_54f3  
    IF g_view_cell_x > g_marker_frame_x AND g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_5482  
    IF g_view_cell_x < g_marker_frame_x AND g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_5411  
    IF g_view_cell_x > g_marker_frame_x AND g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_5564  
    IF g_view_cell_x < g_marker_frame_x THEN GOSUB dmv_gosub_526d  
    IF g_view_cell_x > g_marker_frame_x THEN GOSUB dmv_gosub_52d6  
    IF g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_53a8  
    IF g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_533f  
dmv_skip_gosubs:
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    GET #1, g_view_stride&, g_window_state             
    FOR dmv_i = 1 TO 130                               
        g_tile(dmv_i, g_const_401) = g_move_tiles(dmv_i, g_move_step_tile)  
    NEXT dmv_i                                         
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR dmv_j = 3 TO 130                               
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(dmv_j, g_const_401)))  
        g_strip_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(dmv_j, g_const_401)) + 1)  
    NEXT dmv_j                                         
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_window_state))        
    FOR dmv_j = 3 TO 130                               
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_b(g_win_copy_index) = PEEK(VARPTR(g_tile(dmv_j, g_window_state)))  
        g_strip_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(dmv_j, g_window_state)) + 1)  
    NEXT dmv_j                                         
    DEF SEG                                            
    FOR dmv_j = 1 TO 256                               
        IF g_strip_a(dmv_j) = 83 THEN g_strip_a(dmv_j) = g_strip_b(dmv_j)  
    NEXT dmv_j                                         
    dmv_j = 2                                          
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR g_win_copy_index = 1 TO 255 STEP 2             
        dmv_j = dmv_j + 1                              
        POKE VARPTR(g_tile(dmv_j, g_const_401)), g_strip_a(g_win_copy_index)  
        POKE VARPTR(g_tile(dmv_j, g_const_401)) + 1, g_strip_a(g_win_copy_index + 1)  
    NEXT g_win_copy_index                              
    DEF SEG                                            
    IF g_view_center_x - 1 < g_view_cell_x AND g_view_center_x + 11 > g_view_cell_x AND g_view_center_y - 1 < g_view_cell_y AND g_view_center_y + 11 > g_view_cell_y THEN  
        g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
        g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
        g_map(g_view_cell_src_x, g_view_cell_src_y) = g_const_401  
        PUT #1, g_view_stride&, g_const_401            
    END IF
    EXIT SUB                                           
dmv_gosub_526d:
    g_view_cell_x = g_view_cell_x + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    g_tile_rot_ep = g_tile_rot_ep + 1              
    IF g_tile_rot_ep > 4 THEN g_tile_rot_ep = 1    
    g_move_step_tile = g_tile_rot_ep               
    RETURN                                             
dmv_gosub_52d6:
    g_view_cell_x = g_view_cell_x - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    g_tile_cnt_bf0 = g_tile_cnt_bf0 + 1            
    IF g_tile_cnt_bf0 > 8 THEN g_tile_cnt_bf0 = 5  
    g_move_step_tile = g_tile_cnt_bf0              
    RETURN                                             
dmv_gosub_533f:
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_y = g_view_cell_y + 1   
    g_tile_rot_sm = g_tile_rot_sm + 1              
    IF g_tile_rot_sm > 16 THEN g_tile_rot_sm = 13  
    g_move_step_tile = g_tile_rot_sm               
    RETURN                                             
dmv_gosub_53a8:
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_y = g_view_cell_y - 1   
    g_tile_rot_sp = g_tile_rot_sp + 1              
    IF g_tile_rot_sp > 12 THEN g_tile_rot_sp = 9   
    g_move_step_tile = g_tile_rot_sp               
    RETURN                                             
dmv_gosub_5411:
    g_view_cell_x = g_view_cell_x + 1                  
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    g_view_cell_y = g_view_cell_y + 1              
    g_tile_rot_sm = g_tile_rot_sm + 1              
    IF g_tile_rot_sm > 16 THEN g_tile_rot_sm = 13  
    g_move_step_tile = g_tile_rot_sm               
    RETURN                                             
dmv_gosub_5482:
    g_view_cell_x = g_view_cell_x - 1                  
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    g_view_cell_y = g_view_cell_y + 1              
    g_tile_rot_sm = g_tile_rot_sm + 1              
    IF g_tile_rot_sm > 16 THEN g_tile_rot_sm = 13  
    g_move_step_tile = g_tile_rot_sm               
    RETURN                                             
dmv_gosub_54f3:
    g_view_cell_x = g_view_cell_x + 1                  
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    g_view_cell_y = g_view_cell_y - 1              
    g_tile_rot_sp = g_tile_rot_sp + 1              
    IF g_tile_rot_sp > 12 THEN g_tile_rot_sp = 9   
    g_move_step_tile = g_tile_rot_sp               
    RETURN                                             
dmv_gosub_5564:
    g_view_cell_x = g_view_cell_x - 1                  
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    g_view_cell_y = g_view_cell_y - 1              
    g_tile_rot_sp = g_tile_rot_sp + 1              
    IF g_tile_rot_sp > 12 THEN g_tile_rot_sp = 9   
    g_move_step_tile = g_tile_rot_sp               
    RETURN                                             
END SUB


SUB page_b ()                                          ' 0x055E0
    GOSUB show_hint_line_b                             
    COLOR 50                                           
    PRINT "LOSI: "                                      
    COLOR 138                                          
    PRINT "STR"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_losi_attack),LEN(STR$(g_losi_attack))-1);" "   
    COLOR 138                                          
    PRINT "INT"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_losi_int),LEN(STR$(g_losi_int))-1);" "   
    COLOR 138                                          
    PRINT "AC+"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_losi_ac),LEN(STR$(g_losi_ac))-1);" "   
    COLOR 138                                          
    PRINT "HPT"                                        
    COLOR 79                                           
    IF g_losi_hp < 40 THEN COLOR 128                  
    IF g_losi_hp < 15 THEN COLOR 160                  
    PRINT RIGHT$(STR$(g_losi_hp),LEN(STR$(g_losi_hp))-1);" "   
    COLOR 138                                          
    PRINT "MNA"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(g_losi_mana),LEN(STR$(g_losi_mana))-1)   
    COLOR 138                                          
    EXIT SUB                                           
show_hint_line_b:
    LOCATE 25, 1                                       
    PRINT STRING$(39, " ")                             
    LOCATE 25, 1                                       
    COLOR 138                                          
    RETURN                                             
END SUB

SUB show_hint_line ()                                  ' 0x05803
    LOCATE 25, 1                                       
    PRINT STRING$(39, " ")                             
    LOCATE 25, 1                                       
    COLOR 138                                          
END SUB

SUB set_vga_palette ()                                 ' 0x05853
    DEF SEG = VARSEG(g_pal_buf(0))                     
    BLOAD "SCREENMG.PLT", VARPTR(g_pal_buf(0))         
    idx = 0                                            
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
END SUB

SUB repaint_panels ()                                  ' 0x05909
    GET (1, 1)-(16, 16), g_mon1(1, 1)                  
    GET (1, 1)-(16, 16), g_mon2(1, 1)                  
    GET (1, 1)-(16, 16), g_mon3(1, 1)                  
    GET (1, 1)-(16, 16), g_mon4(1, 1)                  
    GET (1, 1)-(16, 16), g_mon5(1, 1)                  
    GET (1, 1)-(16, 16), g_mon6(1, 1)                  
    GET (1, 1)-(16, 16), g_mon7(1, 1)                  
    GET (1, 1)-(16, 16), g_mon8(1, 1)                  
    GET (1, 1)-(16, 16), g_mon9(1, 1)                  
    RESTORE rp_data                                    
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon1(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon2(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon3(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon4(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon5(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon6(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon7(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon8(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, g_mon9(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
END SUB

SUB dialog_frame (d, c, b, a)                          ' 0x05EB7
    read_crt_pair g_d04, g_d06                         
    g_d08 = g_d04                                      
    IF g_d08 = 0 THEN                                  
        d = d - 8                                      
        c = c - 8                                      
        b = b - 8                                      
        a = a - 8                                      
    ELSEIF g_d08 = 1 OR g_d08 = 7 OR g_d08 = 13 THEN   
        c = c * 2                                      
        a = a * 2                                      
df_lbl:
    ELSEIF g_d08 = 2 OR g_d08 = 3 OR g_d08 = 4 OR g_d08 = 8 OR g_d08 = 9 OR g_d08 = 10 OR g_d08 = 11 OR g_d08 = 12 THEN   
        GOTO df_next                                   
    END IF
df_next:
    g_d0a = 7: g_d0c = 0: draw_text_block g_d0a, g_d0c, c, a   
    g_d0e = 8: g_d10 = 0: draw_text_block g_d0e, g_d10, d, b   
END SUB

SUB draw_text_block (a, b, c, d)                       ' 0x05FA3
    IF g_d22 = 0 THEN                                  
        DEF SEG = 0                                    
        g_d24& = 256& * PEEK(&HCF) + PEEK(&HCE)        
        g_d28& = 256& * PEEK(&HCD) + PEEK(&HCC)        
        DEF SEG = g_d24&                               
        IF (g_d24& = 0 AND g_d28& = 0) OR PEEK(g_d28&) = &HCF THEN   
            g_d2c = 0                                  
            g_d22 = -1                                 
            DEF SEG                                    
        END IF
    END IF
dtb_check_state:
    IF g_d2c = 0 AND g_d22 = -1 THEN                   
        EXIT SUB                                       
    END IF
    g_d12 = a                                          
    g_d14 = b                                          
    g_d16 = c                                          
    g_d18 = d                                          
    g_d2e = &H33                                       
    CALL INTERRUPT(g_d2e, g_d12, g_d12)
    a = g_d12                                          
    b = g_d14                                          
    c = g_d16                                          
    d = g_d18                                          
    IF g_d22 <> 0 THEN                                 
        EXIT SUB                                       
    END IF
    IF a AND NOT g_d22 THEN                            
        g_d2c = -1                                     
        DEF SEG                                        
    END IF
dtb_set_state:
    g_d22 = -1                                         
END SUB                                                

SUB text_block_mode2 ()                                ' 0x0612C
    a = 2: b = 0: c = 0: d = 0: draw_text_block a, b, c, d   
END SUB

SUB text_block_mode0 ()                                ' 0x0616B
    a = 0: b = 0: c = 0: draw_text_block d, a, b, c   
    IF d = 0 THEN                                      
        BEEP                                           
        PRINT "Mouse driver not installed!"            
        SLEEP 5                                        
        END                                            
    END IF
END SUB

SUB text_block_mode3 (d, c, b, a)                      ' 0x061C5
    g_d30 = 3                                          
    draw_text_block g_d30, g_d32, c, d                 
    read_crt_pair g_d34, g_d36                          
    g_d38 = g_d34                                       
    IF g_d38 = 0 THEN                                   
        d = d/8 + 1                                     
        c = c/8 + 1                                     
    ELSEIF g_d38 = 1 OR g_d38 = 7 OR g_d38 = 13 THEN   
        c = c/2                                         
tb3_lbl:
    ELSEIF g_d38 = 2 OR g_d38 = 3 OR g_d38 = 4 OR g_d38 = 8 OR g_d38 = 9 OR g_d38 = 10 OR g_d38 = 11 OR g_d38 = 12 THEN  
        GOTO tb3_next                                   
    END IF
tb3_next:
    IF g_d32 AND 1 THEN                                 
        b = -1                                          
    ELSE                                                
        b = 0                                           
    END IF
    IF g_d32 AND 2 THEN                                 
        a = -1                                          
    ELSE                                                
        a = 0                                           
    END IF
END SUB

SUB text_block_mode1 ()                                ' 0x062D4
    a = 1: b = 0: c = 0: d = 0: draw_text_block a, b, c, d   
END SUB

SUB fullscreen_panel ()                                ' 0x06313
    FOR fs_i = 1 TO 5                                  
        fs_rnd = INT(RND(1) * 7) + 1                   
        IF g_mon_kind(fs_rnd) = 0 THEN GOTO rw_next
        GOTO rw_in                                     
rw_next:
    NEXT fs_i                                          
    EXIT SUB                                           
rw_in:
    IF g_mon_x(fs_rnd) > g_view_center_x - 1 AND g_mon_x(fs_rnd) < g_view_center_x + 11 AND g_mon_y(fs_rnd) > g_view_center_y - 1 AND g_mon_y(fs_rnd) < g_view_center_y + 11 THEN   
        rw_x = g_mon_x(fs_rnd) - g_view_center_x + 1   
        rw_y = g_mon_y(fs_rnd) - g_view_center_y + 1   
        GOSUB redraw_window_handler                    
        EXIT SUB                                       
    END IF
    EXIT SUB                                           
redraw_window_handler:
    clear_window_clock                                 
    rw_mx& = g_mon_x(fs_rnd)                           
    rw_my& = g_mon_y(fs_rnd)                           
    rw_vx = rw_x                                       
    rw_vy = rw_y                                       
    ON INT(RND(1) * 4 + 1) GOTO rw_dir_assign, rw_retry, rw_retry, rw_retry   
rw_retry:
    ON INT(RND(1) * 4 + 1) GOTO rw_c1, rw_c2, rw_c3, rw_c4   
rw_c1:
    IF g_mon_x(fs_rnd) < g_view_target_x THEN          
        rw_dir = 1                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c2:
    IF g_mon_x(fs_rnd) > g_view_target_x THEN          
        rw_dir = 2                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c3:
    IF g_mon_y(fs_rnd) > g_view_target_y THEN          
        rw_dir = 3                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c4:
    IF g_mon_y(fs_rnd) < g_view_target_y THEN          
        rw_dir = 4                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_dir_assign:
    rw_dir = INT(RND(1) * 4 + 1)                       
rw_dir_done:
    ON rw_dir GOSUB rw_dir_1, rw_dir_2, rw_dir_3, rw_dir_4   
    IF rw_resp$ = "YES" THEN GOTO rw_copy
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_dir_assign
    RETURN                                             
rw_copy:
    FOR rw_i = 1 TO 130                                
        IF rw_kind = 1 THEN g_tile(rw_i, rw_tile) = g_mon1(rw_i, rw_delta)
        IF rw_kind = 2 THEN g_tile(rw_i, rw_tile) = g_mon2(rw_i, rw_delta)
        IF rw_kind = 3 THEN g_tile(rw_i, rw_tile) = g_mon3(rw_i, rw_delta)
        IF rw_kind = 4 THEN g_tile(rw_i, rw_tile) = g_mon4(rw_i, rw_delta)
        IF rw_kind = 5 THEN g_tile(rw_i, rw_tile) = g_mon5(rw_i, rw_delta)
        IF rw_kind = 6 THEN g_tile(rw_i, rw_tile) = g_mon6(rw_i, rw_delta)
        IF rw_kind = 7 THEN g_tile(rw_i, rw_tile) = g_mon7(rw_i, rw_delta)
        IF rw_kind = 8 THEN g_tile(rw_i, rw_tile) = g_mon8(rw_i, rw_delta)
        IF rw_kind = 9 THEN g_tile(rw_i, rw_tile) = g_mon9(rw_i, rw_delta)
    NEXT rw_i                                          
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, rw_tile))               
    FOR rw_i = 3 TO 130                                
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(rw_i, rw_tile)))       
        g_strip_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(rw_i, rw_tile)) + 1)   
    NEXT rw_i                                          
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, rw_tile2))              
    FOR rw_i = 3 TO 130                                
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_b(g_win_copy_index) = PEEK(VARPTR(g_tile(rw_i, rw_tile2)))      
        g_strip_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(rw_i, rw_tile2)) + 1)  
    NEXT rw_i                                          
    DEF SEG                                            
    FOR rw_i = 1 TO 256                                
        IF g_strip_a(rw_i) = 83 THEN g_strip_a(rw_i) = g_strip_b(rw_i)
    NEXT rw_i                                          
    rw_i = 2                                           
    DEF SEG = VARSEG(g_tile(1, rw_tile))               
    FOR g_win_copy_index = 1 TO 255 STEP 2             
        rw_i = rw_i + 1                                
        POKE VARPTR(g_tile(rw_i, rw_tile)), g_strip_a(g_win_copy_index)        
        POKE VARPTR(g_tile(rw_i, rw_tile)) + 1, g_strip_a(g_win_copy_index + 1)   
    NEXT g_win_copy_index                              
    DEF SEG                                            
    clear_window_clock                                 
    rw_cx& = g_mon_x(fs_rnd)                           
    rw_cy& = g_mon_y(fs_rnd)                           
    rw_off1& = (rw_my& - 1) * 1024 + rw_mx&            
    rw_off2& = (rw_cy& - 1) * 1024 + rw_cx&            
    GET #5, rw_off1&, rw_buf                           
    PUT #1, rw_off1&, rw_buf                           
    PUT #1, rw_off2&, rw_tile                          
    g_map(rw_vx, rw_vy) = rw_buf                       
    g_map(rw_fx!, rw_fy!) = rw_tile                    
    PUT (g_cell_x(rw_x), g_cell_y(rw_y)), g_tile(1, rw_buf), PSET   
    PUT (g_cell_x(rw_fx!), g_cell_y(rw_fy!)), g_tile(1, rw_tile), PSET   
    IF rw_kind <> 9 THEN                               
        SOUND 90, 0.2                                  
        SOUND 11904, 0.1                               
        SOUND 50, 0.1                                  
    END IF
rw_dir_2_skip:
    IF g_monsters_frozen = 1 THEN RETURN
    ON INT(RND(1) * 2 + 1) GOTO rw_hit_a, rw_hit_b     
rw_hit_a:
    RESTORE rw_data                                    
    FOR rw_i = 1 TO 8                                  
        READ rw_rx, rw_ry                              
        rw_tx = rw_rx + rw_fx!                         
        rw_ty = rw_ry + rw_fy!                         
        IF rw_tx = 6 AND rw_ty = 6 THEN GOTO rw_dir_3_hit
    NEXT rw_i                                          
    RETURN                                             
rw_hit_b:
    RESTORE rw_data                                    
    rw_bx = g_view_cell_x - g_view_center_x + 1        
    rw_by = g_view_cell_y - g_view_center_y + 1        
    FOR rw_i = 1 TO 8                                  
        READ rw_rx, rw_ry                              
        rw_tx = rw_rx + rw_fx!                         
        rw_ty = rw_ry + rw_fy!                         
        IF rw_tx = rw_bx AND rw_ty = rw_by THEN GOTO rw_dir_4_hit   
    NEXT rw_i                                          
    RETURN                                             
rw_dir_3_hit:
    PALETTE 0, &H3F                                    
    SOUND INT(RND(1) * 100 + 40), 0.2                  
    PALETTE 0, 0                                       
    rw_snd = 7                                         
    rw_rad = 150                                       
    FOR rw_i = 1 TO 6                                  
        rw_rad = rw_rad + 2                            
        CIRCLE (g_cell_x(6) + 8, g_cell_y(6) + 8), rw_i, rw_rad   
        CIRCLE (g_cell_x(6) + 9, g_cell_y(6) + 8), rw_i, rw_rad   
        CIRCLE (g_cell_x(6) + 8, g_cell_y(6) + 9), rw_i, rw_rad   
        CIRCLE (g_cell_x(6) + 7, g_cell_y(6) + 8), rw_i, rw_rad   
        SOUND INT(RND(1) * (100 * rw_snd) + 40), 0.2  
        rw_snd = rw_snd - 1                            
        SOUND 12000, 0.2                               
    NEXT rw_i                                          
    rw_tmp = INT(RND(1) * g_mon_dmg(fs_rnd) + 1)       
    rw_tmp = rw_tmp - g_gm_ac                       
    IF rw_tmp <= 0 THEN rw_tmp = INT(RND(1) * 5 + 1)   
    g_gm_hp = g_gm_hp - rw_tmp                   
    page_a                                             
    IF g_gm_hp >= 40 THEN GOTO rw_put6              
    IF g_gm_hp < 40 THEN g_gm_face = 3             
    IF g_gm_hp < 25 THEN g_gm_face = 4             
    IF g_gm_hp < 15 THEN g_gm_face = 5             
    IF g_gm_hp <= 0 THEN g_gm_face = 6             
    CLOSE 2                                            
    shift_text_block_fwd                               
    IF g_gm_hp <= 0 THEN SLEEP 2: g_player_dead = 1    
rw_put6:
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
    rw_tile = 0                                        
    FOR rw_py = 89 TO 104                              
        FOR rw_px = 89 TO 104                          
            rw_tile = rw_tile + 1                      
            IF g_tilemap(rw_tile, g_tileset) = 83 THEN g_marker_buf(rw_tile) = POINT(rw_px, rw_py) ELSE g_marker_buf(rw_tile) = g_tilemap(rw_tile, g_tileset)   
        NEXT rw_px                                     
    NEXT rw_py                                         
    rw_tile = 0                                        
    FOR rw_py = 89 TO 104                              
        FOR rw_px = 89 TO 104                          
            rw_tile = rw_tile + 1                      
            IF g_tilemap(rw_tile, g_tileset) = 83 THEN PSET (rw_px, rw_py), g_marker_buf(rw_tile) ELSE PSET (rw_px, rw_py), g_tilemap(rw_tile, g_tileset)   
        NEXT rw_px                                     
    NEXT rw_py                                         
    RETURN                                             
rw_dir_4_hit:
    PALETTE 0, &H3F                                    
    SOUND INT(RND(1) * 100 + 40), 0.2                  
    PALETTE 0, 0                                       
    rw_snd = 7                                         
    rw_rad = 150                                       
    FOR rw_i = 1 TO 6                                  
        rw_rad = rw_rad + 2                            
        CIRCLE (g_cell_x(rw_tx) + 8, g_cell_y(rw_ty) + 8), rw_i, rw_rad   
        CIRCLE (g_cell_x(rw_tx) + 9, g_cell_y(rw_ty) + 8), rw_i, rw_rad   
        CIRCLE (g_cell_x(rw_tx) + 8, g_cell_y(rw_ty) + 9), rw_i, rw_rad   
        CIRCLE (g_cell_x(rw_tx) + 7, g_cell_y(rw_ty) + 8), rw_i, rw_rad   
        SOUND INT(RND(1) * (100 * rw_snd) + 40), 0.2  
        rw_snd = rw_snd - 1                            
        SOUND 12000, 0.2                               
    NEXT rw_i                                          
    rw_tmp = INT(RND(1) * g_mon_dmg(fs_rnd) + 1)       
    rw_tmp = rw_tmp - g_losi_ac                       
    IF rw_tmp <= 0 THEN
        rw_tmp = INT(RND(1) * 5 + 1)                   
    END IF                                             
    g_losi_hp = g_losi_hp - rw_tmp                   
    page_b                                             
    IF g_losi_hp >= 40 THEN GOTO rw_put               
    IF g_losi_hp < 40 THEN g_losi_face = 3             
    IF g_losi_hp < 25 THEN g_losi_face = 4             
    IF g_losi_hp < 15 THEN g_losi_face = 5             
    IF g_losi_hp <= 0 THEN g_losi_face = 6             
    CLOSE 2                                            
    shift_text_block_back                              
    IF g_losi_hp <= 0 THEN SLEEP 2: g_player_dead = 1    
rw_put:
    PUT (g_cell_x(rw_tx), g_cell_y(rw_ty)), g_tile(1, g_map(rw_tx, rw_ty)), PSET   
    RETURN                                             
rw_dir_1:
    IF rw_x = 11 THEN rw_resp$ = "NO": RETURN          
    rw_resp$ = "NO"                                    
    rw_dirstr$ = "E"                                   
    rw_tile = g_map(rw_x, rw_y)                        
    IF (g_mon_x(fs_rnd) + 1 = g_view_target_x) AND (g_mon_y(fs_rnd) = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x + 1, rw_y)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(g_walk_cells$, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(g_naga_cells$, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        g_mon_x(fs_rnd) = g_mon_x(fs_rnd) + 1          
        rw_fx! = rw_x + 1                              
        rw_fy! = rw_y                                  
        IF rw_tile = 411 OR rw_tile = 421 OR rw_tile = 431 OR rw_tile = 441 OR rw_tile = 451 OR rw_tile = 461 OR rw_tile = 471 OR rw_tile = 481 OR rw_tile = 491 THEN   
            rw_tile = rw_tile + 1                      
            rw_delta = 2                               
            RETURN                                     
        END IF
        IF rw_tile = 412 OR rw_tile = 422 OR rw_tile = 432 OR rw_tile = 442 OR rw_tile = 452 OR rw_tile = 462 OR rw_tile = 472 OR rw_tile = 482 OR rw_tile = 492 THEN   
            rw_tile = rw_tile - 1                      
            rw_delta = 1                               
            RETURN                                     
        END IF
        rw_tile_base = fs_rnd * 10 + 400               
        rw_rnd4 = INT(RND(1) * 2 + 1)                  
        rw_tile = rw_tile_base + rw_rnd4               
        rw_delta = rw_rnd4                             
    END IF
    RETURN                                             
rw_dir_2:
    IF rw_x = 1 THEN rw_resp$ = "NO": RETURN           
    rw_resp$ = "NO"                                    
    rw_dirstr$ = "W"                                   
    rw_tile = g_map(rw_x, rw_y)                        
    IF (g_mon_x(fs_rnd) - 1 = g_view_target_x) AND (g_mon_y(fs_rnd) = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x - 1, rw_y)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(g_walk_cells$, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(g_naga_cells$, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        g_mon_x(fs_rnd) = g_mon_x(fs_rnd) - 1          
        rw_fx! = rw_x - 1                              
        rw_fy! = rw_y                                  
        IF rw_tile = 413 OR rw_tile = 423 OR rw_tile = 433 OR rw_tile = 443 OR rw_tile = 453 OR rw_tile = 463 OR rw_tile = 473 OR rw_tile = 483 OR rw_tile = 493 THEN   
            rw_tile = rw_tile + 1                      
            rw_delta = 4                               
            RETURN                                     
        END IF
        IF rw_tile = 414 OR rw_tile = 424 OR rw_tile = 434 OR rw_tile = 444 OR rw_tile = 454 OR rw_tile = 464 OR rw_tile = 474 OR rw_tile = 484 OR rw_tile = 494 THEN   
            rw_tile = rw_tile - 1                      
            rw_delta = 3                               
            RETURN                                     
        END IF
        rw_tile_base = fs_rnd * 10 + 400               
        rw_rnd4 = INT(RND(1) * 2 + 1)                  
        rw_tile = rw_tile_base + rw_rnd4 + 2           
        rw_delta = rw_rnd4 + 2                         
    END IF
    RETURN                                             
rw_dir_3:
    IF rw_y = 1 THEN rw_resp$ = "NO": RETURN           
    rw_resp$ = "NO"                                    
    rw_dirstr$ = "N"                                   
    rw_tile = g_map(rw_x, rw_y)                        
    IF (g_mon_x(fs_rnd) = g_view_target_x) AND (g_mon_y(fs_rnd) - 1 = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x, rw_y - 1)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(g_walk_cells$, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(g_naga_cells$, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        g_mon_y(fs_rnd) = g_mon_y(fs_rnd) - 1          
        rw_fx! = rw_x                                  
        rw_fy! = rw_y - 1                              
        IF rw_tile = 415 OR rw_tile = 425 OR rw_tile = 435 OR rw_tile = 445 OR rw_tile = 455 OR rw_tile = 465 OR rw_tile = 475 OR rw_tile = 485 OR rw_tile = 495 THEN   
            rw_tile = rw_tile + 1                      
            rw_delta = 6                               
            RETURN                                     
        END IF
        IF rw_tile = 416 OR rw_tile = 426 OR rw_tile = 436 OR rw_tile = 446 OR rw_tile = 456 OR rw_tile = 466 OR rw_tile = 476 OR rw_tile = 486 OR rw_tile = 496 THEN   
            rw_tile = rw_tile - 1                      
            rw_delta = 5                               
            RETURN                                     
        END IF
        rw_tile_base = fs_rnd * 10 + 400               
        rw_rnd4 = INT(RND(1) * 2 + 1)                  
        rw_tile = rw_tile_base + rw_rnd4 + 4           
        rw_delta = rw_rnd4 + 4                         
    END IF
    RETURN                                             
rw_dir_4:
    IF rw_y = 11 THEN rw_resp$ = "NO": RETURN          
    rw_resp$ = "NO"                                    
    rw_dirstr$ = "S"                                   
    rw_tile = g_map(rw_x, rw_y)                        
    IF (g_mon_x(fs_rnd) = g_view_target_x) AND (g_mon_y(fs_rnd) + 1 = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x, rw_y + 1)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(g_walk_cells$, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(g_naga_cells$, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        g_mon_y(fs_rnd) = g_mon_y(fs_rnd) + 1          
        rw_fx! = rw_x                                  
        rw_fy! = rw_y + 1                              
        IF rw_tile = 417 OR rw_tile = 427 OR rw_tile = 437 OR rw_tile = 447 OR rw_tile = 457 OR rw_tile = 467 OR rw_tile = 477 OR rw_tile = 487 OR rw_tile = 497 THEN   
            rw_tile = rw_tile + 1                      
            rw_delta = 8                               
            RETURN                                     
        END IF
        IF rw_tile = 418 OR rw_tile = 428 OR rw_tile = 438 OR rw_tile = 448 OR rw_tile = 458 OR rw_tile = 468 OR rw_tile = 478 OR rw_tile = 488 OR rw_tile = 498 THEN   
            rw_tile = rw_tile - 1                      
            rw_delta = 7                               
            RETURN                                     
        END IF
        rw_tile_base = fs_rnd * 10 + 400               
        rw_rnd4 = INT(RND(1) * 2 + 1)                  
        rw_tile = rw_tile_base + rw_rnd4 + 6           
        rw_delta = rw_rnd4 + 6                         
    END IF
    RETURN                                             
 END SUB 


SUB clear_window_clock ()                              ' 0x07DB3
    GET (g_crt_src_lo2, g_crt_src_lo)-(g_crt_src_lo2 + 13, g_crt_src_lo + 13), g_sprite_buf(1)   
    ON g_cursor_shape GOSUB s2h_1, s2h_2, s2h_3, s2h_4, s2h_5, s2h_6, s2h_7, s2h_8, s2h_9, s2h_10   
    g_cursor_blink = g_cursor_blink + 1                        
    IF g_cursor_blink > 32000 THEN g_cursor_blink = 1          
    IF g_cursor_blink / 2 = INT(g_cursor_blink / 2) THEN GOTO cwc_put   
cwc_wait:
    t! = TIMER                                         
    IF TIMER >= t! + 0.01! OR TIMER < 5.0! THEN GOTO cwc_put   
    GOTO cwc_wait                                      
cwc_put:
    PUT (g_crt_src_lo2, g_crt_src_lo), g_sprite_buf(1), PSET   
    EXIT SUB                                             
    EXIT SUB                                               
screen2_handler:
s2h_1:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+4, g_crt_src_lo+8)-(g_crt_src_lo2+12, g_crt_src_lo+8), s2h_c   
LINE (g_crt_src_lo2+4, g_crt_src_lo+7)-(g_crt_src_lo2+12, g_crt_src_lo+7), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+4)-(g_crt_src_lo2+12, g_crt_src_lo+8), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+3)-(g_crt_src_lo2+12, g_crt_src_lo+7), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+12)-(g_crt_src_lo2+12, g_crt_src_lo+8), s2h_c  
LINE (g_crt_src_lo2+8, g_crt_src_lo+11)-(g_crt_src_lo2+12, g_crt_src_lo+7), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_2:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+4, g_crt_src_lo+8)-(g_crt_src_lo2+12, g_crt_src_lo+8), s2h_c   
LINE (g_crt_src_lo2+4, g_crt_src_lo+7)-(g_crt_src_lo2+12, g_crt_src_lo+7), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+4)-(g_crt_src_lo2+4, g_crt_src_lo+8), s2h_c    
LINE (g_crt_src_lo2+8, g_crt_src_lo+3)-(g_crt_src_lo2+4, g_crt_src_lo+7), s2h_c    
LINE (g_crt_src_lo2+8, g_crt_src_lo+11)-(g_crt_src_lo2+4, g_crt_src_lo+7), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+12)-(g_crt_src_lo2+4, g_crt_src_lo+8), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_3:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+8, g_crt_src_lo+4)-(g_crt_src_lo2+8, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+7, g_crt_src_lo+4)-(g_crt_src_lo2+7, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+4, g_crt_src_lo+8)-(g_crt_src_lo2+8, g_crt_src_lo+4), s2h_c    
LINE (g_crt_src_lo2+3, g_crt_src_lo+8)-(g_crt_src_lo2+7, g_crt_src_lo+4), s2h_c    
LINE (g_crt_src_lo2+11, g_crt_src_lo+8)-(g_crt_src_lo2+7, g_crt_src_lo+4), s2h_c   
LINE (g_crt_src_lo2+12, g_crt_src_lo+8)-(g_crt_src_lo2+8, g_crt_src_lo+4), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_4:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+8, g_crt_src_lo+4)-(g_crt_src_lo2+8, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+7, g_crt_src_lo+4)-(g_crt_src_lo2+7, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+4, g_crt_src_lo+8)-(g_crt_src_lo2+8, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+3, g_crt_src_lo+8)-(g_crt_src_lo2+7, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+11, g_crt_src_lo+8)-(g_crt_src_lo2+7, g_crt_src_lo+12), s2h_c  
LINE (g_crt_src_lo2+12, g_crt_src_lo+8)-(g_crt_src_lo2+8, g_crt_src_lo+12), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_5:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+4, g_crt_src_lo+4)-(g_crt_src_lo2+12, g_crt_src_lo+12), s2h_c  
LINE (g_crt_src_lo2+4, g_crt_src_lo+4)-(g_crt_src_lo2+4, g_crt_src_lo+8), s2h_c    
LINE (g_crt_src_lo2+4, g_crt_src_lo+4)-(g_crt_src_lo2+8, g_crt_src_lo+4), s2h_c    
NEXT s2h_i                                                  
RETURN                                                      
s2h_6:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+12, g_crt_src_lo+4)-(g_crt_src_lo2+4, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+4)-(g_crt_src_lo2+12, g_crt_src_lo+4), s2h_c    
LINE (g_crt_src_lo2+12, g_crt_src_lo+4)-(g_crt_src_lo2+12, g_crt_src_lo+8), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_7:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+4, g_crt_src_lo+12)-(g_crt_src_lo2+12, g_crt_src_lo+4), s2h_c   
LINE (g_crt_src_lo2+4, g_crt_src_lo+8)-(g_crt_src_lo2+4, g_crt_src_lo+12), s2h_c    
LINE (g_crt_src_lo2+4, g_crt_src_lo+12)-(g_crt_src_lo2+8, g_crt_src_lo+12), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_8:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+4, g_crt_src_lo+4)-(g_crt_src_lo2+12, g_crt_src_lo+12), s2h_c   
LINE (g_crt_src_lo2+8, g_crt_src_lo+12)-(g_crt_src_lo2+12, g_crt_src_lo+12), s2h_c  
LINE (g_crt_src_lo2+12, g_crt_src_lo+8)-(g_crt_src_lo2+12, g_crt_src_lo+12), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_9:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (g_crt_src_lo2+6, g_crt_src_lo+6)-(g_crt_src_lo2+10, g_crt_src_lo+10), s2h_c   
LINE (g_crt_src_lo2+10, g_crt_src_lo+6)-(g_crt_src_lo2+6, g_crt_src_lo+10), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_10:
FOR s2h_i = 1 TO 12                                         
s2h_c = INT(RND(1) * 255)                                      
FOR s2h_j = 1 TO 3                                          
CIRCLE (g_crt_src_lo2+8, g_crt_src_lo+8), s2h_j, s2h_c      
NEXT s2h_j                                                  
NEXT s2h_i                                                  
RETURN                                                      
END SUB                                                     

SUB get_desc_a58_elem0_alt ()                          ' 0x088CB
    DEF SEG = VARSEG(g_pal_buf(0))                     
    BLOAD "SCREENU3.PLT", VARPTR(g_pal_buf(0))         
    idx = 0                                            
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
    EXIT SUB                                           
END SUB                                                

SUB set_graph_mode ()                                  ' 0x08986
    CLS                                                
    SCREEN 13                                          
    FOR sgm_y = 0 TO 176 STEP 16                       
        FOR sgm_x = 0 TO 304 STEP 16                   
            sgm_v = INT(RND(1) * 3 + 1)                   
            IF sgm_v = 1 THEN PUT (sgm_x, sgm_y), g_tiles_3(1, 0), PSET   
            IF sgm_v = 2 THEN PUT (sgm_x, sgm_y), g_tiles_3(1, 1), PSET   
            IF sgm_v = 3 THEN PUT (sgm_x, sgm_y), g_tiles_3(1, 2), PSET   
        NEXT sgm_x                                     
    NEXT sgm_y                                         
    LINE (8,8)-(185,185), 116, B                       
    LINE (7,7)-(186,186), 114, B                       
    LINE (6,6)-(187,187), 112, B                       
    LINE (5,5)-(188,188), 110, B                       
    LINE (4,4)-(189,189), 108, B                       
    LINE (3,3)-(190,190), 110, B                       
    LINE (2,2)-(191,191), 112, B                       
    LINE (1,1)-(192,191), 114, B                       
    LINE (0,0)-(193,191), 115, B                       
    LINE (8,8)-(213,185), 116, B                       
    LINE (7,7)-(214,186), 114, B                       
    LINE (6,6)-(215,187), 112, B                       
    LINE (5,5)-(216,188), 110, B                       
    LINE (4,4)-(217,189), 108, B                       
    LINE (3,3)-(218,190), 110, B                       
    LINE (2,2)-(219,191), 112, B                       
    LINE (1,1)-(220,191), 114, B                       
    LINE (0,0)-(221,191), 115, B                       
    LINE (8,8)-(311,185), 116, B                       
    LINE (7,7)-(312,186), 114, B                       
    LINE (6,6)-(313,187), 112, B                       
    LINE (5,5)-(314,188), 110, B                       
    LINE (4,4)-(315,189), 108, B                       
    LINE (3,3)-(316,190), 110, B                       
    LINE (2,2)-(317,191), 112, B                       
    LINE (1,1)-(318,191), 114, B                       
    LINE (0,0)-(319,191), 115, B                       
    CLOSE #2                                           
    g_work_buf_3d2 = 102                               
    LINE (237, g_work_buf_3d2)-(294, g_work_buf_3d2 + 62), 111, B   
    LINE (236, g_work_buf_3d2 - 1)-(295, g_work_buf_3d2 + 63), 109, B   
    LINE (235, g_work_buf_3d2 - 2)-(296, g_work_buf_3d2 + 64), 111, B   
    shift_text_block_back                              
    CLOSE #2                                           
    g_work_buf_3d2 = 17                                
    LINE (237, g_work_buf_3d2)-(294, g_work_buf_3d2 + 62), 111, B   
    LINE (236, g_work_buf_3d2 - 1)-(295, g_work_buf_3d2 + 63), 109, B   
    LINE (235, g_work_buf_3d2 - 2)-(296, g_work_buf_3d2 + 64), 111, B   
    shift_text_block_fwd                               
    scan_map_cells                                     
    IF g_map_view_mode = 1 THEN                            
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, 9), PSET   
    ELSE                                               
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
    END IF
    cnt = 0                                            
    FOR y2 = 89 TO 104                                 
        FOR x2 = 89 TO 104                             
            cnt = cnt + 1                              
            IF g_tilemap(cnt, g_tileset) <> 83 THEN PSET (x2, y2), g_tilemap(cnt, g_tileset)   
        NEXT x2                                        
    NEXT y2                                            
    FOR i = 1 TO 5 STEP 2                              
        PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_screen_tiles(1, i), PSET   
    NEXT i                                             
    FOR i = 6 TO 14 STEP 2                             
        PUT (g_cell_scr_x(i), g_cell_scr_y(i)), g_screen_tiles(1, i), PSET   
    NEXT i                                             
    SCREEN 13                                          
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
END SUB                                                

SUB count_cell_types ()                                ' 0x090BF
    cnt = 0                                            
    FOR y = 1 TO 11                                    
        FOR x = 1 TO 11                                
            v = g_map(x, y)                            
            IF v = &HAB OR v = &HAC OR v = &HAD THEN cnt = cnt + 1   
            IF v = &HE4 OR v = &HE5 OR v = &HE6 THEN cnt = cnt + 1   
            IF v = &HEE OR v = &HEF OR v = &HF0 THEN cnt = cnt + 1   
            IF v > &HC9 AND v < &HD1 THEN cnt = cnt + 1   
            IF v = &H100 OR v = &H101 OR v = &H102 THEN cnt = cnt + 1   
            IF v = &H72 OR v = &H73 OR v = &H74 THEN cnt = cnt + 1   
        NEXT x                                         
    NEXT y                                             
    IF cnt > 0 AND g_pal_name$ <> "RED" THEN           
    g_pal_name$ = "RED"                                
    DEF SEG = VARSEG(g_pal_buf(0))                     
    BLOAD "SCREENRD.PLT", VARPTR(g_pal_buf(0))         
    idx = 0                                            
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
    END IF
    IF cnt = 0 AND g_pal_name$ <> "DARK" THEN          
    g_pal_name$ = "DARK"                               
    DEF SEG = VARSEG(g_pal_buf(0))                     
    BLOAD "SCREENDK.PLT", VARPTR(g_pal_buf(0))         
    idx = 0                                            
    DEF SEG = VARSEG(g_pal_buf(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
    END IF
END SUB                                                

SUB parse_option_tokens ()                             ' 0x0931F
    g_parse_flag = 0                                   
    pt_r$ = ""                                         
    FOR pt_a = 1 TO 3                                  
        FOR pt_c = 1 TO 3                              
            pt_t$ = g_invbox$(pt_c, pt_a)              
pt_loop:
            IF RIGHT$(pt_t$, 4) = ".ITM" THEN          
                pt_t$ = LEFT$(pt_t$, LEN(pt_t$) - 4)   
            END IF
            IF LEN(pt_t$) < 8 THEN                     
                pt_t$ = pt_t$ + "*"                    
                GOTO pt_loop                           
            END IF
            pt_r$ = pt_r$ + pt_t$                      
        NEXT pt_c                                      
    NEXT pt_a                                          
    OPEN "INVEN.USE" FOR RANDOM AS #11 LEN = 74        
    PUT #11, g_view_iter_cnt, pt_r$                    
    CLOSE #11                                          
END SUB                                                

SUB read_crt_pair (a, b)                               ' 0x09417
    DIM rcp_z1, rcp_z2, rcp_z3, rcp_z4, rcp_z5, rcp_z6, rcp_z7
    ax% = &HF00                                        
    CALL INTERRUPT(&H10, ax%, ax%)                     
    b = (ax% AND &HFF00) \ 256                         
    a = ax% AND &HFF                                   
    rcp_k% = a                                         
    IF rcp_k% = 3 THEN                                 
        a = 0                                          
    ELSEIF rcp_k% = 4 THEN                             
        a = 1                                          
    ELSEIF rcp_k% = 6 THEN                             
        a = 2                                          
    ELSEIF rcp_k% = &HD THEN                           
        a = 7                                          
    ELSEIF rcp_k% = &HE THEN                           
        a = 8                                          
    ELSEIF rcp_k% = &HF THEN                           
        a = &HA                                        
    ELSEIF rcp_k% = &H10 THEN                          
        a = 9                                          
    ELSEIF rcp_k% = &H11 THEN                          
        a = &HB                                        
    ELSEIF rcp_k% = &H12 THEN                          
        a = &HC                                        
    ELSEIF rcp_k% = &H13 THEN                          
        a = &HD                                        
    ELSE                                               
        a = 3                                          
    END IF
END SUB                                                

SUB poll_device ()                                     ' 0x09510
    ON LOCAL ERROR RESUME NEXT                         
    FOR poll_cnt = 12 TO 0 STEP -1                     
        SCREEN poll_cnt                                
        IF ERR = 0 THEN EXIT SUB                       
    NEXT poll_cnt                                      
END SUB                                                

SUB recalc_view_on_scroll ()                           ' 0x0955B
    g_map(g_view_cell_src_x, g_view_cell_src_y) = g_window_state  
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    PUT #1, g_view_stride&, g_window_state             
    g_step_b = 0                                       
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10  
        g_step_a = 0                                   
        g_step_b = g_step_b + 1                        
        FOR g_view_base& = g_view_center_x TO g_view_center_x + 10  
            g_step_a = g_step_a + 1                    
            g_screen_off& = (g_view_base2& - 1) * 1024 + g_view_base&  
            GET #1, g_screen_off&, g_map(g_step_a, g_step_b)  
        NEXT g_view_base&                              
    NEXT g_view_base2&                                 
    IF g_reg_0bca = 1 THEN g_reg_0bca = 0             
    IF g_look_flag_bba = 1 THEN                        
        g_view_cell_x = g_view_target_x + 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF g_look_flag_bba = 2 THEN                        
        g_view_cell_x = g_view_target_x - 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF g_look_flag_bba = 3 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y - 1            
    END IF
    IF g_look_flag_bba = 4 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y + 1            
    END IF
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
    g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    GET #1, g_view_stride&, g_window_state             
    FOR rvs_i = 1 TO 130                               
        g_tile(rvs_i, g_const_401) = g_move_tiles(rvs_i, g_move_step_tile)  
    NEXT rvs_i                                         
    g_const_401 = 401                                  
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR rvs_j = 3 TO 130                               
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(rvs_j, g_const_401)))  
        g_strip_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(rvs_j, g_const_401)) + 1)  
    NEXT rvs_j                                         
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_window_state))        
    FOR rvs_j = 3 TO 130                               
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(rvs_j, g_window_state)))  
        g_strip_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(rvs_j, g_window_state)) + 1)  
    NEXT rvs_j                                         
    DEF SEG                                            
    FOR rvs_j = 1 TO 256                               
        IF g_strip_a(rvs_j) = 83 THEN g_strip_a(rvs_j) = g_strip_b(rvs_j)  
    NEXT rvs_j                                         
    rvs_j = 2                                          
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR g_win_copy_index = 1 TO 255 STEP 2             
        rvs_j = rvs_j + 1                              
        POKE VARPTR(g_tile(rvs_j, g_const_401)), g_strip_a(g_win_copy_index)  
        POKE VARPTR(g_tile(rvs_j, g_const_401)) + 1, g_strip_a(g_win_copy_index + 1)  
    NEXT g_win_copy_index                              
    DEF SEG                                            
    g_map(g_view_cell_src_x, g_view_cell_src_y) = g_const_401  
    g_reg_0c1e = g_const_401                           
    PUT #1, g_view_stride&, g_reg_0c1e                 
    IF g_player_dead = 0 THEN                             
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET  
    END IF
    IF g_view_target_y > 768 AND g_pal_name$ = "NORM" THEN  
        count_cell_types                               
    END IF
    IF g_view_target_y <= 768 AND g_pal_name$ <> "NORM" THEN  
        g_pal_name$ = "NORM"                           
        anim_step_key_2efe                             
    END IF
    IF g_view_target_y > 768 AND g_pal_name$ <> "NORM" THEN  
        count_cell_types                               
    END IF
    IF g_player_dead = 0 THEN                             
        scan_map_cells                                 
    END IF
    IF g_player_dead = 1 THEN GOTO rvs_sound              
    rvs_j = 0                                          
    FOR rvs_y = 89 TO 104                              
        FOR rvs_x = 89 TO 104                          
            rvs_j = rvs_j + 1                          
            IF g_tilemap(rvs_j, g_tileset) <> 83 THEN PSET (rvs_x, rvs_y), g_tilemap(rvs_j, g_tileset)  
        NEXT rvs_x                                     
    NEXT rvs_y                                         
rvs_sound:
    SOUND 200, 0.7                                     
    SOUND 12000, 0.5                                   
    SOUND 150, 0.5                                     
    update_clock_line                                  
    update_clock_line                                  
END SUB                                                

SUB pause_and_menu ()                                  ' 0x09B6D
    SOUND 2984, 1                                      
    pm_x = g_view_center_x                             
    pm_y = g_view_center_y                             
    LOCATE 1, 1                                        
    INPUT "TELE (XYOU,YYOU,1-1014)"; pm_x2, pm_y2      
    g_look_flag_bba = 4                                
    IF pm_x2 < 1 THEN                                  
        BEEP                                           
        g_view_center_x = pm_x                         
        g_view_center_y = pm_y                         
        set_graph_mode                                 
        EXIT SUB                                       
    END IF
    IF pm_x2 > 1014 THEN                               
        BEEP                                           
        g_view_center_x = pm_x                         
        g_view_center_y = pm_y                         
        set_graph_mode                                 
        EXIT SUB                                       
    END IF
    IF pm_y2 < 1 THEN                                  
        BEEP                                           
        g_view_center_x = pm_x                         
        g_view_center_y = pm_y                         
        set_graph_mode                                 
        EXIT SUB                                       
    END IF
    IF pm_y2 > 1014 THEN                               
        BEEP                                           
        g_view_center_x = pm_x                         
        g_view_center_y = pm_y                         
        set_graph_mode                                 
        EXIT SUB                                       
    END IF
    g_view_center_x = pm_x2 - 5                        
    g_view_center_y = pm_y2 - 5                        
    g_view_target_x = g_view_center_x + 5              
    g_view_target_y = g_view_center_y + 5              
    g_reg_0bca = 1                                     
    g_map(g_view_cell_src_x, g_view_cell_src_y) = g_window_state  
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    PUT #1, g_view_stride&, g_window_state             
    g_step_b = 0                                       
    FOR g_view_base2& = g_view_center_y TO g_view_center_y + 10  
        g_step_a = 0                                   
        g_step_b = g_step_b + 1                        
        FOR g_view_base& = g_view_center_x TO g_view_center_x + 10  
            g_step_a = g_step_a + 1                    
            g_screen_off& = (g_view_base2& - 1) * 1024 + g_view_base&  
            GET #1, g_screen_off&, g_map(g_step_a, g_step_b)  
        NEXT g_view_base&                              
    NEXT g_view_base2&                                 
    IF g_reg_0bca = 1 THEN g_reg_0bca = 0             
    IF g_look_flag_bba = 1 THEN                        
        g_view_cell_x = g_view_target_x + 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF g_look_flag_bba = 2 THEN                        
        g_view_cell_x = g_view_target_x - 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF g_look_flag_bba = 3 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y - 1            
    END IF
    IF g_look_flag_bba = 4 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y + 1            
    END IF
    g_view_cell_base& = g_view_cell_x                  
    g_view_row_base& = g_view_cell_y                   
    g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
    g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
    g_view_stride& = (g_view_row_base& - 1) * 1024 + g_view_cell_base&  
    GET #1, g_view_stride&, g_window_state             
    FOR pm_i = 1 TO 130                                
        g_tile(pm_i, g_const_401) = g_move_tiles(pm_i, g_move_step_tile)  
    NEXT pm_i                                          
    g_const_401 = 401                                  
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR pm_j = 3 TO 130                                
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_a(g_win_copy_index) = PEEK(VARPTR(g_tile(pm_j, g_const_401)))  
        g_strip_a(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(pm_j, g_const_401)) + 1)  
    NEXT pm_j                                          
    g_win_copy_index = -1                              
    DEF SEG = VARSEG(g_tile(1, g_window_state))        
    FOR pm_j = 3 TO 130                                
        g_win_copy_index = g_win_copy_index + 2        
        g_strip_b(g_win_copy_index) = PEEK(VARPTR(g_tile(pm_j, g_window_state)))  
        g_strip_b(g_win_copy_index + 1) = PEEK(VARPTR(g_tile(pm_j, g_window_state)) + 1)  
    NEXT pm_j                                          
    DEF SEG                                            
    FOR pm_j = 1 TO 256                                
        IF g_strip_a(pm_j) = 83 THEN g_strip_a(pm_j) = g_strip_b(pm_j)  
    NEXT pm_j                                          
    pm_j = 2                                           
    DEF SEG = VARSEG(g_tile(1, g_const_401))           
    FOR g_win_copy_index = 1 TO 255 STEP 2             
        pm_j = pm_j + 1                                
        POKE VARPTR(g_tile(pm_j, g_const_401)), g_strip_a(g_win_copy_index)  
        POKE VARPTR(g_tile(pm_j, g_const_401)) + 1, g_strip_a(g_win_copy_index + 1)  
    NEXT g_win_copy_index                              
    DEF SEG                                            
    g_map(g_view_cell_src_x, g_view_cell_src_y) = g_const_401  
    g_reg_0c1e = g_const_401                           
    PUT #1, g_view_stride&, g_reg_0c1e                 
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET  
    scan_map_cells                                     
    pm_j = 0                                           
    FOR pm_py = 89 TO 104                              
        FOR pm_px = 89 TO 104                          
            pm_j = pm_j + 1                            
            IF g_tilemap(pm_j, g_tileset) <> 83 THEN PSET (pm_px, pm_py), g_tilemap(pm_j, g_tileset)  
        NEXT pm_px                                     
    NEXT pm_py                                         
    set_graph_mode                                     
END SUB                                                

TYPE hitdoor_rec
    hd_x AS INTEGER
    hd_y AS INTEGER
    hd_cx AS INTEGER
    hd_cy AS INTEGER
    hd_l AS INTEGER
END TYPE

SUB switch_view_mode ()                                ' 0x0A1FC
    DIM hd AS hitdoor_rec
    g_view_toggle_bbc = 1                              
    g_reg_0bca = 0                                     
    IF g_player_dead = 1 THEN                             
        hd.hd_x = g_view_target_x                      
        hd.hd_y = g_view_target_y                      
        hd.hd_cx = 836                                 
        hd.hd_cy = 995                                 
        hd.hd_l = 4                                    
        GOTO svm_compare                               
    ELSE
        IF g_map(6, 6) = &H6D OR g_map(6, 6) = &H70 OR g_map(6, 6) = &H94 OR g_map(6, 6) = &H96 THEN GOTO svm_open  
        IF g_map(6, 6) = &H182 OR g_map(6, 6) = &H15D OR g_map(6, 6) = &H18D OR g_map(6, 6) = &H18F THEN GOTO svm_open  
        IF g_map(6, 6) = &H6E OR g_map(6, 6) = &H78 OR g_map(6, 6) = &HF6 OR g_map(6, 6) = &H154 THEN GOTO svm_open  
        IF g_map(6, 6) = &H161 THEN GOTO svm_open      
        EXIT SUB                                       
    END IF
svm_open:
    CLOSE #7                                           
    OPEN "HITDOOR.DAT" FOR RANDOM AS #7 LEN = 10       
    FOR idx = 1 TO 999                                 
        GET #7, idx, hd                                
        IF hd.hd_x = 0 THEN                            
            CLOSE #7                                   
            EXIT SUB                                   
        END IF
svm_compare:
        IF g_view_target_x = hd.hd_x AND g_view_target_y = hd.hd_y THEN  
            g_reg_0bca = 1                             
            g_view_target_x = hd.hd_cx                 
            g_view_target_y = hd.hd_cy                 
            g_look_flag_bba = hd.hd_l                  
            g_view_center_x = g_view_target_x - 5      
            g_view_center_y = g_view_target_y - 5      
            g_view_toggle_bbc = 2                      
            EXIT SUB                                   
        END IF
    NEXT idx                                           
END SUB                                                

SUB anim_tick ()                                       ' 0x0A406
g_anim_phase = g_anim_phase + 1                    
g_frame_counter& = g_frame_counter& + 1            
IF g_anim_phase > 59 THEN                          
g_anim_phase = 0                               
g_anim_aux = g_anim_aux + 1                    
GOSUB anim_wrap                                
END IF
IF g_pal_name$ <> "NORM" THEN GOTO at_skip       
anim_step_key_2efe                                 
at_skip:
EXIT SUB                                           
anim_wrap:
IF g_anim_aux > 24 THEN                            
g_anim_aux = 1                                 
g_frame_counter& = 1                           
END IF
RETURN                                             
END SUB                                                

SUB handle_key_2eff ()                                 ' 0x0A487
DIM s$
RESTORE hk2eff_data                                    
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a1fe(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a22c(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a25a(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a288(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a2b6(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a2e4(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a312(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, g_a340(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
EXIT SUB                                               
END SUB                                                

SUB fatal_exit ()                                      ' 0x0A84C
    g_step_guard = g_step_guard + 1                    
    IF g_step_guard > 32000 THEN                       
        g_step_guard = 1                               
    END IF
    IF g_step_guard / g_reg_0bc4 = INT(g_step_guard / g_reg_0bc4) THEN GOSUB 2790  
    IF g_step_guard / g_reg_0bc4 = INT(g_step_guard / g_reg_0bc4) THEN GOSUB 2883  
    EXIT SUB                                           
game_step:
    text_block_mode1                                   
2790 g_game_state = g_game_state + 1                   
    IF g_game_state > 7 THEN                           
        g_game_state = 1                               
    END IF
    gs_flag = 0                                        
    update_view_sizes                                  
    FOR gs_j = 1 TO 11                                 
    FOR gs_i = 1 TO 11                                 
    gs_val = g_map(gs_i, gs_j)                         
    IF gs_val = 67 OR gs_val = 68 OR gs_val = 69 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 66), PSET  
    END IF
    IF gs_val = 70 OR gs_val = 71 OR gs_val = 72 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 69), PSET  
    END IF
    IF gs_val = 61 OR gs_val = 62 OR gs_val = 63 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 60), PSET  
    END IF
    IF gs_val = 64 OR gs_val = 65 OR gs_val = 66 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 63), PSET  
    END IF
    IF gs_val = 81 OR gs_val = 82 OR gs_val = 83 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 80), PSET  
    END IF
    IF gs_val = 84 OR gs_val = 85 OR gs_val = 86 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 83), PSET  
    END IF
    IF gs_val = 87 OR gs_val = 88 OR gs_val = 89 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 86), PSET  
    END IF
    IF gs_val = 90 OR gs_val = 91 OR gs_val = 92 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1) * 3 + 1) + 89), PSET  
    END IF
    IF gs_val = 41 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a1fe(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 42 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a22c(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 43 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a25a(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 44 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a288(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 52 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a2b6(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 51 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a2e4(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 54 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a312(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 53 THEN                                
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_a340(1, g_game_state), PSET  
        gs_flag = 1                                    
    END IF
    IF gs_val = 202 AND g_game_state = 1 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 202), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 2 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 203), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 3 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 204), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 4 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 205), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 5 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 206), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 6 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 207), PSET  
    END IF
    IF gs_val = 202 AND g_game_state = 7 THEN          
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 208), PSET  
    END IF
    IF gs_val = 341 OR gs_val = 342 THEN               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*2+1)+340), PSET  
        GOSUB 2900                                     
    END IF
    IF gs_val = 391 OR gs_val = 392 THEN               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*2+1)+390), PSET  
        GOSUB 2900                                     
    END IF
    IF gs_val = 357 OR gs_val = 358 THEN               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*2+1)+356), PSET  
        GOSUB 2910                                     
    END IF
    IF gs_val = 359 OR gs_val = 360 THEN               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*2+1)+358), PSET  
        GOSUB 2910                                     
    END IF
    IF gs_val = 317 OR gs_val = 337 THEN               
        ON INT(RND(1)*2+1) GOSUB gs317_blk, gs337_blk  
    END IF
    IF g_step_guard / 7 <> INT(g_step_guard / 7) THEN GOTO gs_next_cell  
    IF gs_val = 118 THEN                               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 119), PSET  
        SOUND 100, 1                                   
        g_map(gs_i, gs_j) = 119                        
        GOTO gs_next_cell                              
    END IF
    IF gs_val = 119 THEN                               
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 118), PSET  
        g_map(gs_i, gs_j) = 118                        
        SOUND 44, 0.8                                  
    END IF
gs_next_cell:
    NEXT gs_i                                          
    NEXT gs_j                                          
    IF gs_flag = 1 THEN                                
        GOSUB 46123                                    
    END IF
    RETURN                                             
2883 gs_flag = 0                                       
    gs_cnt = 0                                         
    FOR gs_j = 1 TO 11                                 
    FOR gs_i = 1 TO 11                                 
    gs_val = g_map(gs_i, gs_j)                         
    IF gs_val = 171 OR gs_val = 172 OR gs_val = 173 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*3+1)+170), PSET  
        gs_flag = 1                                    
        gs_cnt = gs_cnt + 1                            
    END IF
    IF gs_val > 201 AND gs_val < 209 THEN              
        gs_cnt = gs_cnt + 1                            
    END IF
    IF gs_val = 228 OR gs_val = 229 OR gs_val = 230 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*3+1)+227), PSET  
        gs_cnt = gs_cnt + 1                            
    END IF
    IF gs_val = 238 OR gs_val = 239 OR gs_val = 240 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*3+1)+237), PSET  
        gs_cnt = gs_cnt + 1                            
    END IF
    IF gs_val = 256 OR gs_val = 257 OR gs_val = 258 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*3+1)+255), PSET  
        gs_flag = 2                                    
        gs_cnt = gs_cnt + 1                            
    END IF
    IF gs_val = 114 OR gs_val = 115 OR gs_val = 116 THEN  
        PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, INT(RND(1)*3+1)+113), PSET  
        gs_flag = 2                                    
        gs_cnt = gs_cnt + 1                            
    END IF
    NEXT gs_i                                          
    NEXT gs_j                                          
    IF gs_flag <> 0 THEN                               
        ON gs_flag GOSUB gs_snd_a, gs_snd_b            
    END IF
    IF gs_cnt > 0 AND g_pal_name$ <> "RED" AND g_view_target_y > 768 THEN  
        g_pal_name$ = "RED"                            
        DEF SEG = VARSEG(g_pal_buf(0))                 
        BLOAD "SCREENRD.PLT", VARPTR(g_pal_buf(0))     
        gs_idx = 0                                     
        DEF SEG = VARSEG(g_pal_buf(0))                 
        FOR gs_k = 0 TO 255                            
            OUT &H3C8, gs_k                            
            OUT &H3C9, PEEK(gs_idx)                    
            OUT &H3C9, PEEK(gs_idx + 1)                
            OUT &H3C9, PEEK(gs_idx + 2)                
            gs_idx = gs_idx + 3                        
        NEXT gs_k                                      
        DEF SEG                                        
    END IF                                             
    IF gs_cnt = 0 AND g_pal_name$ <> "DARK" AND g_view_target_y > 768 THEN  
        g_pal_name$ = "DARK"                           
        DEF SEG = VARSEG(g_pal_buf(0))                 
        BLOAD "SCREENDK.PLT", VARPTR(g_pal_buf(0))     
        gs_idx = 0                                     
        DEF SEG = VARSEG(g_pal_buf(0))                 
        FOR gs_k = 0 TO 255                            
            OUT &H3C8, gs_k                            
            OUT &H3C9, PEEK(gs_idx)                    
            OUT &H3C9, PEEK(gs_idx + 1)                
            OUT &H3C9, PEEK(gs_idx + 2)                
            gs_idx = gs_idx + 3                        
        NEXT gs_k                                      
        DEF SEG                                        
    END IF                                             
RETURN                                                 
gs317_blk:
    PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 317), PSET   
    GOSUB 2920                                         
RETURN                                                 
gs337_blk:
    PUT (g_cell_x(gs_i), g_cell_y(gs_j)), g_tile(1, 337), PSET   
    GOSUB 2930                                         
RETURN                                                 
46123 REM 0xBA0F
    SOUND INT(RND(1) * 4000) + 2000, 0.05              
RETURN                                                 
gs_snd_a:
    SOUND INT(RND(1) * 55 + 1) + 350, 0.05             
RETURN                                                 
gs_snd_b:
    SOUND INT(RND(1) * 200 + 10) + 800, 0.06           
RETURN                                                 
2920 REM 0xBABE
    FOR gs_freq = 100 TO 300 STEP 30                   
        SOUND gs_freq, 0.2                             
    NEXT gs_freq                                       
    SOUND 12000, 0.2                                   
RETURN                                                 
2930 REM 0xBAF3
    FOR gs_freq = 300 TO 100 STEP -30                  
        SOUND gs_freq, 0.2                             
    NEXT gs_freq                                       
RETURN                                                 
2900 REM 0xBB1B
    SOUND INT(RND(1) * 200 + 20) + 999, 0.06           
RETURN                                                 
2910 REM 0xBB57
    SOUND 50, 0.2                                      
    SOUND 40, 0.2                                      
    SOUND 45, 0.2                                      
RETURN                                                 
END SUB

