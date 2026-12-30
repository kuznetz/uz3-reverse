REM $DYNAMIC
' TALK - module image of original\ULTIZURK.EXE (window 0x18C10..0x1B100, 9456 B)
' BC flags of the original: /O /FPi /S /Ah /C:512 /G3 (this module has no /E /X).
' One SUB talk_main (frame 0xce = 103 slots, 20 string locals) and
' GOSUB blocks: draw_option_rows (0x19E32), build_token_text (0x1ACE6),
' draw_choice_list (0x1AD5C), show_hint_timer (0x1AF04), hit_test (0x1AF4F).
' No DIM declarations in the module: arrays and scalars are declared in GAME,
' here - COMMON SHARED (like MOUSPREZ/DISK/MAKEMON/GUYATT).
DEFINT A-Z

DECLARE SUB talk_main ()
DECLARE SUB show_hint_line ()
DECLARE SUB update_clock_line ()
DECLARE SUB clear_window_clock ()
DECLARE SUB text_block_mode3 (a, b, c, d)
DECLARE SUB init_ui_table ()
DECLARE SUB set_graph_mode ()

' --- arrays (declared in GAME) ---
COMMON SHARED g_map()                ' DGROUP:007E - map 12x12 (2D)
COMMON SHARED g_cell_x()             ' DGROUP:0108 - screen X of cell 11x11
COMMON SHARED g_cell_y()             ' DGROUP:0136 - screen Y of cell 11x11
COMMON SHARED g_pic_buf()            ' DGROUP:0692 - portrait data (1D, 1710 words)
COMMON SHARED g_pal&()               ' DGROUP:0972 - LONG palette table (1D, 30)
COMMON SHARED g_screen_tiles()       ' DGROUP:09A0 - PUT buffer (2D, 130x23)
COMMON SHARED g_cell_scr_x()         ' DGROUP:09CE - screen X of cell (1D)
COMMON SHARED g_cell_scr_y()         ' DGROUP:09FC - screen Y of cell (1D)
COMMON SHARED g_pal_buf()            ' DGROUP:0A58 - palette buffer (1D, 770)
COMMON SHARED g_buf_a$()             ' DGROUP:0ABE - inventory INVGM (2D, strings)
COMMON SHARED g_gm_equip$()          ' DGROUP:0B1A - inventory INVARMGM (2D, strings)
COMMON SHARED g_losi_equip$()        ' DGROUP:0B48 - inventory INVARMLO (2D, strings)

' --- DGROUP strings ---
COMMON SHARED g_dlg_resp$            ' DGROUP:0192 - answer "Y"/"N" (choice dialog)
COMMON SHARED g_item_name$           ' DGROUP:0196 - item name for lookup

' --- scalars ---
COMMON SHARED g_ui_a                 ' DGROUP:019A - receiver index
COMMON SHARED g_ui_b                 ' DGROUP:019C - receiver index
COMMON SHARED g_crt_bound_lo         ' DGROUP:039C
COMMON SHARED g_crt_bound_lo2        ' DGROUP:039E
COMMON SHARED g_crt_src_lo           ' DGROUP:03A0
COMMON SHARED g_crt_src_lo2          ' DGROUP:03A2
COMMON SHARED g_view_base&           ' DGROUP:0B7E - LONG
COMMON SHARED g_view_base2&          ' DGROUP:0B82 - LONG
COMMON SHARED g_view_stride&         ' DGROUP:0B8E - LONG
COMMON SHARED g_step_a               ' DGROUP:0BA8
COMMON SHARED g_step_b               ' DGROUP:0BAA
COMMON SHARED g_cursor_shape         ' DGROUP:0BCC
COMMON SHARED g_view_center_x        ' DGROUP:0BDA
COMMON SHARED g_view_center_y        ' DGROUP:0BDC
COMMON SHARED g_monsters_unlocked    ' DGROUP:0BE4
COMMON SHARED g_gm_attack            ' DGROUP:0C02
COMMON SHARED g_losi_attack          ' DGROUP:0C04
COMMON SHARED g_monsters_active      ' DGROUP:0C08
COMMON SHARED g_map_view_mode        ' DGROUP:0C0E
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
COMMON SHARED g_dialog_flag_a        ' DGROUP:0C5A
COMMON SHARED g_dialog_active        ' DGROUP:0C5C
COMMON SHARED g_timeout!             ' DGROUP:0C64 - SINGLE
COMMON SHARED g_write_seg_selector   ' DGROUP:39D5


' --- DATA: palette, person table, stats, goods, phrases ---
' 70..79 - 30 palette LONGs (READ g_pal&), 80..106 - person table
' (x, y, FACE, PER), 107..111 - hit_test stats rows, 112..124 -
' PER1 goods, 125..132 - PER2 goods, 133/134 - PER3/PER4 buyback,
' 135..159 - .TLK records (up to SUPEREND), 160..162 - PER8 food.
70 DATA 65793,197379,328965
71 DATA 460551,592137,723723
72 DATA 855309,986895,1118481
73 DATA 1250067,1381653,1513239
74 DATA 1644825,1776411,1907997
75 DATA 2039583,2171169,2302755
76 DATA 2434341,2565927,2697513
77 DATA 2829099,2960685,3092271
78 DATA 3223857,3355443,3487029
79 DATA 3618615,3750201,3881787
80 DATA 836,994,FACE12,PER12,839,857,FACE18,PER1
81 DATA 848,889,FACE13,PER2,860,889,FACE14,PER3
82 DATA 123,382,FACE9,PER4,20,822,FACE22,PER5
83 DATA 79,92,FACE23,PER7,840,889,FACE2,PER8
84 DATA 813,899,FACE17,PER9,418,444,FACE8,PER6
85 DATA 328,408,FACE1,PER11,419,420,FACE15,PER14
86 DATA 420,438,FACE16,PER15,418,457,FACE4,PER16
87 DATA 419,349,FACE7,PER17,312,401,FACE19,PER18
88 DATA 889,873,FACE21,PER10,791,983,FACE10,PER19
89 DATA 436,920,FACE20,PER20,351,571,FACE19,PER21
90 DATA 822,994,FACE3,PER22,821,879,FACE7,PER31
91 DATA 109,988,FACE5,PER23,126,1003,FACE6,PER24
92 DATA 900,858,FACE11,PER25,780,978,FACE20,PER26
93 DATA 90,320,FACE18,PER27,231,340,FACE1,PER28
94 DATA 263,348,FACE4,PER29,892,842,FACE16,PER30
95 DATA 804,917,FACE15,PER32,247,638,FACE14,PER33
96 DATA 227,615,FACE13,PER34,895,989,FACE11,PER35
97 DATA 350,544,FACE9,PER36,340,560,FACE14,PER37
98 DATA 571,184,FACE20,PER49
99 DATA 798,799,FACE25,PER42,677,822,FACE28,PER60
100 DATA 828,185,FACE27,PER48
101 DATA 153,964,FACE24,PER43,164,785,FACE24,PER44
102 DATA 177,785,FACE24,PER45,146,778,FACE24,PER46
103 DATA 177,813,FACE24,PER47
104 DATA 594,109,FACE14,PER38,495,874,FACE15,PER39
105 DATA 567,912,FACE7,PER40,503,967,FACE6,PER41
106 DATA 0,0,FAKE,FAKE
107 DATA 0,20,50,7,10,10,21,50,60,9,12,20
108 DATA 51,100,100,11,15,30,101,200,120,13,20,35
109 DATA 201,500,150,14,28,40,501,700,170,15,35,45
110 DATA 701,1000,200,16,40,50,1001,1500,220,17,48,55
111 DATA 1501,2000,255,18,50,60,2001,32700,275,20,55,65
112 DATA WOOD BOOMARANG,BOOMA1,80,METAL BOOMARANG,BOOMA2,120,STONE CLUB,CLUB,110
113 DATA KINGDOM SWORD,SWORD1,400,CROOKED SABRE,SWORD2,800,MACE,MACE,130
114 DATA AXE,AXE,1000,KNIFE,KNIFE1,20,AWL PIKE,PIKE1,1100,WOOD STAR,STAR1,80
115 DATA METAL STAR,STAR2,120,RANSEUR,RANSEUR,600,BROADSWORD,SWORD3,2500
116 DATA KHOPESH SWORD,SWORD4,1000,SCIMITAR,SWORD5,1500,NEEDLE SWORD,SWORD6,1200
117 DATA STONE SWORD,SWORD7,800,BARDICHE,BARDICHE,700,BEC DE CORBIN,BECDEC,800
118 DATA BILL-GUISARME,BILL,700,FAUCHARD,FAUCHARD,500,GLAIVE,GLAIVE,600
119 DATA GUISARME,GUISARME,500,HALBERD,HALBERD,1000,HOOKED FAUCHARD,HOOKF,1000
120 DATA LUCERN HAMMER,LUCERN,700,PARTISAN,PARTISAN,1000,SPETUM,SPETUM,500
121 DATA VOULGE,VOULGE,500,SCOURGE,SCOURGE,100,MORNING STAR,MORN1,1000
122 DATA JAVELIN,JAVELIN,500,FLAIL,FLAIL,800,LANCE,LANCE,2000
123 DATA TRIDENT,TRIDENT,1500,WHIP,WHIP,100
124 DATA END,END,0
125 DATA LEATHER HELM,HELM1,100,CHAIN HELM,HELM2,250,PLATE HELM,HELM3,1000
126 DATA VIKING HELM,HELM5,180,FANCY HELM,HELM6,325,ANTIQUE HELM,HELM7,1300
127 DATA LEATHER ARMOR,ARMOR1,100,CHAIN ARMOR,ARMOR2,250,PLATE ARMOR,ARMOR3,1000
128 DATA RANGER ARMOR,ARMOR5,190,RING MAIL,ARMOR6,325,FANCY ARMOR,ARMOR7,1500
129 DATA WOODEN SHEILD,SHEILD1,100,SCALE SHEILD,SHEILD2,250,KITE SHEILD,SHEILD3,1000
130 DATA ANTIQUE SHEILD,SHEILD5,175,FANCY SHEILD,SHEILD6,325,GRANITE SHEILD,SHEILD7,2000
131 DATA LEATHER BOOTS,SHOES1,100,CHAIN BOOTS,SHOES2,250,OAK BOOTS,SHOES3,800
132 DATA END,END,0
133 DATA TROUT,FISH1,2,BLUEFISH,FISH2,4,END,END,0
134 DATA WORVENROOT,HERB1,3,INGPLANT,HERB2,5,END,END,0
135 DATA PER4.TLK,RING2.ITM,XXX,RINGKEY
136 DATA END,END,END
137 DATA PER7.TLK,GEMSTONE.ITM,XXX,GOTGEM
138 DATA END,END,END
139 DATA PER19.TLK,TOMA1.ITM,TOMA2.ITM,HAVTOMA,PPIPE1.ITM,PPIPE2.ITM,HAVPIPE
140 DATA END,END,END
141 DATA PER10.TLK,TOMA2.ITM,XXX,TOMAHAV
142 DATA END,END,END
143 DATA PER13.TLK,PPIPE2.ITM,XXX,PIPEHAV,GOBLET.ITM,GOBLET.ITM,HAVGOB
144 DATA END,END,END
145 DATA PER43.TLK,TOOL1.ITM,TOOL2.ITM,HAVTOL1
146 DATA END,END,END
147 DATA PER44.TLK,TOOL2.ITM,TOOL3.ITM,HAVTOL2
148 DATA END,END,END
149 DATA PER46.TLK,TOOL3.ITM,TOOL4.ITM,HAVTOL3
150 DATA END,END,END
151 DATA PER47.TLK,TOOL4.ITM,TOOL5.ITM,HAVTOL4
152 DATA END,END,END
153 DATA PER45.TLK,TOOL5.ITM,XXX,HAVTOL5
154 DATA END,END,END
155 DATA PER6.TLK,AMU1.ITM,AMU1.ITM,HAVAM1,AMU2.ITM,XXX,HAVAM2
156 DATA END,END,END
157 DATA PER2.TLK,AMU1.ITM,AMU2.ITM,HAVAM1
158 DATA END,END,END
159 DATA SUPEREND
160 DATA FOOD1.ITM,GRAPES1.ITM,BANBAN.ITM,APPLE.ITM
161 DATA MUTTON.ITM,CHEESE.ITM,WATERMEL.ITM
162 DATA JERKY.ITM,FISH1.ITM,FISH2.ITM,FOOD2.ITM,BERRYA.ITM


SUB talk_main
' === 0x18CC7: flush keyboard ===
FOR n = 1 TO 44
    s$ = INKEY$
NEXT n

' === 0x18CE1: state checks ===
IF g_dialog_active = 1 AND (g_losi_face = 1 OR g_losi_face = 7) THEN GOTO talk_begin
IF g_dialog_active = 1 AND g_losi_face <> 1 THEN g_dialog_active = 0: GOTO done
IF g_dialog_active = 1 AND g_monsters_active = 1 THEN g_dialog_active = 0: GOTO done
IF g_monsters_active = 1 THEN
    show_hint_line
    PRINT "Foes are near!";
    GOTO done
END IF
IF g_map_view_mode = 1 THEN
    show_hint_line
    PRINT "Exit thy raft first!";
    GOTO done
END IF

' === 0x18D5A: sound, cell 7, wait for click ===
SOUND 3000, .3
PUT (g_cell_scr_x(7), g_cell_scr_y(7)), g_screen_tiles(1, 7), PSET
update_clock_line
zflag = 0
g_cursor_shape = 10
wait_loop:
text_block_mode3 g_crt_src_lo, g_crt_src_lo2, click_x, click_y
g_crt_bound_lo2 = g_crt_src_lo2 + 8
g_crt_bound_lo = g_crt_src_lo + 8
clear_window_clock
IF click_x <> 0 THEN GOTO click_got
GOTO wait_loop
click_got:
FOR y = 1 TO 11
    FOR x = 1 TO 11
        IF g_cell_x(x) <= g_crt_bound_lo2 AND g_cell_x(x) + 15 >= g_crt_bound_lo2 AND g_cell_y(y) <= g_crt_bound_lo AND g_cell_y(y) + 15 >= g_crt_bound_lo THEN GOTO cell_found
    NEXT x
NEXT y
BEEP
PUT (g_cell_scr_x(6), g_cell_scr_y(6)), g_screen_tiles(1, 6), PSET
GOTO done
cell_found:
m = g_map(x, y)
IF m = 401 AND g_monsters_active = 1 THEN
    show_hint_line
    COLOR 200
    PRINT "No time to chat, foes are near!";
    BEEP
    PUT (g_cell_scr_x(6), g_cell_scr_y(6)), g_screen_tiles(1, 6), PSET
    GOTO done
END IF
IF m = 401 AND g_losi_face <> 1 THEN
    show_hint_line
    PRINT "Losi is in no condition to chat!";
    BEEP
    PUT (g_cell_scr_x(6), g_cell_scr_y(6)), g_screen_tiles(1, 6), PSET
    GOTO done
END IF
IF m = 361 OR m = 362 OR m = 401 OR m = 272 OR m = 273 THEN GOTO talk_begin
BEEP
PUT (g_cell_scr_x(6), g_cell_scr_y(6)), g_screen_tiles(1, 6), PSET
GOTO done

' === 0x1900D: start of conversation ===
talk_begin:
CLS
IF m = 401 OR m = 272 OR g_dialog_active = 1 THEN GOTO have_pal
RESTORE 70
FOR i = 1 TO 30
    READ g_pal&(i)
    PALETTE i, g_pal&(i)
NEXT i
have_pal:
FOR i = 1 TO 200
    px = INT(RND(1) * 319 + 1)
    py = INT(RND(1) * 95 + 1)
    col = INT(RND(1) * 30 + 1)
    PSET (px, py), col
NEXT i
LINE (0, 0)-(319, 95), 182, B
LINE (1, 1)-(318, 94), 185, B
LINE (2, 2)-(317, 93), 188, B
LINE (3, 3)-(316, 92), 191, B
LINE (4, 4)-(315, 91), 193, B
gxx = g_view_center_x + x - 1
gyy = g_view_center_y + y - 1
RESTORE 80
IF g_dialog_active = 1 THEN
    t$ = "PER50"
    g_dialog_active = 0
ELSE
    IF m = 401 THEN
        t$ = "PER50"
    ELSE
        FOR i = 1 TO 999
            READ rx, ry, nm$, t$
            IF rx = gxx AND ry = gyy THEN GOTO person_found
            IF rx = 0 THEN GOTO person_fail
        NEXT i
person_fail:
        BEEP
        COLOR 138
        PRINT "Person lookup error! Crap!"
        END
    END IF
END IF
person_found:
sel = 0
IF g_monsters_unlocked = 0 AND t$ = "PER12" THEN g_monsters_unlocked = 1: GOTO name_ready
IF g_monsters_unlocked = 1 AND t$ = "PER12" THEN t$ = "PER13": GOTO name_ready
IF t$ = "PER50" AND g_dialog_flag_a = 1 THEN
    sel = 1
    t$ = "PER50"
    nm$ = "LOSI1"
    GOTO name_ready
END IF
IF t$ = "PER50" AND g_dialog_flag_a = 2 THEN
    sel = 1
    roll = INT(RND(1) * 4 + 1)
    IF roll = 1 THEN t$ = "PER51"
    IF roll = 2 THEN t$ = "PER54"
    IF roll = 3 THEN t$ = "PER55"
    IF roll = 4 THEN t$ = "PER56"
    nm$ = "LOSI1"
    GOTO name_ready
END IF
IF t$ = "PER50" AND g_dialog_flag_a = 3 THEN
    sel = 1
    t$ = "PER52"
    nm$ = "LOSI1"
    GOTO name_ready
END IF
IF t$ = "PER50" AND g_dialog_flag_a = 4 THEN
    sel = 1
    t$ = "PER53"
    nm$ = "LOSI9"
    GOTO name_ready
END IF
IF t$ = "PER50" THEN
    t$ = "PER50"
    nm$ = "LOSI1"
END IF
name_ready:
t$ = t$ + ".TLK"
CLOSE #2
OPEN nm$ FOR RANDOM AS #2 LEN = 2
FOR k = 1 TO 1710
    GET #2, k, g_pic_buf(k)
NEXT k
CLOSE #2
PUT (127, 20), g_pic_buf(1), PSET
restart_list:
rec = 1
GOSUB draw_option_rows
CLOSE #2
OPEN t$ FOR RANDOM AS #2 LEN = 242
IF t$ = "PER21.TLK" AND g_gm_equip$(3, 1) = "ARMOR5.ITM" AND g_losi_equip$(3, 1) = "ARMOR5.ITM" THEN
    w$ = "INZORDAN"
    g_view_base& = 350
    g_view_base2& = 570
    ga = g_view_base& - g_view_center_x + 1
    gb = g_view_base2& - g_view_center_y + 1
    g_view_stride& = g_view_base& + (g_view_base2& - 1) * 1024
    v = 148
    PUT #1, g_view_stride&, v
    g_map(ga, gb) = v
    GOTO word_ready
END IF
IF t$ = "PER49.TLK" AND g_gm_equip$(2, 1) = "HELM6.ITM" AND g_gm_equip$(3, 1) = "ARMOR6.ITM" AND g_gm_equip$(3, 2) = "SHEILD6.ITM" AND g_losi_equip$(2, 1) = "HELM6.ITM" AND g_losi_equip$(3, 1) = "ARMOR6.ITM" AND g_losi_equip$(3, 2) = "SHEILD6.ITM" THEN
    w$ = "INGRIZ"
    g_view_base& = 570
    g_view_base2& = 183
    ga = g_view_base& - g_view_center_x + 1
    gb = g_view_base2& - g_view_center_y + 1
    g_view_stride& = g_view_base& + (g_view_base2& - 1) * 1024
    v = 109
    PUT #1, g_view_stride&, v
    g_map(ga, gb) = v
    GOTO word_ready
END IF
RESTORE 135
FOR ii = 1 TO 999
    READ tmp$
    IF tmp$ = "SUPEREND" THEN GOTO rec_ready
    IF tmp$ = t$ THEN GOTO rec_found
NEXT ii
GOTO rec_ready
rec_found:
FOR j = 1 TO 99
    READ f1$, f2$, f3$
    IF f1$ = "END" THEN GOTO rec_ready
    IF RIGHT$(f1$, 4) = ".ITM" THEN
        g_item_name$ = f1$
        init_ui_table
        IF g_dlg_resp$ = "Y" AND f2$ = "XXX" AND t$ = "PER45.TLK" THEN
            g_buf_a$(g_ui_a, g_ui_b) = "GREY.ITM"
            w$ = f3$
            cell = 41
            FOR yy& = 179 TO 181
                FOR xx& = 780 TO 795
                    g_view_stride& = (xx& - 1) * 1024 + yy&
                    PUT #1, g_view_stride&, cell
                NEXT xx&
            NEXT yy&
            g_step_b = 0
            FOR xx& = g_view_center_y TO g_view_center_y + 10
                g_step_a = 0
                g_step_b = g_step_b + 1
                FOR yy& = g_view_center_x TO g_view_center_x + 10
                    g_step_a = g_step_a + 1
                    g_view_stride& = (xx& - 1) * 1024 + yy&
                    GET #1, g_view_stride&, g_map(g_step_a, g_step_b)
                NEXT yy&
            NEXT xx&
            GOTO word_ready
        END IF
        IF g_dlg_resp$ = "Y" AND f2$ = "XXX" THEN
            g_buf_a$(g_ui_a, g_ui_b) = "GREY.ITM"
            w$ = f3$
            GOTO word_ready
        END IF
        IF g_dlg_resp$ = "Y" AND f2$ <> "XXX" THEN
            g_buf_a$(g_ui_a, g_ui_b) = f2$
            w$ = f3$
            GOTO word_ready
        END IF
    END IF
NEXT j
rec_ready:
GET #2, rec, s2$
GOSUB build_token_text
k = INSTR(s2$, "*")
s3$ = RIGHT$(s2$, LEN(s2$) - k)
strip_s3a:
IF RIGHT$(s3$, 1) = " " THEN
    s3$ = LEFT$(s3$, LEN(s3$) - 1)
    GOTO strip_s3a
END IF
GOSUB draw_choice_list
prompt_again:
COLOR 79
LOCATE 19, 1
PRINT ":";
COLOR 130
PRINT "_";
w$ = ""
LOCATE 23, 1
COLOR 52
PRINT "Enter ";
COLOR 121
PRINT "yellow";
COLOR 52
PRINT " words to talk.";
LOCATE 24, 1
COLOR 52
PRINT "Use ";
COLOR 110
PRINT CHR$(24);
COLOR 52
PRINT " arrow to go to top of list.";
LOCATE 25, 1
COLOR 52
PRINT "Use ";
COLOR 110
PRINT "ESC";
COLOR 52
PRINT " key or ";
COLOR 110
PRINT "BYE";
COLOR 52
PRINT " to exit.";
COLOR 130
LOCATE 19, 2
DO
    save_pal& = g_pal&(5)
    FOR ip = 5 TO 29
        g_pal&(ip) = g_pal&(ip + 1)
        num$ = MID$(t$, 4, 2)
        pict = VAL(num$)
        IF pict < 50 THEN PALETTE ip, g_pal&(ip)
        g_pal&(30) = save_pal&
        s$ = INKEY$
        IF LEN(s$) = 0 THEN GOTO key_next
        s$ = UCASE$(s$)
        IF ASC(s$) = 8 AND LEN(w$) = 0 THEN GOTO key_next
        IF ASC(s$) = 27 THEN
            w$ = "BYE"
            GOTO bye_out
        END IF
        IF ASC(s$) = 13 AND LEN(w$) = 0 THEN
            w$ = "BYE"
            GOTO bye_out
        END IF
        IF ASC(s$) = 13 AND LEN(w$) > 0 THEN GOTO word_ready
        IF ASC(RIGHT$(s$, 1)) = 72 AND s$ <> "H" THEN GOTO restart_list
        IF (ASC(s$) = 8 AND LEN(w$) > 0) OR LEN(w$) > 35 THEN
            w$ = LEFT$(w$, LEN(w$) - 1)
            LOCATE 19, 2
            PRINT STRING$(39, " ");
            LOCATE 19, 2
            COLOR 130
            PRINT w$;
            PRINT "_";
            LOCATE 19, POS(0) - 1
        ELSE
            w$ = w$ + s$
            PRINT s$;
            PRINT "_";
            LOCATE 19, POS(0) - 1
        END IF
key_next:
    NEXT ip
LOOP

' === GOSUB block: clear hint rows (0x19E32) ===
draw_option_rows:
FOR row = 13 TO 20
    LOCATE row, 1
    PRINT STRING$(40, " ");
NEXT row
IF sel = 1 THEN COLOR 200 ELSE COLOR 138
LOCATE 13, 1
RETURN

' === 0x19E95: farewell ===
bye_out:
GOSUB draw_option_rows
LOCATE 13, 1
IF sel = 1 THEN COLOR 200 ELSE COLOR 138
IF sel = 1 THEN
    PRINT CHR$(34); "Stay near me..."; CHR$(34);
    COLOR 138
    GOTO bye_common
END IF
ON INT(RND(1) * 3 + 1) GOTO bye_a, bye_b, bye_c
bye_a:
PRINT CHR$(34); "Fare well to thee!"; CHR$(34);
GOTO bye_common
bye_b:
PRINT CHR$(34); "Take care, now."; CHR$(34);
GOTO bye_common
bye_c:
PRINT CHR$(34); "Good luck in thy travels."; CHR$(34);
bye_common:
SLEEP 2
CLOSE #2
CLS
k4 = 0
DEF SEG = VARSEG(g_pal_buf(0))
FOR ic = 0 TO 255
    OUT &H3C8, ic
    OUT &H3C9, PEEK(k4)
    OUT &H3C9, PEEK(k4 + 1)
    OUT &H3C9, PEEK(k4 + 2)
    k4 = k4 + 3
NEXT ic
DEF SEG
set_graph_mode
GOTO done

' === 0x1A031: process entered word ===
word_ready:
IF RIGHT$(w$, 1) = " " OR RIGHT$(w$, 1) = "." OR RIGHT$(w$, 1) = "?" OR RIGHT$(w$, 1) = "!" THEN
    w$ = LEFT$(w$, LEN(w$) - 1)
    GOTO word_ready
END IF
IF w$ = "HELLO" THEN GOTO restart_list
IF w$ = "HI" THEN GOTO restart_list
IF w$ = "NAME" THEN GOTO restart_list
IF w$ = "JOB" THEN GOTO restart_list
IF w$ = "BYE" THEN GOTO bye_out
IF w$ = "GOOD BYE" THEN GOTO bye_out
IF w$ = "GOODBYE" THEN GOTO bye_out
IF LEFT$(w$, 4) = "FARE" THEN GOTO bye_out
SOUND 2000, .5
update_clock_line
update_clock_line
IF t$ = "PER13.TLK" AND w$ = "ADVANCE" THEN
    GOSUB hit_test
    GOSUB draw_option_rows
    CLOSE #2
    PRINT CHR$(34);
    PRINT "Thou art surely a level";
    PRINT plev;
    PRINT "warrior!"
    PRINT "And Losi art level";
    PRINT llev;
    PRINT "indeed!"
    PRINT "I'll heal thee, too.";
    PRINT CHR$(34)
    g_gm_face = 1
    g_losi_face = 1
    FOR i = 100 TO 2000 STEP 20
        SOUND i, .2
    NEXT i
    GOTO prompt_again
END IF
IF t$ = "PER5.TLK" AND w$ = "YES" THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "N" THEN
        GOSUB draw_option_rows
        PRINT "Ya has too much stuff in yer pack.";
        GOTO prompt_again
    ELSE
        g_buf_a$(g_ui_a, g_ui_b) = "SEEGAH.ITM"
        GOSUB draw_option_rows
        PRINT "Enjoy smokin' it.";
        SLEEP 2
        GOTO second_pass
    END IF
END IF
IF t$ = "PER5.TLK" AND w$ = "WANT LOLLIPOP" THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "N" THEN
        GOSUB draw_option_rows
        PRINT "Ya has too much stuff in yer pack.";
        GOTO prompt_again
    ELSE
        g_buf_a$(g_ui_a, g_ui_b) = "LOLLIPOP.ITM"
        GOSUB draw_option_rows
        PRINT "Enjoy eatin' it.";
        GOTO prompt_again
    END IF
END IF
IF t$ = "PER5.TLK" AND w$ = "WANT CAP" THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "N" THEN
        GOSUB draw_option_rows
        PRINT "Ya has too much stuff in yer pack.";
        GOTO prompt_again
    ELSE
        g_buf_a$(g_ui_a, g_ui_b) = "JACKCAP.ITM"
        GOSUB draw_option_rows
        PRINT "Enjoy wearin' it.";
        GOTO prompt_again
    END IF
END IF
IF t$ = "PER9.TLK" AND (w$ = "GM" OR w$ = "SIREN" OR w$ = "LOSI" OR w$ = "SPAR") THEN
    GOSUB show_hint_timer
    IF w$ = "SPAR" THEN GOTO second_pass
    IF g_timeout! < 100 THEN
        GOSUB draw_option_rows
        PRINT "Hmm. Yer gold's a bit low.";
        GOTO prompt_again
    END IF
    g_timeout! = g_timeout! - 100
    SOUND 2000, 1
    SOUND 4000, 1
    GOSUB show_hint_timer
    IF w$ = "GM" THEN
        g_gm_kills = g_gm_kills + 5
        IF g_gm_kills > 32000 THEN g_gm_kills = 32000
        GOTO second_pass
    END IF
    IF w$ = "LOSI" OR w$ = "SIREN" THEN
        g_losi_kills = g_losi_kills + 5
        IF g_losi_kills > 32000 THEN g_losi_kills = 32000
        GOTO second_pass
    END IF
END IF
IF t$ = "PER8.TLK" AND w$ = "FOOD" THEN
    g_item_name$ = "GREY.ITM"
    init_ui_table
    IF g_dlg_resp$ = "N" THEN
        GOSUB draw_option_rows
        PRINT "Yer pack's kinda full.";
        GOTO prompt_again
    ELSE
        RESTORE 160
        FOR kk = 1 TO INT(RND(1) * 12 + 1)
            READ d$
        NEXT kk
        g_buf_a$(g_ui_a, g_ui_b) = d$
        GOSUB draw_option_rows
        PRINT "There ye be. Enjoy!";
        GOTO prompt_again
    END IF
END IF
IF (t$ = "PER1.TLK" OR t$ = "PER2.TLK") AND LEFT$(w$, 4) = "BUY " AND LEN(w$) > 4 THEN
    item$ = RIGHT$(w$, LEN(w$) - 4)
    GOSUB show_hint_timer
    IF t$ = "PER1.TLK" THEN RESTORE 112
    IF t$ = "PER2.TLK" THEN RESTORE 125
    FOR jb = 1 TO 999
        READ f3$, f4$, price
        IF f3$ = "END" THEN
            GOSUB draw_option_rows
            PRINT "Ye said it wrong. Ask about LIST.";
            GOTO prompt_again
        END IF
        IF f3$ = item$ THEN
            IF g_timeout! < price THEN
                GOSUB draw_option_rows
                PRINT "Ah, thou art too poor!";
                GOTO prompt_again
            END IF
        END IF
        IF f3$ = item$ AND g_timeout! >= price THEN
            g_item_name$ = "GREY.ITM"
            init_ui_table
            IF g_dlg_resp$ = "N" THEN
                GOSUB draw_option_rows
                PRINT "Hmm. Thy pack is too full!";
                GOTO prompt_again
            END IF
            g_timeout! = g_timeout! - price
            GOSUB show_hint_timer
            f4$ = f4$ + ".ITM"
            g_buf_a$(g_ui_a, g_ui_b) = f4$
            GOSUB draw_option_rows
            SOUND 4000, .1
            SOUND 3000, .1
            PRINT "May it serve thee well!";
            GOTO prompt_again
        END IF
    NEXT jb
END IF
IF (t$ = "PER1.TLK" OR t$ = "PER2.TLK" OR t$ = "PER3.TLK" OR t$ = "PER4.TLK") AND LEFT$(w$, 5) = "SELL " AND LEN(w$) > 5 THEN
    item$ = RIGHT$(w$, LEN(w$) - 5)
    GOSUB show_hint_timer
    IF t$ = "PER1.TLK" THEN RESTORE 112
    IF t$ = "PER2.TLK" THEN RESTORE 125
    IF t$ = "PER3.TLK" THEN RESTORE 133
    IF t$ = "PER4.TLK" THEN RESTORE 134
    FOR jb = 1 TO 999
        READ f3$, f4$, price
        f4$ = f4$ + ".ITM"
        IF f3$ = "END" THEN
            GOSUB draw_option_rows
            IF t$ = "PER1.TLK" OR t$ = "PER2.TLK" THEN
                PRINT "Ye said it wrong. Ask about LIST.";
            END IF
            IF t$ = "PER3.TLK" THEN PRINT "I only buy trout or bluefish.";
            IF t$ = "PER4.TLK" THEN PRINT "Please, worvenroot or ingplant.";
            GOTO prompt_again
        END IF
        IF f3$ = item$ THEN
            g_item_name$ = f4$
            init_ui_table
            IF g_dlg_resp$ = "N" THEN
                GOSUB draw_option_rows
                PRINT "Thou does not have that!";
                GOTO prompt_again
            END IF
            IF t$ = "PER3.TLK" THEN
                g_timeout! = g_timeout! + price
                g_buf_a$(g_ui_a, g_ui_b) = "GREY.ITM"
                GOSUB show_hint_timer
                GOSUB draw_option_rows
                SOUND 3000, .1
                SOUND 4000, .1
                PRINT "An excellent fish! I thank thee!";
                GOTO prompt_again
            END IF
            IF t$ = "PER4.TLK" THEN
                g_timeout! = g_timeout! + price
                g_buf_a$(g_ui_a, g_ui_b) = "GREY.ITM"
                GOSUB show_hint_timer
                GOSUB draw_option_rows
                SOUND 3000, .1
                SOUND 4000, .1
                PRINT "Thanks for thy labors!";
                GOTO prompt_again
            END IF
            GOSUB draw_option_rows
            PRINT "It is used, so I'll offer accordingly."
            PRINT "Does";
            PRINT INT(price / 5);
            PRINT "gold pieces sound fair?"
            PRINT "Yes? No?"
            COLOR 79
            LOCATE 19, 1
            PRINT ":";
            COLOR 130
            PRINT "_";
            w$ = ""
            LOCATE 19, 2
            LINE INPUT s$
            s$ = UCASE$(s$)
            IF LEFT$(s$, 1) = "N" THEN
                GOSUB draw_option_rows
                PRINT "Come back when ye wants it sold."
                GOTO prompt_again
            END IF
            IF LEFT$(s$, 1) <> "Y" THEN
                GOSUB draw_option_rows
                PRINT "Come back when yer sobre!";
                GOTO prompt_again
            END IF
            g_timeout! = g_timeout! + price / 5
            g_buf_a$(g_ui_a, g_ui_b) = "GREY.ITM"
            GOSUB show_hint_timer
            GOSUB draw_option_rows
            SOUND 3000, .1
            SOUND 4000, .1
            PRINT "Thank ye fer selling that!";
            GOTO prompt_again
        END IF
    NEXT jb
END IF

' === 0x1AB1D: second pass over .TLK records ===
second_pass:
CLOSE #2
OPEN t$ FOR RANDOM AS #2 LEN = 242
FOR rec = 2 TO 60
    GET #2, rec, s2$
    GOSUB build_token_text
    k = INSTR(s2$, "*")
    s3$ = RIGHT$(s2$, LEN(s2$) - k)
    s6$ = LEFT$(s2$, k)
strip_s6:
    IF RIGHT$(s6$, 1) = " " OR RIGHT$(s6$, 1) = "*" THEN
        s6$ = LEFT$(s6$, LEN(s6$) - 1)
        GOTO strip_s6
    END IF
strip_s3b:
    IF RIGHT$(s3$, 1) = " " THEN
        s3$ = LEFT$(s3$, LEN(s3$) - 1)
        GOTO strip_s3b
    END IF
    IF w$ = s6$ THEN
        GOSUB draw_option_rows
        GOSUB draw_choice_list
        GOTO prompt_again
    END IF
NEXT rec
GOSUB draw_option_rows
ON INT(RND(1) * 3 + 1) GOTO say1, say2, say3
say1:
PRINT CHR$(34); "What didst thou say?"; CHR$(34);
GOTO prompt_again
say2:
PRINT CHR$(34); "I'm sorry, I don't understand thee."; CHR$(34);
GOTO prompt_again
say3:
PRINT CHR$(34); "Sorry I can't help thee with that."; CHR$(34);
GOTO prompt_again

' === GOSUB block: decode token (0x1ACE6) ===
build_token_text:
s7$ = s2$
s2$ = ""
FOR k2 = 1 TO LEN(s7$)
    ch$ = MID$(s7$, k2, 1)
    cval = ASC(ch$)
    s2$ = s2$ + CHR$(cval - 1)
NEXT k2
RETURN

' === GOSUB block: choice list (0x1AD5C) ===
draw_choice_list:
IF sel = 1 THEN COLOR 200 ELSE COLOR 138
FOR k3 = 1 TO LEN(s3$)
    ch1$ = MID$(s3$, k3, 1)
    IF k3 <> 1 THEN ch0$ = MID$(s3$, k3 - 1, 1)
    IF LEN(s3$) <> k3 THEN ch2$ = MID$(s3$, k3 + 1, 1)
    c1 = ASC(ch1$)
    IF k3 <> 1 THEN c0 = ASC(ch0$)
    IF LEN(s3$) <> k3 THEN c2 = ASC(ch2$)
    IF c1 > 64 AND c1 < 91 AND k3 <> 1 AND (c0 > 64 AND c0 < 91 OR c2 > 64 AND c2 < 91) THEN
        COLOR 121
        IF k3 <> 1 THEN ch1$ = CHR$(ASC(ch1$) + 32)
    ELSE
        IF sel = 1 THEN COLOR 200 ELSE COLOR 138
    END IF
    PRINT ch1$;
NEXT k3
PRINT
IF sel = 1 THEN COLOR 200 ELSE COLOR 138
RETURN

' === GOSUB block: purse amount (0x1AF04) ===
show_hint_timer:
LOCATE 22, 1
COLOR 52
PRINT "Thy purse contains";
COLOR 108
PRINT g_timeout!;
COLOR 52
PRINT "gold.       ";
RETURN

' === GOSUB block: pick stats row by click (0x1AF4F) ===
hit_test:
RESTORE 107
FOR plev = 1 TO 10
    READ ra, rb, rc, rd, re, rf!
    IF g_gm_kills >= ra AND g_gm_kills <= rb THEN
        g_gm_hp_max = rc
        g_gm_str_lvl = rd
        g_gm_mana_max = re
        g_gm_int_lvl = rf!
        g_gm_hp = rc
        g_gm_str = rd
        g_gm_attack = rd
        g_gm_int = g_gm_int_lvl
        g_gm_mana = re
        GOTO hit_levels
    END IF
NEXT plev
BEEP
PRINT "LEV FAILURE!"
END
hit_levels:
RESTORE 107
FOR llev = 1 TO 10
    READ ra, rb, rc, rd, re, rf!
    IF g_losi_kills >= ra AND g_losi_kills <= rb THEN
        g_losi_hp_max = rc
        g_losi_str_lvl = rd
        g_losi_mana_max = re
        g_losi_int_lvl = rf!
        g_losi_hp = rc
        g_losi_str = rd
        g_losi_attack = rd
        g_losi_int = g_losi_int_lvl
        g_losi_mana = re
        RETURN
    END IF
NEXT llev
BEEP
PRINT "LEV FAILURE!"
SLEEP 5
END
done:
END SUB
