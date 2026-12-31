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
DECLARE SUB update_accent_colors ()
DECLARE SUB update_clock_text ()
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
DECLARE SUB cell_anim_tick ()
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
DIM SHARED g_tile(130, 480), g_map(11, 11), g_cell_x(11), g_cell_y(11), marker_buf(256)
DIM SHARED sprite_buf(256)
DIM SHARED backdrop_tiles(130, 2), dir_grid(11, 11)
DIM SHARED entity_set1(130, 7), entity_set2(130, 7), entity_set3(130, 7)
DIM SHARED entity_set4(130, 7), entity_set5(130, 7), entity_set6(130, 7), entity_set7(130, 7), entity_set8(130, 7)
DIM SHARED cursor_buf(100), g_tilemap(256, 16)
DIM SHARED boom_frames(256, 4)
DIM SHARED g_move_tiles(130, 16)
DIM SHARED monster_sprite1(130, 8), monster_sprite2(130, 8), monster_sprite3(130, 8)
DIM SHARED monster_sprite4(130, 8), monster_sprite5(130, 8), monster_sprite6(130, 8)
DIM SHARED monster_sprite7(130, 8), monster_sprite8(130, 8), monster_sprite9(130, 8)
DIM SHARED world_x(7), world_y(7), g_mon_hp(7), g_mon_kind(7), g_mon_dmg(7)
DIM SHARED portrait_buf(1710), palette_buffer(770), strip_buf_a(256), strip_buf_b(256)
DIM SHARED accent_table_a&(27), accent_table_b&(23)
DIM SHARED g_invlo$(4, 4), g_buf_a$(4, 4), g_invbox$(3, 3)
DIM SHARED g_wx_a(4), g_wy_a(4), g_wx_b(4), g_wy_b(4), g_wx_c(3), g_wy_c(3)
DIM SHARED g_gm_equip$(3, 3), g_wx_d(3), g_wy_d(3)
DIM SHARED g_losi_equip$(3, 3), g_wx_e(3), g_wy_e(3)
DIM SHARED tmp_item$(3, 3), palette_long&(30)
DIM SHARED g_screen_tiles(130, 23), g_cell_scr_x(23), g_cell_scr_y(23), box_sprite(130, 1)

' --- DGROUP strings ---
DIM SHARED dialog_reply$
DIM SHARED item_name$
DIM SHARED clock_text$
DIM SHARED kWalkCells
DIM SHARED kNagaCells
DIM SHARED mood_name$

' --- scalars (names from the 7 modules; order = DGROUP offset order) ---
DIM SHARED ui_col
DIM SHARED ui_row
DIM SHARED ui_col_sv
DIM SHARED ui_row_sv
DIM SHARED cursor_hit_y
DIM SHARED cursor_hit_x
DIM SHARED cursor_y
DIM SHARED cursor_x
DIM SHARED portrait_y
DIM SHARED artifact_uses
DIM SHARED map_index&
DIM SHARED tile_offset&
DIM SHARED scan_x&
DIM SHARED scan_y&
DIM SHARED base_x&
DIM SHARED base_y&
DIM SHARED map_offset&
DIM SHARED g_frame_counter&
DIM SHARED view_cell_code
DIM SHARED clock_minute
DIM SHARED unused_0b9a
DIM SHARED clock_hour
DIM SHARED step_speed
DIM SHARED map_col
DIM SHARED map_row
DIM SHARED g_marker_frame_x
DIM SHARED g_marker_frame_y
DIM SHARED grid_col
DIM SHARED grid_row
DIM SHARED g_marker_code0
DIM SHARED g_marker_code1
DIM SHARED g_marker_code2
DIM SHARED g_marker_code3
DIM SHARED player_frame
DIM SHARED look_side
DIM SHARED view_recalc
DIM SHARED g_monsters_frozen
DIM SHARED unused_0bc0
DIM SHARED unused_0bc2
DIM SHARED anim_period
DIM SHARED unused_0bc6
DIM SHARED unused_0bc8
DIM SHARED view_dirty
DIM SHARED cursor_shape
DIM SHARED step_tile_group
DIM SHARED unused_0bd0
DIM SHARED unused_0bd2
DIM SHARED anim_tick_count
DIM SHARED cell_anim_frame
DIM SHARED unused_0bd8
DIM SHARED g_view_center_x
DIM SHARED g_view_center_y
DIM SHARED g_view_target_x
DIM SHARED g_view_target_y
DIM SHARED unused_0be2
DIM SHARED monsters_unlocked
DIM SHARED g_view_cell_x
DIM SHARED g_view_cell_y
DIM SHARED g_view_cell_src_x
DIM SHARED g_view_cell_src_y
DIM SHARED step_frame_right
DIM SHARED step_frame_left
DIM SHARED step_frame_down
DIM SHARED step_frame_up
DIM SHARED step_frame_tile
DIM SHARED box_x
DIM SHARED box_y
DIM SHARED box_record
DIM SHARED strip_index
DIM SHARED attack_gm
DIM SHARED attack_losi
DIM SHARED hint_counter
DIM SHARED g_monsters_active
DIM SHARED flee_timer
DIM SHARED batch_size
DIM SHARED raft_view
DIM SHARED player_frame_group
DIM SHARED player_frame_group
DIM SHARED player_frame_group
DIM SHARED player_frame_group
DIM SHARED accent_step_a
DIM SHARED accent_step_b
DIM SHARED companion_cell
DIM SHARED map_put_code
DIM SHARED accent_dir_a
DIM SHARED accent_dir_b
DIM SHARED box_available
DIM SHARED g_gm_ac
DIM SHARED g_losi_ac
DIM SHARED cursor_blink
DIM SHARED g_player_dead
DIM SHARED g_gm_str
DIM SHARED g_gm_int
DIM SHARED g_gm_hp
DIM SHARED g_gm_mana
DIM SHARED g_gm_kills
DIM SHARED gm_face
DIM SHARED g_losi_str
DIM SHARED g_losi_int
DIM SHARED g_losi_hp
DIM SHARED g_losi_mana
DIM SHARED g_losi_kills
DIM SHARED losi_face
DIM SHARED g_gm_str_lvl
DIM SHARED g_gm_int_lvl
DIM SHARED g_gm_mana_max
DIM SHARED g_gm_hp_max
DIM SHARED g_losi_str_lvl
DIM SHARED g_losi_int_lvl
DIM SHARED g_losi_mana_max
DIM SHARED g_losi_hp_max
DIM SHARED g_shot_frame
DIM SHARED dialog_scene_flag
DIM SHARED g_dialog_active
DIM SHARED found_count
DIM SHARED gold!
DIM SHARED g_strike_x
DIM SHARED g_strike_y
DIM SHARED unused_write_seg

' --- GAME own cells (working names by DGROUP offset; names - stage 4.9) ---
DIM SHARED loop_i
DIM SHARED wx_index
DIM SHARED work_value
DIM SHARED icon_file$
DIM SHARED tile_index
DIM SHARED wx_c_index
DIM SHARED wy_c_index
DIM SHARED file_name$
DIM SHARED pixel_x
DIM SHARED pixel_y
DIM SHARED panel_variant
DIM SHARED move_frame_col
DIM SHARED tent_col
DIM SHARED unused_c40
DIM SHARED brightness!
DIM SHARED map_mark_code
DIM SHARED unused_c96$
DIM SHARED menu_entry$
DIM SHARED g_cheat_on
DIM SHARED wait_ticks
DIM SHARED key_press$
DIM SHARED cheat_item$
DIM SHARED step_tick
DIM SHARED monster_turn_roll
DIM SHARED g_mouse_left
DIM SHARED g_mouse_right
DIM SHARED dir_col
DIM SHARED dir_row
DIM SHARED minimap_wx&
DIM SHARED minimap_wy&
DIM SHARED minimap_px_x
DIM SHARED minimap_px_y
DIM SHARED minimap_x
DIM SHARED minimap_y
DIM SHARED minimap_mark_x
DIM SHARED minimap_mark_y
DIM SHARED wait_key$
DIM SHARED look_col
DIM SHARED look_row
DIM SHARED look_x
DIM SHARED look_y
DIM SHARED look_code
DIM SHARED sign_x
DIM SHARED sign_y
DIM SHARED sign_text$
DIM SHARED raw_mouse_x
DIM SHARED raw_mouse_y
DIM SHARED mouse_mode
DIM SHARED block7_row
DIM SHARED block7_col
DIM SHARED block8_row
DIM SHARED block8_col
DIM SHARED int_ax
DIM SHARED int_bx
DIM SHARED int_cx
DIM SHARED int_dx
DIM SHARED mouse_ready
DIM SHARED int33_seg&
DIM SHARED int33_off&
DIM SHARED mouse_active
DIM SHARED int_num
DIM SHARED block3_row
DIM SHARED mouse_flags
DIM SHARED raw_btn_x
DIM SHARED raw_btn_y
DIM SHARED mouse_mode2

' --- continuation of the top level (op. 27..) ---

title_logo                                             'lcall 0:4098 (BLOAD TITL.PLT/TITL.BLD)

FOR map_row = 1 TO 11                                  
    FOR map_col = 1 TO 11                              
        dir_grid(map_col, map_row) = 10                  
    NEXT map_col, map_row                              '(NEXT with two variables - one operator)

RESTORE map_init                                       'mov ax,0x5C5; B$RSTB
FOR map_row = 4 TO 8                                   
    FOR map_col = 4 TO 8                               
        READ dir_grid(map_col, map_row)                  
    NEXT map_col, map_row                              
'DATA line (nop at 0x5C5); content - from the original DATA dump
map_init:
DATA 5,3,3,3,6,2,5,3,6,1,2,2,9,1,1,2,7,4,8,1,7,4,4,4,8

RESTORE tbl_a                                          'mov ax,0x2F10; B$RSTB
FOR loop_i = 1 TO 27                                    
    READ accent_table_a&(loop_i)                            
NEXT loop_i                                             
accent_step_a = 0                                '(label tbl_a - at 0x2F10 in the original)
accent_dir_a = 1                                      
FOR loop_i = 1 TO 23                                    
    READ accent_table_b&(loop_i)                            
NEXT loop_i                                             
accent_step_b = 0                                       
accent_dir_b = 1                                      

kWalkCells = " 1 2 3 4 5 9 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29"   
kWalkCells = kWalkCells + " 30 31 32 33 34 35 36 37 38 39 40 45 46 47 48 73 74 75 76 77 78 79"   
kWalkCells = kWalkCells + " 96 97 98 108 109 110 112 113 118 119 120 121 122 123 339 263 283 293" 
kWalkCells = kWalkCells + " 124 125 126 127 128 129 130 131 140 148 150 158 159 160 196 224 236"  
kWalkCells = kWalkCells + " 209 271 301 302 311 312 321 291 264 347 340"           
kWalkCells = kWalkCells + " 365 398 380 386 349 397 399 278 284 294 353"           
kWalkCells = kWalkCells + " 110 120 123 246 352 304 60 "                           
kNagaCells = " 41 42 43 44 51 52 53 54 61 62 63 64 65 66 67 68 69 70 71 72 81 82 83 84 85 86 87 88 89 90 91 92 "   

wx_index = 0                                              
FOR work_value = 231 TO 285 STEP 18                         '(0xE7..0x11D)
    wx_index = wx_index + 1                                  
    g_wx_a(wx_index) = work_value                              
NEXT work_value                                             
wx_index = 0                                              
FOR work_value = 14 TO 68 STEP 18                           '(0x0E..0x44)
    wx_index = wx_index + 1                                  
    g_wy_a(wx_index) = work_value                              
NEXT work_value                                             
FOR work_value = 1 TO 4                                     
    g_wx_b(work_value) = g_wx_a(work_value)                      
    g_wy_b(work_value) = g_wy_a(work_value) + 85                 '(0x55)
NEXT work_value                                             
wx_index = 0                                              
FOR work_value = 231 TO 267 STEP 18                         '(0xE7..0x10B)
    wx_index = wx_index + 1                                  
    g_wx_d(wx_index) = work_value                              
NEXT work_value                                             
wx_index = 0                                              
FOR work_value = 14 TO 50 STEP 18                           '(0x0E..0x32)
    wx_index = wx_index + 1                                  
    g_wy_d(wx_index) = work_value                              
NEXT work_value                                             
FOR work_value = 1 TO 3                                     '(cmp ax,3 in the original)
    g_wx_e(work_value) = g_wx_d(work_value)                      
    g_wy_e(work_value) = g_wy_d(work_value) + 85                 
NEXT work_value                                             

RESTORE scr_tab                                        'mov ax,0x8D8; B$RSTB
FOR loop_i = 1 TO 23                                    
    g_cell_scr_x(loop_i) = 196                          '(0xC4)
    READ icon_file$, g_cell_scr_y(loop_i)                   
    CLOSE #1                                           
    OPEN icon_file$ FOR RANDOM AS #1 LEN = 2               
    FOR tile_index = 1 TO 130                               
        GET #1, tile_index, g_screen_tiles(loop_i, tile_index)    
    NEXT tile_index                                         
NEXT loop_i                                             
CLOSE #1                                               

'- 6 DATA lines (nops 0x8D8..0x8DE); content - from the DATA dump
scr_tab:
DATA EYEOFF,14,EYEON,14,USEICONX,34,USEICONR,34
DATA INVENBOX,54,TALKOFF,74,TALKON,74
DATA ATTOFF,94,ATTON,94,BOOKOFF,114,BOOKON,114
DATA WALKOFF,134,WALKON,134,DISKICON,154
DATA SEEICON,14,SEEON,14,INVUSE,34,INVON,34,MOVEICON,54
DATA MOVEON,54,PUTICON,74,PUTON,74,EXITICON,94

wx_c_index = 0                                              
FOR loop_i = 125 TO 178 STEP 18                         '(0x7D..0xB2)
    wx_c_index = wx_c_index + 1                                  
    g_wx_c(wx_c_index) = loop_i                              
NEXT loop_i                                             
wy_c_index = 0                                              
FOR loop_i = 16 TO 69 STEP 18                           '(0x10..0x45)
    wy_c_index = wy_c_index + 1                                  
    g_wy_c(wy_c_index) = loop_i                              
NEXT loop_i                                             
box_available = 0                                       
artifact_uses = 0                                          
FOR loop_i = 1 TO 4                                     
    FOR work_value = 1 TO 4                                 
        g_buf_a$(loop_i, work_value) = "GREY.ITM"            
        g_invlo$(loop_i, work_value) = "GREY.ITM"            
    NEXT work_value, loop_i                                  
g_invlo$(4, 4) = "KNIFE1.ITM"                          
g_invlo$(3, 1) = "FOOD2.ITM"                           
g_buf_a$(1, 1) = "HELM1.ITM"                           
g_buf_a$(2, 1) = "FOOD1.ITM"                           
g_dialog_active = 0                                    
dialog_scene_flag = 1                                    
RESTORE inv_data                                       '(original: address 0x2F1D)
FOR map_row = 1 TO 3                         
    FOR map_col = 1 TO 3                               
        READ g_gm_equip$(map_col, map_row)                
        g_losi_equip$(map_col, map_row) = g_gm_equip$(map_col, map_row)   
        tmp_item$(map_col, map_row) = g_gm_equip$(map_col, map_row)        
    NEXT map_col, map_row                              
g_gm_equip$(2, 2) = "GMBOX"                               
g_losi_equip$(2, 2) = "LOSIBOX"                          
CLOSE #1                                               
RESTORE scr_data                                       '(original: address 0xB83)
FOR loop_i = 1 TO 16                          
    READ file_name$                                        
    OPEN file_name$ FOR RANDOM AS #1 LEN = 2               
    work_value = 0                                          
    FOR pixel_y = 1 TO 16                                
        FOR pixel_x = 1 TO 16                            
            work_value = work_value + 1                          
            GET #1, work_value, g_tilemap(work_value, loop_i)     
        NEXT pixel_x                                     
    NEXT pixel_y                                         
    CLOSE #1                                           
NEXT loop_i                                             
CLOSE #1                                               
scr_data:
DATA DUPR1.PXS,DUPRS.PXS,DUPR2.PXS,DUPRS.PXS
DATA DUPL1.PXS,DUPLS.PXS,DUPL2.PXS,DUPLS.PXS
DATA DUPB1.PXS,DUPBS.PXS,DUPB2.PXS,DUPBS.PXS
DATA DUPF1.PXS,DUPFS.PXS,DUPF2.PXS,DUPFS.PXS
CLOSE #1                                               
RESTORE a3_data                                        '(original: address 0xC29)
FOR loop_i = 1 TO 4                            
    READ file_name$                                        
    OPEN file_name$ FOR RANDOM AS #1 LEN = 2               
    work_value = 0                                          
    FOR pixel_y = 1 TO 16                                
        FOR pixel_x = 1 TO 16                            
            work_value = work_value + 1                          
            GET #1, work_value, boom_frames(work_value, loop_i)        
        NEXT pixel_x                                     
    NEXT pixel_y                                         
    CLOSE #1                                           
NEXT loop_i                                             
CLOSE #1                                               
a3_data:
DATA BOOM1.PXS,BOOM2.PXS,BOOM3.PXS,BOOM4.PXS
GET (1, 1)-(16, 16), g_move_tiles(1, 1)                
FOR loop_i = 1 TO 480                                   
    GET (1, 1)-(16, 16), g_tile(1, loop_i)              
NEXT loop_i                                             
panel_variant = -1                                             
GOSUB load_panels                                      'mov ax,0xCA3; B$GOSA
GOTO after_panels                                      'jmp 0xD8D (jump over the block)

' --- GOSUB block 0x0CA3..0x0D8D (op. 176..201) ---
load_panels:
companion_cell = 401                                      '(0x191)
CLOSE #4                                               
IF panel_variant = -1 THEN RESTORE gm_data_a                   '(original: 0xD40)
IF panel_variant = 0 THEN RESTORE gm_data_b                    '(original: 0xD44)
FOR move_frame_col = 1 TO 16                                    
    READ file_name$                                        
    OPEN file_name$ FOR RANDOM AS #4 LEN = 2               
    FOR work_value = 1 TO 130                               
        GET #4, work_value, g_move_tiles(work_value, move_frame_col)      
    NEXT work_value                                         
    CLOSE #4                                           
NEXT move_frame_col                                             
gm_data_a: DATA LOSIRS,LOSIR1,LOSIRS,LOSIR2
DATA LOSILS,LOSIL1,LOSILS,LOSIL2
DATA LOSIFS,LOSIF1,LOSIFS,LOSIF2
DATA LOSIBS,LOSIB1,LOSIBS,LOSIB2
gm_data_b: DATA LOSINDRS,LOSINDR1,LOSINDRS,LOSINDR2
DATA LOSINDLS,LOSINDL1,LOSINDLS,LOSINDL2
DATA LOSINDFS,LOSINDF1,LOSINDFS,LOSINDF2
DATA LOSINDBS,LOSINDB1,LOSINDBS,LOSINDB2
FOR work_value = 1 TO 130                                   
    g_tile(work_value, tile_col) = g_move_tiles(work_value, 13)     
NEXT work_value                                             
RETURN                                                 'lcall B$RETA
after_panels:

' --- continuation of the top level after GOSUB (op. 202..) ---
repaint_panels                                         'lcall 0:5909
CLOSE #1                                               
OPEN "Z3TILES" FOR RANDOM AS #1 LEN = 2                
tile_offset& = 0                                       
FOR loop_i = 1 TO 400                                   '(0x190)
    FOR work_value = 1 TO 130                               
        tile_offset& = tile_offset& + 1                '(LONG: add ax,1; adc dx,0)
        GET #1, tile_offset&, g_tile(work_value, loop_i)     
    NEXT work_value                                         
NEXT loop_i                                             
CLOSE #1                                               
CLOSE #1                                               
OPEN "BACKW1" FOR RANDOM AS #1 LEN = 2                 
FOR tile_index = 1 TO 130                                   
    GET #1, tile_index, backdrop_tiles(tile_index, 0)                 
NEXT tile_index                                             
CLOSE #1                                               
RESTORE invy_data                                      '(original: address 0xEF2)
FOR loop_i = 1 TO 4                                     
    READ file_name$, tent_col                                
    CLOSE #1                                           
    OPEN file_name$ FOR RANDOM AS #1 LEN = 2               
    FOR tile_index = 1 TO 130                               
        GET #1, tile_index, g_tile(tile_index, tent_col)            
    NEXT tile_index                                         
NEXT loop_i                                             
CLOSE #1                                               
invy_data: DATA TENTUL,409,TENTUR,419,TENTLL,429,TENTLR,439
OPEN "BACKW2" FOR RANDOM AS #1 LEN = 2                 
FOR tile_index = 1 TO 130                                   
    GET #1, tile_index, backdrop_tiles(tile_index, 1)                 
NEXT tile_index                                             
CLOSE #1                                               
OPEN "BACKW3" FOR RANDOM AS #1 LEN = 2                 
FOR tile_index = 1 TO 130                                   
    GET #1, tile_index, backdrop_tiles(tile_index, 2)                 
NEXT tile_index                                             
CLOSE #1                                               

map_col = 0                                            
FOR loop_i = 9 TO 169 STEP 16                           '(0x09..0xA9)
    map_col = map_col + 1                              
    g_cell_x(map_col) = loop_i                          
    g_cell_y(map_col) = loop_i                          
NEXT loop_i                                             
g_view_center_y = 0                                    
CLOSE #1                                               
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2            
FOR scan_y& = 634 TO 644                         '(0x27A..0x284)
    g_view_center_y = g_view_center_y + 1              
    g_view_center_x = 0                                
    FOR scan_x& = 138 TO 148                      '(0x08A..0x094)
        g_view_center_x = g_view_center_x + 1          
        map_index& = (scan_y& - 1) * 1024 + scan_x&   
        GET #1, map_index&, g_map(g_view_center_x, g_view_center_y)   
    NEXT scan_x&, scan_y&                   
CLOSE #1                                               
g_view_center_x = 138                                  
g_view_center_y = 634                                  
g_view_target_x = g_view_center_x + 5                  
g_view_target_y = g_view_center_y + 5                  
cell_anim_frame = 50                                      '(0x32)
anim_tick_count = 1                                       
unused_0bd8 = 150                                       '(0x96)
clock_hour = 1                                         
clock_minute = 0                                       
g_frame_counter& = 1                                   
anim_period = 4                                         
brightness! = .9                                           '(dword 0x3F666666)
mood_name$ = "NORM"                                   
flee_timer = 0                                      
g_monsters_active = 0                                     
batch_size = 0                                      
raft_view = 0                                        
unused_c40 = 0                                              
unused_0be2 = 1                                         
monsters_unlocked = 0                                      
unused_0bc0 = 1                                         
unused_0bc2 = 1                                         
player_frame_group = 1                                     
player_frame_group = 5                                     
player_frame_group = 10                                    
player_frame_group = 13                                    
step_tile_group = 1                                     
player_frame = player_frame_group                             
g_view_cell_x = g_view_target_x                        
g_view_cell_y = g_view_target_y + 1                    
g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1    
g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1    
step_frame_right = 1                                      
step_frame_left = 5                                     
step_frame_down = 9                                      
step_frame_up = 13                                     
step_frame_tile = 13                                  
g_marker_frame_x = g_view_target_x                     
g_marker_frame_y = g_view_target_y + 1                 
g_gm_str = 9                                         
g_gm_int = 20                                        
g_gm_hp = 60                                        
g_gm_mana = 12                                        
g_gm_ac = 0                                         
attack_gm = g_gm_str                          
g_gm_kills = 25                                        
g_losi_str = 7                                         
g_losi_int = 10                                        
g_losi_hp = 50                                        
g_losi_mana = 10                                        
g_losi_ac = 0                                         
attack_losi = g_losi_str                          
g_losi_kills = 0                                         
g_gm_str_lvl = g_gm_str                                
g_gm_int_lvl = g_gm_int                                
g_gm_mana_max = g_gm_mana                                
g_gm_hp_max = g_gm_hp                                
g_losi_str_lvl = g_losi_str                                
g_losi_int_lvl = g_losi_int                                
g_losi_mana_max = g_losi_mana                                
g_losi_hp_max = g_losi_hp                                
gold! = 500                                       '(dword 0x43FA0000)
cursor_blink = 1                                         
step_speed = 4                                  
gm_face = 1                                         
losi_face = 1                                         
g_player_dead = 0                                         
g_monsters_frozen = 0                                        
handle_key_2eff                                        'lcall 0:A487
CLOSE #1                                               
CLOSE #5                                               
OPEN "MAINMAP.DAT" FOR RANDOM AS #5 LEN = 2            
OPEN "MAINMAP.USE" FOR RANDOM AS #1 LEN = 2            
map_mark_code = 9                                              
map_offset& = 1029866                               '(0xFB6EA)
PUT #1, map_offset&, map_mark_code                          
map_offset& = 58461                                 '(0xE45D)
PUT #1, map_offset&, map_mark_code                          
map_offset& = 986163                                '(0xF0C33)
PUT #1, map_offset&, map_mark_code                          
text_block_mode0                                       
dialog_frame 2, 2, &HBA, &H12F                         
text_block_mode2                                       
work_value = 401                                            '(0x191)
companion_cell = 401                                      
base_x& = g_view_cell_x                      
base_y& = g_view_cell_y                       
map_offset& = (base_y& - 1) * 1024 + base_x&   
GET #1, map_offset&, view_cell_code                 
GET #1, map_offset&, companion_cell                    
g_map(g_view_cell_src_x, g_view_cell_src_y) = companion_cell    
strip_index = -1                                  
DEF SEG = VARSEG(g_tile(1, companion_cell))               
FOR work_value = 3 TO 130                                   
    strip_index = strip_index + 2            
    strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(work_value, companion_cell)))       
    strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(work_value, companion_cell)) + 1)   
NEXT work_value                                             
strip_index = -1                                  
DEF SEG = VARSEG(g_tile(1, g_tile(1, view_cell_code))) 
FOR work_value = 3 TO 130                                   
    strip_index = strip_index + 2            
    strip_buf_b(strip_index) = PEEK(VARPTR(g_tile(work_value, view_cell_code)))    
    strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(work_value, view_cell_code)) + 1)   
NEXT work_value                                             
DEF SEG                                                
FOR work_value = 1 TO 256                                   
    IF strip_buf_a(work_value) = 83 THEN strip_buf_a(work_value) = strip_buf_b(work_value)
NEXT work_value                                             
work_value = 2                                              
DEF SEG = VARSEG(g_tile(1, companion_cell))               
FOR strip_index = 1 TO 255 STEP 2                 
    work_value = work_value + 1                                  
    POKE VARPTR(g_tile(work_value, companion_cell)), strip_buf_a(strip_index)         
    POKE VARPTR(g_tile(work_value, companion_cell)) + 1, strip_buf_a(strip_index + 1) 
NEXT strip_index                                  
DEF SEG                                                
FOR brightness! = .9 TO 0 STEP -.01                        
    match_cmd_string                                   
NEXT brightness!                                           
unused_c96$ = "D"                                           
brightness! = .01                                          
match_cmd_string                                       
CLS                                                    
get_desc_a58_elem0_alt                                 
brightness! = .01                                          
match_cmd_string                                       
set_graph_mode                                         
draw_map_view                                          'lcall 0:4DB1
GOSUB 4000                                             'mov ax,0x2656; B$GOSA
PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET      
work_value = 0                                              
FOR pixel_y = 89 TO 104                                  '(0x59..0x68)
    FOR pixel_x = 89 TO 104                              
        work_value = work_value + 1                              
        IF g_tilemap(work_value, player_frame) <> 83 THEN PSET (pixel_x, pixel_y), g_tilemap(work_value, player_frame)   '(0x53)
    NEXT pixel_x                                         
NEXT pixel_y                                             
cursor_shape = 1                                     
hint_counter = 0                                      
CLOSE #2                                               
OPEN "MENU.DAT" FOR RANDOM AS #2 LEN = 6               
GET #2, 1, menu_entry$                                      
CLOSE #2                                               
menu_entry$ = RTRIM$(menu_entry$)                                
IF menu_entry$ = "LOAD" THEN                                
    load_game                                          'lcall 1B10:02D7
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    g_cheat_on = 0                                          
    GOTO menu_again                                    'jmp 0x1857
END IF                                                 ' (record /E at 0x17B0)
FOR brightness! = .01 TO .9 STEP .01                       
    match_cmd_string                                   
NEXT brightness!                                           
brightness! = .9                                           
FOR wait_ticks = 1 TO 25                                    
    update_clock_line                                  
NEXT wait_ticks                                             
g_dialog_active = 1                                    
losi_face = 1                                         
dialog_scene_flag = 3                                    
talk_main                                              'lcall 18C1:00A6
text_block_mode0                                       
dialog_frame 2, 2, &HBA, &H12F                         
text_block_mode2                                       
dialog_scene_flag = 1                                    
g_cheat_on = 0                                              
menu_again: key_press$ = INKEY$                            '(0x1857)
input_loop: key_press$ = INKEY$                            '(0x1864)
clear_window_clock                                     
IF key_press$ = "~" AND g_cheat_on = 0 THEN                     
    g_cheat_on = 1                                          
    show_hint_line                                     
    PRINT "T-ele,!-lite,D-mons,L-lev,%-hour,I-tem";    
    BEEP                                               
    SLEEP 1                                            
    key_press$ = ""                                        
    GOTO input_loop                                    
END IF                                                 ' (record /E at 0x18B9)
IF key_press$ = "~" AND g_cheat_on = 1 THEN                     
    g_cheat_on = 0                                          
    show_hint_line                                     
    PRINT "Cheat off!";                                
    BEEP                                               
    SLEEP 1                                            
    key_press$ = ""                                        
    GOTO input_loop                                    
END IF                                                 ' (0x18FD)
IF key_press$ = "T" AND g_cheat_on = 1 THEN pause_and_menu: GOTO menu_again   
IF key_press$ = "^" THEN GOSUB coords_block: GOTO input_loop   '(block 0x2607)
IF key_press$ = "%" AND g_cheat_on = 1 THEN                     '(block form: has END IF)
    show_hint_line                                     
    PRINT "COUNT=58   ";                               
    clock_minute = 58                                  '(0x3A)
END IF                                                 ' (0x1962)
IF key_press$ = "1" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's run!";: step_speed = 0   
IF key_press$ = "2" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk fast!";: step_speed = 2   
IF key_press$ = "3" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk normally.";: step_speed = 4   
IF key_press$ = "4" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "Let's walk slowly...";: step_speed = 7   
IF key_press$ = "5" THEN SOUND 2000, 1: show_hint_line: COLOR 19: PRINT "We must proceed great caution!";: step_speed = 10   
IF key_press$ = "@" THEN panel_variant = NOT panel_variant: SOUND 3000, 1: GOSUB load_panels   '(0xCA3)
IF key_press$ = "!" AND g_cheat_on = 1 THEN set_vga_palette     ' lcall 0:5853
IF key_press$ = "D" AND g_cheat_on = 1 THEN BEEP: make_monsters  
IF key_press$ = "L" AND g_cheat_on = 1 THEN                     
    LOCATE 1, 1                                        
    PRINT "GMKILL,LOKILL"; g_gm_kills; g_losi_kills      
    INPUT "Cheat off!"; g_gm_kills, g_losi_kills         
    GOTO input_loop                                    
END IF
IF key_press$ = "I" AND g_cheat_on = 1 THEN                     
    show_hint_line                                     
    LOCATE 1, 1                                        
    PRINT "Item ID w/o .ITM: goes to 4,4";             
    INPUT "Cheat off!"; cheat_item$                         
    cheat_item$ = UCASE$(cheat_item$)                            
    g_buf_a$(4, 4) = cheat_item$ + ".ITM"                   
    BEEP                                               
END IF
IF key_press$ = "Q" THEN                                   
    load_game                                          
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    GOTO input_loop                                    
END IF
text_block_mode3 cursor_y, cursor_x, g_mouse_left, g_mouse_right   
cursor_hit_x = cursor_x + 8                  
cursor_hit_y = cursor_y + 8                    
FOR dir_row = 4 TO 8                                     
    FOR dir_col = 4 TO 8                                 
        IF g_cell_x(dir_col) <= cursor_hit_x AND g_cell_x(dir_col) + 15 >= cursor_hit_x AND g_cell_y(dir_row) <= cursor_hit_y AND g_cell_y(dir_row) + 15 >= cursor_hit_y THEN   
            cursor_shape = dir_grid(dir_col, dir_row)      
            GOTO cc_fatal                              
        END IF
    NEXT dir_col, dir_row                                  
IF cursor_hit_x > 121 OR cursor_hit_x < 73 OR cursor_hit_y > 121 OR cursor_hit_y < 73 THEN   
    cursor_shape = 10                                
    GOTO cc_fatal                                      
END IF
cc_fatal:
cell_anim_tick                                             
IF cursor_hit_y > 190 AND g_mouse_left <> 0 THEN            
    SOUND 4000, 1                                      
    show_hint_line                                     
END IF
IF cursor_hit_x > 237 AND cursor_hit_x < 294 AND cursor_hit_y > 17 AND cursor_hit_y < 78 AND g_mouse_left <> 0 THEN   
    SOUND 3000, 1                                      
    page_a                                             
    update_clock_line                                  
    GOTO input_loop                                    
END IF
IF cursor_hit_x > 237 AND cursor_hit_x < 294 AND cursor_hit_y > 102 AND cursor_hit_y < 164 AND g_mouse_left <> 0 THEN   
    SOUND 3000, 1                                      
    page_b                                             
    update_clock_line                                  
    GOTO input_loop                                    
END IF
IF g_cell_scr_x(3) <= cursor_hit_x AND g_cell_scr_x(3) + 15 >= cursor_hit_x AND g_cell_scr_y(3) <= cursor_hit_y AND g_cell_scr_y(3) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    use_map                                              
    IF box_available = 1 THEN update_clock_line: inv_main 
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(5) <= cursor_hit_x AND g_cell_scr_x(5) + 15 >= cursor_hit_x AND g_cell_scr_y(5) <= cursor_hit_y AND g_cell_scr_y(5) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    inv_main                                             
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(12) <= cursor_hit_x AND g_cell_scr_x(12) + 15 >= cursor_hit_x AND g_cell_scr_y(12) <= cursor_hit_y AND g_cell_scr_y(12) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    GOTO after_block_4000                                
END IF
IF g_cell_scr_x(11) <= cursor_hit_x AND g_cell_scr_x(11) + 15 >= cursor_hit_x AND g_cell_scr_y(11) <= cursor_hit_y AND g_cell_scr_y(11) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    PUT (g_cell_scr_x(11), g_cell_scr_y(11)), g_screen_tiles(1, 11), PSET   
    SOUND 4000, 1                                        
    show_hint_line                                       
    COLOR 200                                            '(push 1; push 200; push 2; B$COLR)
    PRINT "We hath"; gold!; "gold pieces, Guildmaster."   
    update_clock_line                                    
    update_clock_line                                    
    PUT (g_cell_scr_x(10), g_cell_scr_y(10)), g_screen_tiles(1, 10), PSET   
END IF
IF g_cell_scr_x(6) <= cursor_hit_x AND g_cell_scr_x(6) + 15 >= cursor_hit_x AND g_cell_scr_y(6) <= cursor_hit_y AND g_cell_scr_y(6) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    talk_main                                            
    text_block_mode0                                     
    dialog_frame 2, 2, &HBA, &H12F                       
    text_block_mode2                                     
    GOTO input_loop                                      
END IF
IF g_cell_scr_x(1) <= cursor_hit_x AND g_cell_scr_x(1) + 15 >= cursor_hit_x AND g_cell_scr_y(1) <= cursor_hit_y AND g_cell_scr_y(1) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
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
IF g_cell_scr_x(8) <= cursor_hit_x AND g_cell_scr_x(8) + 15 >= cursor_hit_x AND g_cell_scr_y(8) <= cursor_hit_y AND g_cell_scr_y(8) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    attack_main                                        
END IF
IF g_monsters_active = 1 AND g_mouse_right <> 0 THEN              
    attack_main                                        
END IF
IF g_monsters_active = 1 THEN                             
    fullscreen_panel                                   
END IF
IF g_cell_scr_x(14) <= cursor_hit_x AND g_cell_scr_x(14) + 15 >= cursor_hit_x AND g_cell_scr_y(14) <= cursor_hit_y AND g_cell_scr_y(14) + 15 >= cursor_hit_y AND g_mouse_left <> 0 THEN   
    load_game                                          
    text_block_mode0                                   
    dialog_frame 2, 2, &HBA, &H12F                     
    text_block_mode2                                   
    GOTO input_loop                                    
END IF
step_tick = 0                                              
IF raft_view = 0 AND g_mouse_left <> 0 THEN                 
    step_tick = 1                                          
    redraw_status_window                               
    mouse_step                                         
END IF
IF raft_view = 1 AND g_mouse_left <> 0 THEN                 
    redraw_status_window                               
    mouse_step                                         
END IF
switch_view_mode                                       
IF view_recalc = 2 THEN                          
    recalc_view_on_scroll                              
END IF
IF step_tick = 1 AND INT(RND(1) * 99) = 3 THEN             
    make_monsters                                      
END IF
IF step_tick = 1 AND g_monsters_active = 1 THEN               
    flee_timer = flee_timer - 1                  
END IF
IF step_tick = 1 AND g_monsters_active = 1 AND flee_timer <= 0 THEN   
    draw_cells_batch                                   
END IF
IF step_tick = 1 AND INT(RND(1) * 45 + 1) = 2 AND (g_gm_hp < 25 OR g_losi_hp < 25) THEN   
    blink_delay                                        
    hint_counter = 0                                  
END IF
IF step_tick = 1 THEN                                      
    hint_counter = hint_counter + 1                  
    IF hint_counter > 30 THEN                         
        hint_counter = 0                              
        show_hint_line                                 
    END IF
END IF
monster_turn_roll = INT(RND(1) * 9 + 1)                            
IF g_monsters_active = 1 AND monster_turn_roll = 2 THEN               
    g_player_dead = 0                                     
END IF
IF g_monsters_active = 1 AND monster_turn_roll = 2 THEN               
    fullscreen_panel                                   
END IF
IF g_player_dead = 1 THEN                                 
    PALETTE 0, &H3F                                    
    CLS                                                
    FOR loop_i = 8000 TO 100 STEP -100                  
        SOUND loop_i, 1                                 
    NEXT loop_i                                         
    FOR loop_i = 63 TO 0 STEP -1                        
        PALETTE 0, loop_i                               
    NEXT loop_i                                         
    gm_face = 1                                     
    losi_face = 1                                     
    map_mark_code = 9                                          
    map_offset& = 1029866                           '(0xFB6EA)
    PUT #1, map_offset&, map_mark_code                      
    map_offset& = 58461                             '(0xE45D)
    PUT #1, map_offset&, map_mark_code                      
    map_offset& = 986163                            '(0xF0C33)
    PUT #1, map_offset&, map_mark_code                      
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
    update_clock_text                                          
    show_hint_line                                               
    PRINT "XU,YU"; g_view_target_x; g_view_target_y; " "; clock_text$; FRE(-1); "  "   
    RETURN                                                       

' --- line 4000 (original GOSUB block 0x2656..0x26E1, op. 662..669) ---
4000 REM  block 4000: redraw map (except cell 6,6)
FOR map_row = 1 TO 11                                            
    FOR map_col = 1 TO 11                                        
        IF map_col = 6 AND map_row = 6 THEN GOTO cc4000_next   '(skip cell 6,6)
        PUT (g_cell_x(map_col), g_cell_y(map_row)), g_tile(1, g_map(map_col, map_row)), PSET   
cc4000_next:
    NEXT map_col                                                 
NEXT map_row                                                     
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
minimap_px_x = 53                                                  
FOR minimap_y = g_view_target_y - 40 TO g_view_target_y + 40    
minimap_px_x = minimap_px_x + 1                                           
minimap_px_y = 58                                                  
FOR minimap_x = g_view_target_x - 40 TO g_view_target_x + 40    
minimap_wx& = minimap_x                                              
minimap_wy& = minimap_y                                              
minimap_px_y = minimap_px_y + 1                                           
map_index& = (minimap_wy& - 1) * 1024 + minimap_wx&                
GET #1, map_index&, work_value                                              
IF work_value > 0 AND work_value < 6 THEN PSET (minimap_px_x, minimap_px_y), 112: GOTO cc696_end   
IF work_value > 40 AND work_value < 45 THEN PSET (minimap_px_x, minimap_px_y), INT(RND(1) * 10 + 1) + 48: GOTO cc696_end   
IF work_value > 50 AND work_value < 55 THEN PSET (minimap_px_x, minimap_px_y), 41: GOTO cc696_end   
IF work_value > 10 AND work_value < 21 THEN PSET (minimap_px_x, minimap_px_y), INT(RND(1) * 10 + 1) + 71: GOTO cc696_end   
IF work_value > 100 AND work_value < 121 THEN PSET (minimap_px_x, minimap_px_y), 17: GOTO cc696_end   
IF work_value > 157 AND work_value < 161 THEN PSET (minimap_px_x, minimap_px_y), 107: GOTO cc696_end   
IF work_value > 140 AND work_value < 168 THEN PSET (minimap_px_x, minimap_px_y), 17: GOTO cc696_end   
IF work_value > 72 AND work_value < 80 THEN PSET (minimap_px_x, minimap_px_y), INT(RND(1) * 10 + 1) + 19: GOTO cc696_end   
IF work_value > 157 AND work_value < 161 THEN PSET (minimap_px_x, minimap_px_y), 105: GOTO cc696_end   
IF work_value = 209 THEN PSET (minimap_px_x, minimap_px_y), 83: GOTO cc696_end   
IF work_value = 275 OR work_value = 276 OR work_value = 280 OR work_value = 285 OR work_value = 290 OR work_value = 295 OR work_value = 296 OR work_value = 300 THEN PSET (minimap_px_x, minimap_px_y), 9: GOTO cc696_end   
IF work_value = 373 OR work_value = 374 OR work_value = 375 OR work_value = 383 OR work_value = 385 OR work_value = 393 OR work_value = 394 OR work_value = 395 THEN PSET (minimap_px_x, minimap_px_y), 9: GOTO cc696_end   
IF work_value = 122 THEN PSET (minimap_px_x, minimap_px_y), 161: GOTO cc696_end   
IF work_value = 371 OR work_value = 372 OR work_value = 381 OR work_value = 382 THEN PSET (minimap_px_x, minimap_px_y), 75: GOTO cc696_end   
IF work_value = 56 OR work_value = 93 OR work_value = 100 THEN PSET (minimap_px_x, minimap_px_y), 75: GOTO cc696_end   
IF work_value = 264 OR work_value = 284 OR work_value = 294 THEN PSET (minimap_px_x, minimap_px_y), INT(RND(1) * 7 + 105): GOTO cc696_end   
IF work_value = 304 THEN PSET (minimap_px_x, minimap_px_y), INT(RND(1) * 3 + 112): GOTO cc696_end   
PSET (minimap_px_x, minimap_px_y), 0                                  
cc696_end:
NEXT minimap_x                                              
NEXT minimap_y                                              
minimap_mark_x = 99                                              
minimap_mark_y = 94                                              
PSET (minimap_mark_x, minimap_mark_y), 152                                
PSET (minimap_mark_x + 1, minimap_mark_y), 152                            
PSET (minimap_mark_x - 1, minimap_mark_y), 152                            
PSET (minimap_mark_x, minimap_mark_y + 1), 152                            
PSET (minimap_mark_x, minimap_mark_y - 1), 152                            
FOR loop_i = 1 TO 50                                     
wait_key$ = INKEY$                                          
NEXT loop_i                                              
cc762:
ptc_wait:
text_block_mode3 cursor_y, cursor_x, g_mouse_left, g_mouse_right   
clear_window_clock                                     
IF INKEY$ <> "" OR g_mouse_left <> 0 THEN GOTO ptc_done        
GOTO ptc_wait                                          
ptc_done:
SOUND 4000, 0.5                                           
PUT (g_cell_scr_x(12), g_cell_scr_y(12)), g_screen_tiles(1, 12), PSET   
scan_map_cells                                           
PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
IF raft_view = 1 THEN GOTO menu_again                   
work_value = 0                                                 
FOR pixel_y = 89 TO 104                                     
  FOR pixel_x = 89 TO 104                                   
    work_value = work_value + 1                                     
    IF g_tilemap(work_value, player_frame) = 83 THEN marker_buf(work_value) = POINT(pixel_x, pixel_y) ELSE marker_buf(work_value) = g_tilemap(work_value, player_frame)   
  NEXT pixel_x                                              
NEXT pixel_y                                                
work_value = 0                                                 
FOR pixel_y = 89 TO 104                                     
  FOR pixel_x = 89 TO 104                                   
    work_value = work_value + 1                                     
    IF g_tilemap(work_value, player_frame) = 83 THEN PSET (pixel_x, pixel_y), marker_buf(work_value) ELSE PSET (pixel_x, pixel_y), g_tilemap(work_value, player_frame)   
  NEXT pixel_x                                              
NEXT pixel_y                                                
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
cursor_shape = 10                                          
PUT (g_cell_scr_x(2), g_cell_scr_y(2)), g_screen_tiles(1, 2), PSET   
SOUND 5000, .5                                               
IF g_mouse_right <> 0 THEN GOTO pik_after_clock                  
update_clock_line                                        
pik_after_clock:
pik_text_block: text_block_mode3 cursor_y, cursor_x, g_mouse_left, g_mouse_right   
cursor_hit_x = cursor_x + 8                          
cursor_hit_y = cursor_y + 8                            
clear_window_clock                                           
FOR look_row = 1 TO 11                                          
    FOR look_col = 1 TO 11                                      
        IF (g_mouse_right OR g_mouse_left) AND g_cell_x(look_col) <= cursor_hit_x AND g_cell_x(look_col) + 15 >= cursor_hit_x AND g_cell_y(look_row) <= cursor_hit_y AND g_cell_y(look_row) + 15 >= cursor_hit_y THEN GOTO pik_found   
    NEXT look_col, look_row                                        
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
look_x = look_col + g_view_center_x - 1                          
look_y = look_row + g_view_center_y - 1                          
look_code = dir_grid(look_col, look_row)                                 
IF look_x = 125 AND look_y = 994 THEN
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
IF look_x = 828 AND look_y = 185 THEN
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
IF look_code = 297 OR look_code = 298 THEN
    CLOSE #9                                                 
    CLOSE #10                                                
    CLOSE #11                                                
    OPEN "LOOKSNGX.DAT" FOR RANDOM AS #9 LEN = 2             
    OPEN "LOOKSNGY.DAT" FOR RANDOM AS #10 LEN = 2            
    OPEN "LOOKSIGN.DAT" FOR RANDOM AS #11 LEN = 42           
    FOR look_col = 1 TO 200                                      
        GET #9, look_col, sign_x                                                  
        GET #10, look_col, sign_y                                                 
        GET #11, look_col, sign_text$                                                
        IF sign_x = look_x AND sign_y = look_y THEN                               
            show_hint_line                                                    
            PRINT sign_text$;                                                     
            update_clock_line                                                 
            update_clock_line                                                 
            PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET
            CLOSE #9                                                          
            CLOSE #10                                                         
            CLOSE #11                                                         
            RETURN                                                            
        END IF
    NEXT look_col
END IF
IF look_x = 836 AND look_y = 994 THEN                                           
    show_hint_line                                                            
    COLOR 19                                                                  
    PRINT "King Eldor?! I must talk to him!";                                 
    update_clock_line                                                         
    update_clock_line                                                         
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET        
    RETURN                                                                    
END IF
IF look_col = 6 AND look_row = 6 THEN                                               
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
IF look_code > 401 THEN                                                           
    show_hint_line                                                            
    COLOR 19                                                                  
    PRINT "A monstrosity like I've never seen!";                              
    update_clock_line                                                         
    update_clock_line                                                         
    PUT (g_cell_scr_x(1), g_cell_scr_y(1)), g_screen_tiles(1, 1), PSET        
    RETURN                                                                    
END IF
GET #2, look_code, key_press$                                                         
key_press$ = RTRIM$(key_press$)                                                       
show_hint_line                                                                
COLOR 19                                                                      
PRINT key_press$; " ";                                                            
IF look_code = 123 THEN                                                           
    SLEEP 2                                                                   
    show_hint_line                                                            
    COLOR 200                                                                 
    PRINT "Oh, shut up!";                                                     
    SLEEP 2                                                                   
    show_hint_line                                                            
END IF
IF look_code = 117 OR look_code = 118 OR look_code = 119 THEN                             
    update_clock_text                                                       
    PRINT "The time is "; clock_text$; "  ";                                     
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
    FOR bsf_j = brightness! - 7 TO brightness! + 8   
        FOR bsf_k = gold! - 7 TO gold! + 8 
            bsf_c = bsf_c + 1                           
            sprite_buf(bsf_c) = POINT(bsf_k, bsf_j) 
        NEXT bsf_k                                      
    NEXT bsf_j                                          
    bsf_c = 0                                          
    FOR bsf_j = brightness! - 7 TO brightness! + 8   
        FOR bsf_k = gold! - 7 TO gold! + 8 
            bsf_c = bsf_c + 1                           
            IF boom_frames(bsf_c, g_shot_frame) <> 83 THEN PSET (bsf_k, bsf_j), boom_frames(bsf_c, g_shot_frame) 
        NEXT bsf_k                                      
    NEXT bsf_j                                          
    SOUND 3000, 0.1                                     
    SOUND 50, 0.1                                       
    update_status_line                                  
    bsf_c = 0                                          
    FOR bsf_j = brightness! - 7 TO brightness! + 8   
        FOR bsf_k = gold! - 7 TO gold! + 8 
            bsf_c = bsf_c + 1                           
            PSET (bsf_k, bsf_j), sprite_buf(bsf_c)  
        NEXT bsf_k                                      
    NEXT bsf_j                                          
END SUB

SUB prepare_view_bases ()                              ' 0x03830
    map_col = scan_x&                             
    map_row = scan_y&                            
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
    FOR box_record = 1 TO 1000                     
        GET #9, box_record, box_x         
        GET #10, box_record, box_y        
        GET #11, box_record, pv_s$                 
        IF map_col = box_x AND map_row = box_y THEN 
            SOUND 1000, .5                              
            GOTO pv_found                               
        END IF
    NEXT box_record                                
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
                    GET #12, pv_m, box_sprite(pv_m, 1)   
                NEXT pv_m                              
                CLOSE #12                              
                PUT (g_wx_c(pv_i), g_wy_c(pv_j)), box_sprite(1, 1), PSET 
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
    FOR i = 1 TO clock_hour                            
        READ s$                                        
    NEXT i                                             
    s$ = "SCREEN" + s$ + ".PLT"                     
    DEF SEG = VARSEG(palette_buffer(0))                     
     BLOAD s$, VARPTR(palette_buffer(0))                     
    palette_ptr = 0                                          
    DEF SEG = VARSEG(palette_buffer(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(palette_ptr)                         
        OUT &H3C9, PEEK(palette_ptr + 1)                     
        OUT &H3C9, PEEK(palette_ptr + 2)                     
        palette_ptr = palette_ptr + 3                              
    NEXT j                                             
    DEF SEG                                            
END SUB

SUB redraw_status_window ()                            ' 0x03F89
    IF step_speed = 0 THEN EXIT SUB             
    FOR i = 1 TO step_speed                     
        clear_window_clock                             
    NEXT i                                             
END SUB                                                

SUB update_status_line ()                              ' 0x03FCC
    step_t = TIMER                                         
usl_wait:
    IF TIMER < 5.0! THEN EXIT SUB                      
    IF TIMER < step_t + 0.01! THEN GOTO usl_wait           
END SUB                                                

SUB update_clock_line ()                               ' 0x04032
    step_t = TIMER                                         
ucl_wait:
    IF TIMER >= step_t + 0.2! OR TIMER < 5.0! THEN EXIT SUB   
    GOTO ucl_wait                                      
END SUB                                                

SUB title_logo ()                                      ' 0x04098 (BLOAD "TITL.PLT"/"TITL.BLD")
    DEF SEG = VARSEG(palette_buffer(0))                     
    BLOAD "TITL.PLT", VARPTR(palette_buffer(0))             
    idx = 0                                            
    DEF SEG = VARSEG(palette_buffer(0))                     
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
    IF mood_name$ = "DARK" OR mood_name$ = "RED" THEN EXIT SUB  
    DEF SEG = VARSEG(palette_buffer(0))                     
    idx = 0                                            
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx) * brightness!                 
        OUT &H3C9, PEEK(idx + 1) * brightness!             
        OUT &H3C9, PEEK(idx + 2) * brightness!             
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
END SUB                                                

SUB init_ui_table ()                                   ' 0x04240
    dialog_reply$ = "N"                                 
    found_count = 0                               
    FOR ui_col = 1 TO 4                               
    FOR ui_row = 1 TO 4                               
    IF g_buf_a$(ui_col, ui_row) = item_name$ THEN   
        dialog_reply$ = "Y"                             
        found_count = found_count + 1         
        ui_col_sv = ui_col                            
        ui_row_sv = ui_row                            
    END IF
    NEXT ui_row                                       
    NEXT ui_col                                       
    ui_col = ui_col_sv                                
    ui_row = ui_row_sv                                
END SUB                                               

SUB scan_map_cells ()                                  ' 0x042CB
    FOR map_row = 1 TO 11                             
    FOR map_col = 1 TO 11                             
    IF map_col = 6 AND map_row = 6 THEN GOTO smc_skip 
    PUT (g_cell_x(map_col), g_cell_y(map_row)), g_tile(1, g_map(map_col, map_row)), PSET 
    smc_skip:
    NEXT map_col                                      
    NEXT map_row                                      
END SUB                                               

SUB update_clock_text ()                             ' 0x0436C
    RESTORE anim_ph_a                                  
    FOR i = 1 TO clock_hour                            
        READ s1$, s2$                                  
    NEXT i                                             
    RESTORE anim_ph_b                                  
    FOR i = 1 TO clock_minute + 1                      
        READ s3$                                       
    NEXT i                                             
    clock_text$ = s1$ + ":" + s3$ + " " + s2$ + " "      
END SUB                                                

SUB update_accent_colors ()                               ' 0x0441D
    IF accent_dir_a = 1 THEN accent_step_a = accent_step_a + 1   
    IF accent_dir_a = 2 THEN accent_step_a = accent_step_a - 1   
    IF accent_step_a > 27 THEN accent_step_a = 27: accent_dir_a = 2   
    IF accent_step_a < 1 THEN accent_step_a = 1: accent_dir_a = 1   
    PALETTE 3, accent_table_a&(accent_step_a)              
    IF accent_dir_b = 1 THEN accent_step_b = accent_step_b + 1   
    IF accent_dir_b = 2 THEN accent_step_b = accent_step_b - 1   
    IF accent_step_b > 23 THEN accent_step_b = 23: accent_dir_b = 2   
    IF accent_step_b < 1 THEN accent_step_b = 1: accent_dir_b = 1   
    PALETTE 2, accent_table_b&(accent_step_b)              
END SUB                                                

SUB shift_text_block_fwd ()                            ' 0x044DD
    CLOSE #2                                           
    tmp$ = "DAVE" + RIGHT$(STR$(gm_face), 1)      
    OPEN tmp$ FOR RANDOM AS #2 LEN = 2              
    FOR i = 1 TO 1710                                  
        GET #2, i, portrait_buf(i)                        
    NEXT i                                             
    CLOSE #2                                           
    portrait_y = 17                                
    PUT (238, portrait_y + 1), portrait_buf(1), PSET 
END SUB                                                


SUB page_a ()                                          ' 0x04591
    GOSUB show_hint_line_a                             
    COLOR 50                                           
    PRINT "GMASTER: "                                  
    COLOR 138                                          
    PRINT "STR"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(attack_gm),LEN(STR$(attack_gm))-1);" "   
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
    FOR dcb_i = 1 TO batch_size                     
        IF world_x(dcb_i) = 0 AND world_y(dcb_i) = 0 THEN GOTO dcb_next  
        dcb_r& = world_x(dcb_i)                        
        dcb_c& = world_y(dcb_i)                        
        dcb_x = world_x(dcb_i) - g_view_center_x + 1   
        dcb_y = world_y(dcb_i) - g_view_center_y + 1   
        dcb_off& = (dcb_c& - 1) * 1024 + dcb_r&        
        GET #5, dcb_off&, dcb_val                      
        PUT #1, dcb_off&, dcb_val                      
        IF g_player_dead = 1 THEN GOTO dcb_next           
        IF world_x(dcb_i) > g_view_center_x - 1 AND world_x(dcb_i) < g_view_center_x + 11 AND world_y(dcb_i) > g_view_center_y - 1 AND world_y(dcb_i) < g_view_center_y + 11 THEN  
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
    flee_timer = 0                                  
    FOR dcb_i = 1 TO 7                                 
        g_mon_kind(dcb_i) = 0                          
        world_x(dcb_i) = 0                             
        world_y(dcb_i) = 0                             
        g_mon_hp(dcb_i) = 0                            
        g_mon_dmg(dcb_i) = 0                           
    NEXT dcb_i                                         
    batch_size = 0                                  
    show_hint_line                                     
    IF g_player_dead = 0 THEN                             
        COLOR 200                                      
        PRINT "Monsters have fled, Guildmaster!"       
        hint_counter = 0                              
    END IF
    SLEEP 1                                            
    show_hint_line                                     
    IF gm_face <> 8 THEN GOTO dcb_skip1             
    gm_face = 1                                     
    CLOSE #2                                           
    shift_text_block_fwd                               
dcb_skip1:
    IF losi_face <> 8 THEN EXIT SUB                   
    losi_face = 1                                     
    CLOSE #2                                           
    shift_text_block_back                              
END SUB                                                

SUB shift_text_block_back ()                           ' 0x04CFD
    CLOSE #2                                           
    tmp$ = "LOSI" + RIGHT$(STR$(losi_face), 1)      
    OPEN tmp$ FOR RANDOM AS #2 LEN = 2              
    FOR i = 1 TO 1710                                  
        GET #2, i, portrait_buf(i)                        
    NEXT i                                             
    CLOSE #2                                           
    portrait_y = 102                               
    PUT (238, portrait_y + 1), portrait_buf(1), PSET 
END SUB                                                


SUB draw_map_view ()                                   ' 0x04DB1
    companion_cell = 401                                  
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    PUT #1, map_offset&, view_cell_code             
    IF g_view_center_x - 1 < g_view_cell_x AND g_view_center_x + 11 > g_view_cell_x AND g_view_center_y - 1 < g_view_cell_y AND g_view_center_y + 11 > g_view_cell_y THEN  
        g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
        g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
        g_map(g_view_cell_src_x, g_view_cell_src_y) = view_cell_code  
    END IF
    IF raft_view = 1 THEN GOTO dmv_skip_gosubs      
    IF g_view_cell_x < g_marker_frame_x AND g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_54f3  
    IF g_view_cell_x > g_marker_frame_x AND g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_5482  
    IF g_view_cell_x < g_marker_frame_x AND g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_5411  
    IF g_view_cell_x > g_marker_frame_x AND g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_5564  
    IF g_view_cell_x < g_marker_frame_x THEN GOSUB dmv_gosub_526d  
    IF g_view_cell_x > g_marker_frame_x THEN GOSUB dmv_gosub_52d6  
    IF g_view_cell_y < g_marker_frame_y THEN GOSUB dmv_gosub_53a8  
    IF g_view_cell_y > g_marker_frame_y THEN GOSUB dmv_gosub_533f  
dmv_skip_gosubs:
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    GET #1, map_offset&, view_cell_code             
    FOR dmv_i = 1 TO 130                               
        g_tile(dmv_i, companion_cell) = g_move_tiles(dmv_i, step_frame_tile)  
    NEXT dmv_i                                         
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR dmv_j = 3 TO 130                               
        strip_index = strip_index + 2        
        strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(dmv_j, companion_cell)))  
        strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(dmv_j, companion_cell)) + 1)  
    NEXT dmv_j                                         
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, view_cell_code))        
    FOR dmv_j = 3 TO 130                               
        strip_index = strip_index + 2        
        strip_buf_b(strip_index) = PEEK(VARPTR(g_tile(dmv_j, view_cell_code)))  
        strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(dmv_j, view_cell_code)) + 1)  
    NEXT dmv_j                                         
    DEF SEG                                            
    FOR dmv_j = 1 TO 256                               
        IF strip_buf_a(dmv_j) = 83 THEN strip_buf_a(dmv_j) = strip_buf_b(dmv_j)  
    NEXT dmv_j                                         
    dmv_j = 2                                          
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR strip_index = 1 TO 255 STEP 2             
        dmv_j = dmv_j + 1                              
        POKE VARPTR(g_tile(dmv_j, companion_cell)), strip_buf_a(strip_index)  
        POKE VARPTR(g_tile(dmv_j, companion_cell)) + 1, strip_buf_a(strip_index + 1)  
    NEXT strip_index                              
    DEF SEG                                            
    IF g_view_center_x - 1 < g_view_cell_x AND g_view_center_x + 11 > g_view_cell_x AND g_view_center_y - 1 < g_view_cell_y AND g_view_center_y + 11 > g_view_cell_y THEN  
        g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
        g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
        g_map(g_view_cell_src_x, g_view_cell_src_y) = companion_cell  
        PUT #1, map_offset&, companion_cell            
    END IF
    EXIT SUB                                           
dmv_gosub_526d:
    g_view_cell_x = g_view_cell_x + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    step_frame_right = step_frame_right + 1              
    IF step_frame_right > 4 THEN step_frame_right = 1    
    step_frame_tile = step_frame_right               
    RETURN                                             
dmv_gosub_52d6:
    g_view_cell_x = g_view_cell_x - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    step_frame_left = step_frame_left + 1            
    IF step_frame_left > 8 THEN step_frame_left = 5  
    step_frame_tile = step_frame_left              
    RETURN                                             
dmv_gosub_533f:
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_y = g_view_cell_y + 1   
    step_frame_up = step_frame_up + 1              
    IF step_frame_up > 16 THEN step_frame_up = 13  
    step_frame_tile = step_frame_up               
    RETURN                                             
dmv_gosub_53a8:
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_y = g_view_cell_y - 1   
    step_frame_down = step_frame_down + 1              
    IF step_frame_down > 12 THEN step_frame_down = 9   
    step_frame_tile = step_frame_down               
    RETURN                                             
dmv_gosub_5411:
    g_view_cell_x = g_view_cell_x + 1                  
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    g_view_cell_y = g_view_cell_y + 1              
    step_frame_up = step_frame_up + 1              
    IF step_frame_up > 16 THEN step_frame_up = 13  
    step_frame_tile = step_frame_up               
    RETURN                                             
dmv_gosub_5482:
    g_view_cell_x = g_view_cell_x - 1                  
    g_view_cell_y = g_view_cell_y - 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    g_view_cell_y = g_view_cell_y + 1              
    step_frame_up = step_frame_up + 1              
    IF step_frame_up > 16 THEN step_frame_up = 13  
    step_frame_tile = step_frame_up               
    RETURN                                             
dmv_gosub_54f3:
    g_view_cell_x = g_view_cell_x + 1                  
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x - 1   
    g_view_cell_y = g_view_cell_y - 1              
    step_frame_down = step_frame_down + 1              
    IF step_frame_down > 12 THEN step_frame_down = 9   
    step_frame_tile = step_frame_down               
    RETURN                                             
dmv_gosub_5564:
    g_view_cell_x = g_view_cell_x - 1                  
    g_view_cell_y = g_view_cell_y + 1                  
    dmv_a = g_view_cell_x - g_view_center_x + 1        
    dmv_b = g_view_cell_y - g_view_center_y + 1        
    dmv_c = g_move_tiles(dmv_a, dmv_b)                 
    IF (g_view_target_x = g_view_cell_x AND g_view_target_y = g_view_cell_y) OR dmv_c > 401 THEN g_view_cell_x = g_view_cell_x + 1   
    g_view_cell_y = g_view_cell_y - 1              
    step_frame_down = step_frame_down + 1              
    IF step_frame_down > 12 THEN step_frame_down = 9   
    step_frame_tile = step_frame_down               
    RETURN                                             
END SUB


SUB page_b ()                                          ' 0x055E0
    GOSUB show_hint_line_b                             
    COLOR 50                                           
    PRINT "LOSI: "                                      
    COLOR 138                                          
    PRINT "STR"                                        
    COLOR 79                                           
    PRINT RIGHT$(STR$(attack_losi),LEN(STR$(attack_losi))-1);" "   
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
    DEF SEG = VARSEG(palette_buffer(0))                     
    BLOAD "SCREENMG.PLT", VARPTR(palette_buffer(0))         
    idx = 0                                            
    DEF SEG = VARSEG(palette_buffer(0))                     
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
    GET (1, 1)-(16, 16), monster_sprite1(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite2(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite3(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite4(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite5(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite6(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite7(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite8(1, 1)                  
    GET (1, 1)-(16, 16), monster_sprite9(1, 1)                  
    RESTORE rp_data                                    
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite1(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite2(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite3(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite4(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite5(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite6(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite7(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite8(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
    FOR rp_i = 1 TO 8                                  
        READ rp_name$                                  
        CLOSE #4                                       
        OPEN rp_name$ FOR RANDOM AS #4 LEN = 2         
        FOR rp_j = 1 TO 130                            
            PUT #4, rp_j, monster_sprite9(rp_j, rp_i)           
        NEXT rp_j                                      
    NEXT rp_i                                          
    CLOSE #4                                           
END SUB

SUB dialog_frame (d, c, b, a)                          ' 0x05EB7
    read_crt_pair raw_mouse_x, raw_mouse_y                         
    mouse_mode = raw_mouse_x                                      
    IF mouse_mode = 0 THEN                                  
        d = d - 8                                      
        c = c - 8                                      
        b = b - 8                                      
        a = a - 8                                      
    ELSEIF mouse_mode = 1 OR mouse_mode = 7 OR mouse_mode = 13 THEN   
        c = c * 2                                      
        a = a * 2                                      
df_lbl:
    ELSEIF mouse_mode = 2 OR mouse_mode = 3 OR mouse_mode = 4 OR mouse_mode = 8 OR mouse_mode = 9 OR mouse_mode = 10 OR mouse_mode = 11 OR mouse_mode = 12 THEN   
        GOTO df_next                                   
    END IF
df_next:
    block7_row = 7: block7_col = 0: draw_text_block block7_row, block7_col, c, a   
    block8_row = 8: block8_col = 0: draw_text_block block8_row, block8_col, d, b   
END SUB

SUB draw_text_block (a, b, c, d)                       ' 0x05FA3
    IF mouse_ready = 0 THEN                                  
        DEF SEG = 0                                    
        int33_seg& = 256& * PEEK(&HCF) + PEEK(&HCE)        
        int33_off& = 256& * PEEK(&HCD) + PEEK(&HCC)        
        DEF SEG = int33_seg&                               
        IF (int33_seg& = 0 AND int33_off& = 0) OR PEEK(int33_off&) = &HCF THEN   
            mouse_active = 0                                  
            mouse_ready = -1                                 
            DEF SEG                                    
        END IF
    END IF
dtb_check_state:
    IF mouse_active = 0 AND mouse_ready = -1 THEN                   
        EXIT SUB                                       
    END IF
    int_ax = a                                          
    int_bx = b                                          
    int_cx = c                                          
    int_dx = d                                          
    int_num = &H33                                       
    CALL INTERRUPT(int_num, int_ax, int_ax)
    a = int_ax                                          
    b = int_bx                                          
    c = int_cx                                          
    d = int_dx                                          
    IF mouse_ready <> 0 THEN                                 
        EXIT SUB                                       
    END IF
    IF a AND NOT mouse_ready THEN                            
        mouse_active = -1                                     
        DEF SEG                                        
    END IF
dtb_set_state:
    mouse_ready = -1                                         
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
    block3_row = 3                                          
    draw_text_block block3_row, mouse_flags, c, d                 
    read_crt_pair raw_btn_x, raw_btn_y                          
    mouse_mode2 = raw_btn_x                                       
    IF mouse_mode2 = 0 THEN                                   
        d = d/8 + 1                                     
        c = c/8 + 1                                     
    ELSEIF mouse_mode2 = 1 OR mouse_mode2 = 7 OR mouse_mode2 = 13 THEN   
        c = c/2                                         
tb3_lbl:
    ELSEIF mouse_mode2 = 2 OR mouse_mode2 = 3 OR mouse_mode2 = 4 OR mouse_mode2 = 8 OR mouse_mode2 = 9 OR mouse_mode2 = 10 OR mouse_mode2 = 11 OR mouse_mode2 = 12 THEN  
        GOTO tb3_next                                   
    END IF
tb3_next:
    IF mouse_flags AND 1 THEN                                 
        b = -1                                          
    ELSE                                                
        b = 0                                           
    END IF
    IF mouse_flags AND 2 THEN                                 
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
    IF world_x(fs_rnd) > g_view_center_x - 1 AND world_x(fs_rnd) < g_view_center_x + 11 AND world_y(fs_rnd) > g_view_center_y - 1 AND world_y(fs_rnd) < g_view_center_y + 11 THEN   
        rw_x = world_x(fs_rnd) - g_view_center_x + 1   
        rw_y = world_y(fs_rnd) - g_view_center_y + 1   
        GOSUB redraw_window_handler                    
        EXIT SUB                                       
    END IF
    EXIT SUB                                           
redraw_window_handler:
    clear_window_clock                                 
    rw_mx& = world_x(fs_rnd)                           
    rw_my& = world_y(fs_rnd)                           
    rw_vx = rw_x                                       
    rw_vy = rw_y                                       
    ON INT(RND(1) * 4 + 1) GOTO rw_dir_assign, rw_retry, rw_retry, rw_retry   
rw_retry:
    ON INT(RND(1) * 4 + 1) GOTO rw_c1, rw_c2, rw_c3, rw_c4   
rw_c1:
    IF world_x(fs_rnd) < g_view_target_x THEN          
        rw_dir = 1                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c2:
    IF world_x(fs_rnd) > g_view_target_x THEN          
        rw_dir = 2                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c3:
    IF world_y(fs_rnd) > g_view_target_y THEN          
        rw_dir = 3                                     
        GOTO rw_dir_done                               
    END IF
    IF INT(RND(1) * 3 + 1) > 1 THEN GOTO rw_retry
rw_c4:
    IF world_y(fs_rnd) < g_view_target_y THEN          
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
        IF rw_kind = 1 THEN g_tile(rw_i, rw_tile) = monster_sprite1(rw_i, rw_delta)
        IF rw_kind = 2 THEN g_tile(rw_i, rw_tile) = monster_sprite2(rw_i, rw_delta)
        IF rw_kind = 3 THEN g_tile(rw_i, rw_tile) = monster_sprite3(rw_i, rw_delta)
        IF rw_kind = 4 THEN g_tile(rw_i, rw_tile) = monster_sprite4(rw_i, rw_delta)
        IF rw_kind = 5 THEN g_tile(rw_i, rw_tile) = monster_sprite5(rw_i, rw_delta)
        IF rw_kind = 6 THEN g_tile(rw_i, rw_tile) = monster_sprite6(rw_i, rw_delta)
        IF rw_kind = 7 THEN g_tile(rw_i, rw_tile) = monster_sprite7(rw_i, rw_delta)
        IF rw_kind = 8 THEN g_tile(rw_i, rw_tile) = monster_sprite8(rw_i, rw_delta)
        IF rw_kind = 9 THEN g_tile(rw_i, rw_tile) = monster_sprite9(rw_i, rw_delta)
    NEXT rw_i                                          
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, rw_tile))               
    FOR rw_i = 3 TO 130                                
        strip_index = strip_index + 2        
        strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(rw_i, rw_tile)))       
        strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(rw_i, rw_tile)) + 1)   
    NEXT rw_i                                          
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, rw_tile2))              
    FOR rw_i = 3 TO 130                                
        strip_index = strip_index + 2        
        strip_buf_b(strip_index) = PEEK(VARPTR(g_tile(rw_i, rw_tile2)))      
        strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(rw_i, rw_tile2)) + 1)  
    NEXT rw_i                                          
    DEF SEG                                            
    FOR rw_i = 1 TO 256                                
        IF strip_buf_a(rw_i) = 83 THEN strip_buf_a(rw_i) = strip_buf_b(rw_i)
    NEXT rw_i                                          
    rw_i = 2                                           
    DEF SEG = VARSEG(g_tile(1, rw_tile))               
    FOR strip_index = 1 TO 255 STEP 2             
        rw_i = rw_i + 1                                
        POKE VARPTR(g_tile(rw_i, rw_tile)), strip_buf_a(strip_index)        
        POKE VARPTR(g_tile(rw_i, rw_tile)) + 1, strip_buf_a(strip_index + 1)   
    NEXT strip_index                              
    DEF SEG                                            
    clear_window_clock                                 
    rw_cx& = world_x(fs_rnd)                           
    rw_cy& = world_y(fs_rnd)                           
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
    IF g_gm_hp < 40 THEN gm_face = 3             
    IF g_gm_hp < 25 THEN gm_face = 4             
    IF g_gm_hp < 15 THEN gm_face = 5             
    IF g_gm_hp <= 0 THEN gm_face = 6             
    CLOSE 2                                            
    shift_text_block_fwd                               
    IF g_gm_hp <= 0 THEN SLEEP 2: g_player_dead = 1    
rw_put6:
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
    rw_tile = 0                                        
    FOR rw_py = 89 TO 104                              
        FOR rw_px = 89 TO 104                          
            rw_tile = rw_tile + 1                      
            IF g_tilemap(rw_tile, player_frame) = 83 THEN marker_buf(rw_tile) = POINT(rw_px, rw_py) ELSE marker_buf(rw_tile) = g_tilemap(rw_tile, player_frame)   
        NEXT rw_px                                     
    NEXT rw_py                                         
    rw_tile = 0                                        
    FOR rw_py = 89 TO 104                              
        FOR rw_px = 89 TO 104                          
            rw_tile = rw_tile + 1                      
            IF g_tilemap(rw_tile, player_frame) = 83 THEN PSET (rw_px, rw_py), marker_buf(rw_tile) ELSE PSET (rw_px, rw_py), g_tilemap(rw_tile, player_frame)   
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
    IF g_losi_hp < 40 THEN losi_face = 3             
    IF g_losi_hp < 25 THEN losi_face = 4             
    IF g_losi_hp < 15 THEN losi_face = 5             
    IF g_losi_hp <= 0 THEN losi_face = 6             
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
    IF (world_x(fs_rnd) + 1 = g_view_target_x) AND (world_y(fs_rnd) = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x + 1, rw_y)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(kWalkCells, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(kNagaCells, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        world_x(fs_rnd) = world_x(fs_rnd) + 1          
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
    IF (world_x(fs_rnd) - 1 = g_view_target_x) AND (world_y(fs_rnd) = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x - 1, rw_y)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(kWalkCells, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(kNagaCells, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        world_x(fs_rnd) = world_x(fs_rnd) - 1          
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
    IF (world_x(fs_rnd) = g_view_target_x) AND (world_y(fs_rnd) - 1 = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x, rw_y - 1)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(kWalkCells, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(kNagaCells, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        world_y(fs_rnd) = world_y(fs_rnd) - 1          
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
    IF (world_x(fs_rnd) = g_view_target_x) AND (world_y(fs_rnd) + 1 = g_view_target_y) THEN rw_resp$ = "NO": RETURN   
    rw_tile2 = g_map(rw_x, rw_y + 1)                   
    rw_kind = g_mon_kind(fs_rnd)                       
    rw_kind2 = rw_kind                                 
    rw_tile3 = rw_tile2                                
    IF (rw_kind2 < 9 AND INSTR(kWalkCells, STR$(rw_tile3) + " ")) OR (rw_kind2 = 9 AND INSTR(kNagaCells, STR$(rw_tile3) + " ")) THEN   
        rw_resp$ = "YES"                               
        world_y(fs_rnd) = world_y(fs_rnd) + 1          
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
    GET (cursor_x, cursor_y)-(cursor_x + 13, cursor_y + 13), cursor_buf(1)   
    ON cursor_shape GOSUB s2h_1, s2h_2, s2h_3, s2h_4, s2h_5, s2h_6, s2h_7, s2h_8, s2h_9, s2h_10   
    cursor_blink = cursor_blink + 1                        
    IF cursor_blink > 32000 THEN cursor_blink = 1          
    IF cursor_blink / 2 = INT(cursor_blink / 2) THEN GOTO cwc_put   
cwc_wait:
    step_t = TIMER                                         
    IF TIMER >= step_t + 0.01! OR TIMER < 5.0! THEN GOTO cwc_put   
    GOTO cwc_wait                                      
cwc_put:
    PUT (cursor_x, cursor_y), cursor_buf(1), PSET   
    EXIT SUB                                             
    EXIT SUB                                               
screen2_handler:
s2h_1:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+4, cursor_y+8)-(cursor_x+12, cursor_y+8), s2h_c   
LINE (cursor_x+4, cursor_y+7)-(cursor_x+12, cursor_y+7), s2h_c   
LINE (cursor_x+8, cursor_y+4)-(cursor_x+12, cursor_y+8), s2h_c   
LINE (cursor_x+8, cursor_y+3)-(cursor_x+12, cursor_y+7), s2h_c   
LINE (cursor_x+8, cursor_y+12)-(cursor_x+12, cursor_y+8), s2h_c  
LINE (cursor_x+8, cursor_y+11)-(cursor_x+12, cursor_y+7), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_2:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+4, cursor_y+8)-(cursor_x+12, cursor_y+8), s2h_c   
LINE (cursor_x+4, cursor_y+7)-(cursor_x+12, cursor_y+7), s2h_c   
LINE (cursor_x+8, cursor_y+4)-(cursor_x+4, cursor_y+8), s2h_c    
LINE (cursor_x+8, cursor_y+3)-(cursor_x+4, cursor_y+7), s2h_c    
LINE (cursor_x+8, cursor_y+11)-(cursor_x+4, cursor_y+7), s2h_c   
LINE (cursor_x+8, cursor_y+12)-(cursor_x+4, cursor_y+8), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_3:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+8, cursor_y+4)-(cursor_x+8, cursor_y+12), s2h_c   
LINE (cursor_x+7, cursor_y+4)-(cursor_x+7, cursor_y+12), s2h_c   
LINE (cursor_x+4, cursor_y+8)-(cursor_x+8, cursor_y+4), s2h_c    
LINE (cursor_x+3, cursor_y+8)-(cursor_x+7, cursor_y+4), s2h_c    
LINE (cursor_x+11, cursor_y+8)-(cursor_x+7, cursor_y+4), s2h_c   
LINE (cursor_x+12, cursor_y+8)-(cursor_x+8, cursor_y+4), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_4:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+8, cursor_y+4)-(cursor_x+8, cursor_y+12), s2h_c   
LINE (cursor_x+7, cursor_y+4)-(cursor_x+7, cursor_y+12), s2h_c   
LINE (cursor_x+4, cursor_y+8)-(cursor_x+8, cursor_y+12), s2h_c   
LINE (cursor_x+3, cursor_y+8)-(cursor_x+7, cursor_y+12), s2h_c   
LINE (cursor_x+11, cursor_y+8)-(cursor_x+7, cursor_y+12), s2h_c  
LINE (cursor_x+12, cursor_y+8)-(cursor_x+8, cursor_y+12), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_5:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+4, cursor_y+4)-(cursor_x+12, cursor_y+12), s2h_c  
LINE (cursor_x+4, cursor_y+4)-(cursor_x+4, cursor_y+8), s2h_c    
LINE (cursor_x+4, cursor_y+4)-(cursor_x+8, cursor_y+4), s2h_c    
NEXT s2h_i                                                  
RETURN                                                      
s2h_6:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+12, cursor_y+4)-(cursor_x+4, cursor_y+12), s2h_c   
LINE (cursor_x+8, cursor_y+4)-(cursor_x+12, cursor_y+4), s2h_c    
LINE (cursor_x+12, cursor_y+4)-(cursor_x+12, cursor_y+8), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_7:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+4, cursor_y+12)-(cursor_x+12, cursor_y+4), s2h_c   
LINE (cursor_x+4, cursor_y+8)-(cursor_x+4, cursor_y+12), s2h_c    
LINE (cursor_x+4, cursor_y+12)-(cursor_x+8, cursor_y+12), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_8:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+4, cursor_y+4)-(cursor_x+12, cursor_y+12), s2h_c   
LINE (cursor_x+8, cursor_y+12)-(cursor_x+12, cursor_y+12), s2h_c  
LINE (cursor_x+12, cursor_y+8)-(cursor_x+12, cursor_y+12), s2h_c  
NEXT s2h_i                                                  
RETURN                                                      
s2h_9:
FOR s2h_i = 1 TO 6                                          
s2h_c = INT(RND(1) * 255)                                      
LINE (cursor_x+6, cursor_y+6)-(cursor_x+10, cursor_y+10), s2h_c   
LINE (cursor_x+10, cursor_y+6)-(cursor_x+6, cursor_y+10), s2h_c   
NEXT s2h_i                                                  
RETURN                                                      
s2h_10:
FOR s2h_i = 1 TO 12                                         
s2h_c = INT(RND(1) * 255)                                      
FOR s2h_j = 1 TO 3                                          
CIRCLE (cursor_x+8, cursor_y+8), s2h_j, s2h_c      
NEXT s2h_j                                                  
NEXT s2h_i                                                  
RETURN                                                      
END SUB                                                     

SUB get_desc_a58_elem0_alt ()                          ' 0x088CB
    DEF SEG = VARSEG(palette_buffer(0))                     
    BLOAD "SCREENU3.PLT", VARPTR(palette_buffer(0))         
    idx = 0                                            
    DEF SEG = VARSEG(palette_buffer(0))                     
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
            IF sgm_v = 1 THEN PUT (sgm_x, sgm_y), backdrop_tiles(1, 0), PSET   
            IF sgm_v = 2 THEN PUT (sgm_x, sgm_y), backdrop_tiles(1, 1), PSET   
            IF sgm_v = 3 THEN PUT (sgm_x, sgm_y), backdrop_tiles(1, 2), PSET   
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
    portrait_y = 102                               
    LINE (237, portrait_y)-(294, portrait_y + 62), 111, B   
    LINE (236, portrait_y - 1)-(295, portrait_y + 63), 109, B   
    LINE (235, portrait_y - 2)-(296, portrait_y + 64), 111, B   
    shift_text_block_back                              
    CLOSE #2                                           
    portrait_y = 17                                
    LINE (237, portrait_y)-(294, portrait_y + 62), 111, B   
    LINE (236, portrait_y - 1)-(295, portrait_y + 63), 109, B   
    LINE (235, portrait_y - 2)-(296, portrait_y + 64), 111, B   
    shift_text_block_fwd                               
    scan_map_cells                                     
    IF raft_view = 1 THEN                            
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, 9), PSET   
    ELSE                                               
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET   
    END IF
    cnt = 0                                            
    FOR y2 = 89 TO 104                                 
        FOR x2 = 89 TO 104                             
            cnt = cnt + 1                              
            IF g_tilemap(cnt, player_frame) <> 83 THEN PSET (x2, y2), g_tilemap(cnt, player_frame)   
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
    IF cnt > 0 AND mood_name$ <> "RED" THEN           
    mood_name$ = "RED"                                
    DEF SEG = VARSEG(palette_buffer(0))                     
    BLOAD "SCREENRD.PLT", VARPTR(palette_buffer(0))         
    idx = 0                                            
    DEF SEG = VARSEG(palette_buffer(0))                     
    FOR j = 0 TO 255                                   
        OUT &H3C8, j                                   
        OUT &H3C9, PEEK(idx)                           
        OUT &H3C9, PEEK(idx + 1)                       
        OUT &H3C9, PEEK(idx + 2)                       
        idx = idx + 3                                  
    NEXT j                                             
    DEF SEG                                            
    END IF
    IF cnt = 0 AND mood_name$ <> "DARK" THEN          
    mood_name$ = "DARK"                               
    DEF SEG = VARSEG(palette_buffer(0))                     
    BLOAD "SCREENDK.PLT", VARPTR(palette_buffer(0))         
    idx = 0                                            
    DEF SEG = VARSEG(palette_buffer(0))                     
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
    box_available = 0                                   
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
    PUT #11, box_record, pt_r$                    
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
    g_map(g_view_cell_src_x, g_view_cell_src_y) = view_cell_code  
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    PUT #1, map_offset&, view_cell_code             
    grid_row = 0                                       
    FOR scan_y& = g_view_center_y TO g_view_center_y + 10  
        grid_col = 0                                   
        grid_row = grid_row + 1                        
        FOR scan_x& = g_view_center_x TO g_view_center_x + 10  
            grid_col = grid_col + 1                    
            map_index& = (scan_y& - 1) * 1024 + scan_x&  
            GET #1, map_index&, g_map(grid_col, grid_row)  
        NEXT scan_x&                              
    NEXT scan_y&                                 
    IF view_dirty = 1 THEN view_dirty = 0             
    IF look_side = 1 THEN                        
        g_view_cell_x = g_view_target_x + 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF look_side = 2 THEN                        
        g_view_cell_x = g_view_target_x - 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF look_side = 3 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y - 1            
    END IF
    IF look_side = 4 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y + 1            
    END IF
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
    g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    GET #1, map_offset&, view_cell_code             
    FOR rvs_i = 1 TO 130                               
        g_tile(rvs_i, companion_cell) = g_move_tiles(rvs_i, step_frame_tile)  
    NEXT rvs_i                                         
    companion_cell = 401                                  
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR rvs_j = 3 TO 130                               
        strip_index = strip_index + 2        
        strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(rvs_j, companion_cell)))  
        strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(rvs_j, companion_cell)) + 1)  
    NEXT rvs_j                                         
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, view_cell_code))        
    FOR rvs_j = 3 TO 130                               
        strip_index = strip_index + 2        
        strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(rvs_j, view_cell_code)))  
        strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(rvs_j, view_cell_code)) + 1)  
    NEXT rvs_j                                         
    DEF SEG                                            
    FOR rvs_j = 1 TO 256                               
        IF strip_buf_a(rvs_j) = 83 THEN strip_buf_a(rvs_j) = strip_buf_b(rvs_j)  
    NEXT rvs_j                                         
    rvs_j = 2                                          
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR strip_index = 1 TO 255 STEP 2             
        rvs_j = rvs_j + 1                              
        POKE VARPTR(g_tile(rvs_j, companion_cell)), strip_buf_a(strip_index)  
        POKE VARPTR(g_tile(rvs_j, companion_cell)) + 1, strip_buf_a(strip_index + 1)  
    NEXT strip_index                              
    DEF SEG                                            
    g_map(g_view_cell_src_x, g_view_cell_src_y) = companion_cell  
    map_put_code = companion_cell                           
    PUT #1, map_offset&, map_put_code                 
    IF g_player_dead = 0 THEN                             
        PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET  
    END IF
    IF g_view_target_y > 768 AND mood_name$ = "NORM" THEN  
        count_cell_types                               
    END IF
    IF g_view_target_y <= 768 AND mood_name$ <> "NORM" THEN  
        mood_name$ = "NORM"                           
        anim_step_key_2efe                             
    END IF
    IF g_view_target_y > 768 AND mood_name$ <> "NORM" THEN  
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
            IF g_tilemap(rvs_j, player_frame) <> 83 THEN PSET (rvs_x, rvs_y), g_tilemap(rvs_j, player_frame)  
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
    look_side = 4                                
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
    view_dirty = 1                                     
    g_map(g_view_cell_src_x, g_view_cell_src_y) = view_cell_code  
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    PUT #1, map_offset&, view_cell_code             
    grid_row = 0                                       
    FOR scan_y& = g_view_center_y TO g_view_center_y + 10  
        grid_col = 0                                   
        grid_row = grid_row + 1                        
        FOR scan_x& = g_view_center_x TO g_view_center_x + 10  
            grid_col = grid_col + 1                    
            map_index& = (scan_y& - 1) * 1024 + scan_x&  
            GET #1, map_index&, g_map(grid_col, grid_row)  
        NEXT scan_x&                              
    NEXT scan_y&                                 
    IF view_dirty = 1 THEN view_dirty = 0             
    IF look_side = 1 THEN                        
        g_view_cell_x = g_view_target_x + 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF look_side = 2 THEN                        
        g_view_cell_x = g_view_target_x - 1            
        g_view_cell_y = g_view_target_y                
    END IF
    IF look_side = 3 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y - 1            
    END IF
    IF look_side = 4 THEN                        
        g_view_cell_x = g_view_target_x                
        g_view_cell_y = g_view_target_y + 1            
    END IF
    base_x& = g_view_cell_x                  
    base_y& = g_view_cell_y                   
    g_view_cell_src_x = g_view_cell_x - g_view_center_x + 1  
    g_view_cell_src_y = g_view_cell_y - g_view_center_y + 1  
    map_offset& = (base_y& - 1) * 1024 + base_x&  
    GET #1, map_offset&, view_cell_code             
    FOR pm_i = 1 TO 130                                
        g_tile(pm_i, companion_cell) = g_move_tiles(pm_i, step_frame_tile)  
    NEXT pm_i                                          
    companion_cell = 401                                  
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR pm_j = 3 TO 130                                
        strip_index = strip_index + 2        
        strip_buf_a(strip_index) = PEEK(VARPTR(g_tile(pm_j, companion_cell)))  
        strip_buf_a(strip_index + 1) = PEEK(VARPTR(g_tile(pm_j, companion_cell)) + 1)  
    NEXT pm_j                                          
    strip_index = -1                              
    DEF SEG = VARSEG(g_tile(1, view_cell_code))        
    FOR pm_j = 3 TO 130                                
        strip_index = strip_index + 2        
        strip_buf_b(strip_index) = PEEK(VARPTR(g_tile(pm_j, view_cell_code)))  
        strip_buf_b(strip_index + 1) = PEEK(VARPTR(g_tile(pm_j, view_cell_code)) + 1)  
    NEXT pm_j                                          
    DEF SEG                                            
    FOR pm_j = 1 TO 256                                
        IF strip_buf_a(pm_j) = 83 THEN strip_buf_a(pm_j) = strip_buf_b(pm_j)  
    NEXT pm_j                                          
    pm_j = 2                                           
    DEF SEG = VARSEG(g_tile(1, companion_cell))           
    FOR strip_index = 1 TO 255 STEP 2             
        pm_j = pm_j + 1                                
        POKE VARPTR(g_tile(pm_j, companion_cell)), strip_buf_a(strip_index)  
        POKE VARPTR(g_tile(pm_j, companion_cell)) + 1, strip_buf_a(strip_index + 1)  
    NEXT strip_index                              
    DEF SEG                                            
    g_map(g_view_cell_src_x, g_view_cell_src_y) = companion_cell  
    map_put_code = companion_cell                           
    PUT #1, map_offset&, map_put_code                 
    PUT (g_cell_x(6), g_cell_y(6)), g_tile(1, g_map(6, 6)), PSET  
    scan_map_cells                                     
    pm_j = 0                                           
    FOR pm_py = 89 TO 104                              
        FOR pm_px = 89 TO 104                          
            pm_j = pm_j + 1                            
            IF g_tilemap(pm_j, player_frame) <> 83 THEN PSET (pm_px, pm_py), g_tilemap(pm_j, player_frame)  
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
    view_recalc = 1                              
    view_dirty = 0                                     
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
            view_dirty = 1                             
            g_view_target_x = hd.hd_cx                 
            g_view_target_y = hd.hd_cy                 
            look_side = hd.hd_l                  
            g_view_center_x = g_view_target_x - 5      
            g_view_center_y = g_view_target_y - 5      
            view_recalc = 2                      
            EXIT SUB                                   
        END IF
    NEXT idx                                           
END SUB                                                

SUB anim_tick ()                                       ' 0x0A406
clock_minute = clock_minute + 1                    
g_frame_counter& = g_frame_counter& + 1            
IF clock_minute > 59 THEN                          
clock_minute = 0                               
clock_hour = clock_hour + 1                    
GOSUB anim_wrap                                
END IF
IF mood_name$ <> "NORM" THEN GOTO at_skip       
anim_step_key_2efe                                 
at_skip:
EXIT SUB                                           
anim_wrap:
IF clock_hour > 24 THEN                            
clock_hour = 1                                 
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
        GET #1, j, entity_set1(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set2(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set3(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set4(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set5(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set6(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set7(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
FOR i = 1 TO 7                                         
    CLOSE #1                                           
    READ s$                                            
    OPEN s$ FOR RANDOM AS #1 LEN = 2                   
    FOR j = 1 TO 130                                   
        GET #1, j, entity_set8(j, i)                         
    NEXT j                                             
NEXT i                                                 
CLOSE #1                                               
EXIT SUB                                               
END SUB                                                

SUB cell_anim_tick ()                                      ' 0x0A84C
    anim_tick_count = anim_tick_count + 1                    
    IF anim_tick_count > 32000 THEN                       
        anim_tick_count = 1                               
    END IF
    IF anim_tick_count / anim_period = INT(anim_tick_count / anim_period) THEN GOSUB 2790  
    IF anim_tick_count / anim_period = INT(anim_tick_count / anim_period) THEN GOSUB 2883  
    EXIT SUB                                           
game_step:
    text_block_mode1                                   
2790 cell_anim_frame = cell_anim_frame + 1                   
    IF cell_anim_frame > 7 THEN                           
        cell_anim_frame = 1                               
    END IF
    danger_flag = 0                                        
    update_accent_colors                                  
    FOR scan_row = 1 TO 11                                 
    FOR scan_col = 1 TO 11                                 
    scan_code = g_map(scan_col, scan_row)                         
    IF scan_code = 67 OR scan_code = 68 OR scan_code = 69 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 66), PSET  
    END IF
    IF scan_code = 70 OR scan_code = 71 OR scan_code = 72 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 69), PSET  
    END IF
    IF scan_code = 61 OR scan_code = 62 OR scan_code = 63 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 60), PSET  
    END IF
    IF scan_code = 64 OR scan_code = 65 OR scan_code = 66 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 63), PSET  
    END IF
    IF scan_code = 81 OR scan_code = 82 OR scan_code = 83 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 80), PSET  
    END IF
    IF scan_code = 84 OR scan_code = 85 OR scan_code = 86 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 83), PSET  
    END IF
    IF scan_code = 87 OR scan_code = 88 OR scan_code = 89 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 86), PSET  
    END IF
    IF scan_code = 90 OR scan_code = 91 OR scan_code = 92 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1) * 3 + 1) + 89), PSET  
    END IF
    IF scan_code = 41 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set1(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 42 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set2(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 43 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set3(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 44 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set4(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 52 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set5(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 51 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set6(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 54 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set7(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 53 THEN                                
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), entity_set8(1, cell_anim_frame), PSET  
        danger_flag = 1                                    
    END IF
    IF scan_code = 202 AND cell_anim_frame = 1 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 202), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 2 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 203), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 3 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 204), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 4 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 205), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 5 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 206), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 6 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 207), PSET  
    END IF
    IF scan_code = 202 AND cell_anim_frame = 7 THEN          
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 208), PSET  
    END IF
    IF scan_code = 341 OR scan_code = 342 THEN               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*2+1)+340), PSET  
        GOSUB 2900                                     
    END IF
    IF scan_code = 391 OR scan_code = 392 THEN               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*2+1)+390), PSET  
        GOSUB 2900                                     
    END IF
    IF scan_code = 357 OR scan_code = 358 THEN               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*2+1)+356), PSET  
        GOSUB 2910                                     
    END IF
    IF scan_code = 359 OR scan_code = 360 THEN               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*2+1)+358), PSET  
        GOSUB 2910                                     
    END IF
    IF scan_code = 317 OR scan_code = 337 THEN               
        ON INT(RND(1)*2+1) GOSUB block_317, block_337  
    END IF
    IF anim_tick_count / 7 <> INT(anim_tick_count / 7) THEN GOTO gs_next_cell  
    IF scan_code = 118 THEN                               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 119), PSET  
        SOUND 100, 1                                   
        g_map(scan_col, scan_row) = 119                        
        GOTO gs_next_cell                              
    END IF
    IF scan_code = 119 THEN                               
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 118), PSET  
        g_map(scan_col, scan_row) = 118                        
        SOUND 44, 0.8                                  
    END IF
gs_next_cell:
    NEXT scan_col                                          
    NEXT scan_row                                          
    IF danger_flag = 1 THEN                                
        GOSUB 46123                                    
    END IF
    RETURN                                             
2883 danger_flag = 0                                       
    danger_count = 0                                         
    FOR scan_row = 1 TO 11                                 
    FOR scan_col = 1 TO 11                                 
    scan_code = g_map(scan_col, scan_row)                         
    IF scan_code = 171 OR scan_code = 172 OR scan_code = 173 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*3+1)+170), PSET  
        danger_flag = 1                                    
        danger_count = danger_count + 1                            
    END IF
    IF scan_code > 201 AND scan_code < 209 THEN              
        danger_count = danger_count + 1                            
    END IF
    IF scan_code = 228 OR scan_code = 229 OR scan_code = 230 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*3+1)+227), PSET  
        danger_count = danger_count + 1                            
    END IF
    IF scan_code = 238 OR scan_code = 239 OR scan_code = 240 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*3+1)+237), PSET  
        danger_count = danger_count + 1                            
    END IF
    IF scan_code = 256 OR scan_code = 257 OR scan_code = 258 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*3+1)+255), PSET  
        danger_flag = 2                                    
        danger_count = danger_count + 1                            
    END IF
    IF scan_code = 114 OR scan_code = 115 OR scan_code = 116 THEN  
        PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, INT(RND(1)*3+1)+113), PSET  
        danger_flag = 2                                    
        danger_count = danger_count + 1                            
    END IF
    NEXT scan_col                                          
    NEXT scan_row                                          
    IF danger_flag <> 0 THEN                               
        ON danger_flag GOSUB snd_danger_quiet, snd_danger_loud            
    END IF
    IF danger_count > 0 AND mood_name$ <> "RED" AND g_view_target_y > 768 THEN  
        mood_name$ = "RED"                            
        DEF SEG = VARSEG(palette_buffer(0))                 
        BLOAD "SCREENRD.PLT", VARPTR(palette_buffer(0))     
        palette_index = 0                                     
        DEF SEG = VARSEG(palette_buffer(0))                 
        FOR color_index = 0 TO 255                            
            OUT &H3C8, color_index                            
            OUT &H3C9, PEEK(palette_index)                    
            OUT &H3C9, PEEK(palette_index + 1)                
            OUT &H3C9, PEEK(palette_index + 2)                
            palette_index = palette_index + 3                        
        NEXT color_index                                      
        DEF SEG                                        
    END IF                                             
    IF danger_count = 0 AND mood_name$ <> "DARK" AND g_view_target_y > 768 THEN  
        mood_name$ = "DARK"                           
        DEF SEG = VARSEG(palette_buffer(0))                 
        BLOAD "SCREENDK.PLT", VARPTR(palette_buffer(0))     
        palette_index = 0                                     
        DEF SEG = VARSEG(palette_buffer(0))                 
        FOR color_index = 0 TO 255                            
            OUT &H3C8, color_index                            
            OUT &H3C9, PEEK(palette_index)                    
            OUT &H3C9, PEEK(palette_index + 1)                
            OUT &H3C9, PEEK(palette_index + 2)                
            palette_index = palette_index + 3                        
        NEXT color_index                                      
        DEF SEG                                        
    END IF                                             
RETURN                                                 
block_317:
    PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 317), PSET   
    GOSUB 2920                                         
RETURN                                                 
block_337:
    PUT (g_cell_x(scan_col), g_cell_y(scan_row)), g_tile(1, 337), PSET   
    GOSUB 2930                                         
RETURN                                                 
46123 REM 0xBA0F
    SOUND INT(RND(1) * 4000) + 2000, 0.05              
RETURN                                                 
snd_danger_quiet:
    SOUND INT(RND(1) * 55 + 1) + 350, 0.05             
RETURN                                                 
snd_danger_loud:
    SOUND INT(RND(1) * 200 + 10) + 800, 0.06           
RETURN                                                 
2920 REM 0xBABE
    FOR sweep_freq = 100 TO 300 STEP 30                   
        SOUND sweep_freq, 0.2                             
    NEXT sweep_freq                                       
    SOUND 12000, 0.2                                   
RETURN                                                 
2930 REM 0xBAF3
    FOR sweep_freq = 300 TO 100 STEP -30                  
        SOUND sweep_freq, 0.2                             
    NEXT sweep_freq                                       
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

