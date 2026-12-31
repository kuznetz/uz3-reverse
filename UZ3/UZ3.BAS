REM $DYNAMIC
TYPE RegType
        ax AS INTEGER
        bx AS INTEGER
        cx AS INTEGER
        dx AS INTEGER
        bp AS INTEGER
        si AS INTEGER
        di AS INTEGER
        flags AS INTEGER
END TYPE

DEFINT A-Z

DECLARE SUB palette_fade_in ()
DECLARE SUB palette_fade_in_cued ()
DECLARE SUB palette_fade_out ()
DECLARE SUB palette_darken ()
DECLARE SUB mouse_set_limits (miny%, minx%, maxy%, maxx%)
DECLARE SUB mouse_call (axr%, bxr%, cxr%, dxr%)
DECLARE SUB mouse_hide ()
DECLARE SUB mouse_reset ()
DECLARE SUB mouse_poll (y%, x%, left%, right%)
DECLARE SUB mouse_show ()
DECLARE SUB palette_apply ()
DECLARE SUB video_mode_info (mode%, columns%)

SCREEN 13
DIM SHARED pal(0 TO 770) AS INTEGER
DIM SHARED frame_src AS STRING
DIM SHARED g_fade_step AS SINGLE
DIM SHARED frame_dst AS STRING
DIM SHARED g_wait_ticks AS INTEGER
DIM SHARED g_mouse_rect_a_min_y AS INTEGER
DIM SHARED g_mouse_rect_a_min_x AS INTEGER
DIM SHARED g_mouse_rect_a_max_y AS INTEGER
DIM SHARED g_mouse_rect_a_max_x AS INTEGER
DIM SHARED g_mouse_y AS INTEGER
DIM SHARED g_mouse_x AS INTEGER
DIM SHARED g_mouse_left AS INTEGER
DIM SHARED g_mouse_right AS INTEGER
DIM SHARED g_menu_hit_y AS INTEGER
DIM SHARED g_menu_hit_x AS INTEGER
DIM SHARED g_mouse_rect_b_min_y AS INTEGER
DIM SHARED g_mouse_rect_b_min_x AS INTEGER
DIM SHARED g_mouse_rect_b_max_y AS INTEGER
DIM SHARED g_mouse_rect_b_max_x AS INTEGER
DIM SHARED g_mouse_rect_c_min_y AS INTEGER
DIM SHARED g_mouse_rect_c_min_x AS INTEGER
DIM SHARED g_mouse_rect_c_max_y AS INTEGER
DIM SHARED g_mouse_rect_c_max_x AS INTEGER
DIM SHARED action AS STRING
DIM SHARED g_fade_timer_a AS SINGLE
DIM SHARED g_fade_timer_b AS SINGLE
DIM SHARED g_fade_pass AS INTEGER
DIM SHARED g_video_class_a AS INTEGER
DIM SHARED g_video_columns_a AS INTEGER
DIM SHARED g_video_class_saved AS INTEGER
DIM SHARED g_mouse_param_ax_a AS INTEGER
DIM SHARED g_mouse_param_bx_a AS INTEGER
DIM SHARED g_mouse_param_ax_b AS INTEGER
DIM SHARED g_mouse_param_bx_b AS INTEGER
DIM SHARED g_mouse_regs AS RegType
DIM SHARED g_mouse_state AS INTEGER
DIM SHARED g_mouse_handler_seg AS LONG
DIM SHARED g_mouse_handler_off AS LONG
DIM SHARED g_mouse_changed AS INTEGER
DIM SHARED g_mouse_int_no AS INTEGER
DIM SHARED g_mouse_func AS INTEGER
DIM SHARED g_mouse_buttons AS INTEGER
DIM SHARED g_video_class_b AS INTEGER
DIM SHARED g_video_columns_b AS INTEGER
DIM SHARED g_video_class_copy AS INTEGER

g_fade_step = .01
FOR g_wait_ticks = 1 TO 200
frame_dst = INKEY$
NEXT g_wait_ticks
SLEEP 1
IF LEN(INKEY$) <> 0 THEN GOTO skip_intro
GOSUB fade_music
IF LEN(INKEY$) <> 0 THEN GOTO skip_intro
CLS
frame_src = "PRESENTS.PLT"
palette_apply
palette_darken
DEF SEG = &HA000
BLOAD "PRESENTS.BLD", 0
DEF SEG
palette_fade_in_cued
IF LEN(INKEY$) <> 0 THEN GOTO skip_intro
SLEEP 3
palette_fade_out
CLS
frame_src = "TITL.PLT"
palette_apply
palette_darken
DEF SEG = &HA000
BLOAD "TITL.BLD", 0
DEF SEG
palette_fade_in
GOSUB music2
IF LEN(INKEY$) <> 0 THEN GOTO skip_intro
SLEEP 5
palette_fade_out
skip_intro:
CLS
frame_src = "INTRSCRN.PLT"
palette_apply
palette_darken
DEF SEG = &HA000
BLOAD "INTRSCRN.BLD", 0
DEF SEG
palette_fade_in
mouse_reset
g_mouse_rect_a_min_y = 2: g_mouse_rect_a_min_x = 2: g_mouse_rect_a_max_y = &HBA: g_mouse_rect_a_max_x = &H12F: mouse_set_limits g_mouse_rect_a_min_y, g_mouse_rect_a_min_x, g_mouse_rect_a_max_y, g_mouse_rect_a_max_x
mouse_show
menu_loop:
mouse_poll g_mouse_y, g_mouse_x, g_mouse_left, g_mouse_right
g_menu_hit_y = g_mouse_y
g_menu_hit_x = g_mouse_x
IF g_menu_hit_y > 45 AND g_menu_hit_y < 64 AND g_menu_hit_x > 49 AND g_menu_hit_x < 251 AND g_mouse_left <> 0 THEN GOTO menu_new
IF g_menu_hit_y > 63 AND g_menu_hit_y < 80 AND g_menu_hit_x > 49 AND g_menu_hit_x < 251 AND g_mouse_left <> 0 THEN GOTO menu_intro
IF g_menu_hit_y > 79 AND g_menu_hit_y < 96 AND g_menu_hit_x > 49 AND g_menu_hit_x < 251 AND g_mouse_left <> 0 THEN GOTO menu_new2
IF g_menu_hit_y > 95 AND g_menu_hit_y < 112 AND g_menu_hit_x > 49 AND g_menu_hit_x < 251 AND g_mouse_left <> 0 THEN GOTO menu_load
IF g_menu_hit_y > 111 AND g_menu_hit_y < 130 AND g_menu_hit_x > 49 AND g_menu_hit_x < 251 AND g_mouse_left <> 0 THEN GOTO menu_end
GOTO menu_loop
menu_new:
SOUND 3000, 1
SLEEP 1
mouse_hide
CLS
LOCATE 12, 1
FOR g_wait_ticks = 1 TO 99
frame_dst = INKEY$
NEXT g_wait_ticks
PRINT "       Welcome to Ultizurk III!"
LOCATE 25, 1
PRINT "(Tap ENTER to proceed:)";
wait_key1:
frame_dst = INKEY$
IF LEN(frame_dst) = 0 THEN GOTO wait_key1
SHELL "QUICKSTR"
CLS
frame_src = "INTRSCRN.PLT"
palette_apply
palette_darken
DEF SEG = &HA000
BLOAD "INTRSCRN.BLD", 0
DEF SEG
palette_fade_in
mouse_reset
g_mouse_rect_b_min_y = 2: g_mouse_rect_b_min_x = 2: g_mouse_rect_b_max_y = &HBA: g_mouse_rect_b_max_x = &H12F: mouse_set_limits g_mouse_rect_b_min_y, g_mouse_rect_b_min_x, g_mouse_rect_b_max_y, g_mouse_rect_b_max_x
mouse_show
GOTO menu_loop
menu_intro:
SOUND 3000, 1
SLEEP 1
mouse_hide
CLS
LOCATE 12, 1
FOR g_wait_ticks = 1 TO 99
frame_dst = INKEY$
NEXT g_wait_ticks
PRINT "          Our tale begins..."
LOCATE 25, 1
PRINT "(Tap ENTER to proceed through intro.)";
wait_key2:
frame_dst = INKEY$
IF LEN(frame_dst) = 0 THEN GOTO wait_key2
SHELL "PRNTTITL"
CLS
frame_src = "INTRSCRN.PLT"
palette_apply
palette_darken
DEF SEG = &HA000
BLOAD "INTRSCRN.BLD", 0
DEF SEG
palette_fade_in
mouse_reset
g_mouse_rect_c_min_y = 2: g_mouse_rect_c_min_x = 2: g_mouse_rect_c_max_y = &HBA: g_mouse_rect_c_max_x = &H12F: mouse_set_limits g_mouse_rect_c_min_y, g_mouse_rect_c_min_x, g_mouse_rect_c_max_y, g_mouse_rect_c_max_x
mouse_show
GOTO menu_loop
menu_new2:
SOUND 3000, 1
SLEEP 1
CLOSE #2
OPEN "MENU.DAT" FOR RANDOM AS #2 LEN = 6
action = "NEW"
PUT #2, 1, action
CLOSE #2
CHAIN "ULTIZURK"
menu_load:
LOCATE 25, 1
SOUND 3000, 1
SLEEP 1
CLOSE #2
OPEN "MENU.DAT" FOR RANDOM AS #2 LEN = 6
action = "LOAD"
PUT #2, 1, action
CLOSE #2
CHAIN "ULTIZURK"
menu_end:
END
fade_music:
FOR g_fade_pass = 1 TO 2
FOR g_fade_timer_b = 1 TO 1
PLAY "T195 ML O0"
FOR g_fade_timer_a = 1 TO 20
PLAY "O0D32O2D32"
NEXT g_fade_timer_a
FOR g_fade_timer_a = 1 TO 6
PLAY "O0A32O2A32"
NEXT g_fade_timer_a
PLAY "P4"
FOR g_fade_timer_a = 1 TO 2
PLAY "O0G32O2G32"
NEXT g_fade_timer_a
PLAY "P32"
FOR g_fade_timer_a = 1 TO 2
PLAY "O0A32O2A32"
NEXT g_fade_timer_a
PLAY "P32"
FOR g_fade_timer_a = 1 TO 2
PLAY "O0B-32O2B-32"
NEXT g_fade_timer_a
PLAY "P32"
FOR g_fade_timer_a = 1 TO 20
PLAY "O0B-32O2B-32"
NEXT g_fade_timer_a
FOR g_fade_timer_a = 1 TO 5
PLAY "O0D#32O2D#32"
NEXT g_fade_timer_a
PLAY "P4"
NEXT g_fade_timer_b
PLAY "P2"
NEXT g_fade_pass
RETURN
music2:
PLAY "MBT205MSO4E8E8E4B4B4B2MLA8G8A4B4>C4<B4MSG4G4MLF#4G4A4F#4E4D4E2P2"
PLAY "MBT205MSO4E8E8E4B4B4B2MLA8G8A4B4>C4<B4MSG4G4MLF#4G4A4F#4E4D4E2P2"
PLAY "MSB4>E2E8E8<B2B8B8ML>C4D4E4<B4MSG4G4MLF#4G4A4F#4E4D4E2P2"
PLAY "MSB4>E2E8E8<B2B8B8ML>C4D4E4<B4MSG4G4MLF#4G4A4F#4E4D4E2P2"
RETURN

SUB palette_fade_in
FOR v! = 0.01 TO 1 STEP g_fade_step
DEF SEG = VARSEG(pal(0))
ofs = 0
FOR i = 0 TO 255
OUT &H3C8, i
OUT &H3C9, PEEK(ofs) * v!
OUT &H3C9, PEEK(ofs + 1) * v!
OUT &H3C9, PEEK(ofs + 2) * v!
ofs = ofs + 3
NEXT i
DEF SEG
NEXT v!
END SUB

SUB palette_fade_in_cued
k = 0
FOR v! = 0.01 TO 1 STEP g_fade_step
DEF SEG = VARSEG(pal(0))
ofs = 0
FOR i = 0 TO 255
OUT &H3C8, i
OUT &H3C9, PEEK(ofs) * v!
OUT &H3C9, PEEK(ofs + 1) * v!
OUT &H3C9, PEEK(ofs + 2) * v!
ofs = ofs + 3
NEXT i
DEF SEG
k = k + 1
IF k = 1 OR k = 5 OR k = 10 OR k = 15 THEN
PLAY "T200 ML O0"
FOR step_t = 1 TO 15
PLAY "O0D32O2D32"
NEXT step_t
END IF
NEXT v!
END SUB

SUB palette_fade_out
FOR v! = 1 TO 0.01 STEP -g_fade_step
DEF SEG = VARSEG(pal(0))
ofs = 0
FOR i = 0 TO 255
OUT &H3C8, i
OUT &H3C9, PEEK(ofs) * v!
OUT &H3C9, PEEK(ofs + 1) * v!
OUT &H3C9, PEEK(ofs + 2) * v!
ofs = ofs + 3
NEXT i
DEF SEG
NEXT v!
END SUB

SUB palette_darken
v! = 0.01
DEF SEG = VARSEG(pal(0))
ofs = 0
FOR i = 0 TO 255
OUT &H3C8, i
OUT &H3C9, PEEK(ofs) * v!
OUT &H3C9, PEEK(ofs + 1) * v!
OUT &H3C9, PEEK(ofs + 2) * v!
ofs = ofs + 3
NEXT i
DEF SEG
END SUB

SUB mouse_set_limits (miny, minx, maxy, maxx)
video_mode_info g_video_class_a, g_video_columns_a
g_video_class_saved = g_video_class_a
IF g_video_class_saved = 0 THEN
miny = miny - 8
minx = minx - 8
maxy = maxy - 8
maxx = maxx - 8
ELSEIF g_video_class_saved = 1 OR g_video_class_saved = 7 OR g_video_class_saved = 13 THEN
minx = minx * 2
maxx = maxx * 2
ELSEIF g_video_class_saved = 2 OR g_video_class_saved = 3 OR g_video_class_saved = 4 OR g_video_class_saved = 8 OR g_video_class_saved = 9 OR g_video_class_saved = 10 OR g_video_class_saved = 11 OR g_video_class_saved = 12 THEN
GOTO after_limits
END IF
after_limits:
g_mouse_param_ax_a = 7: g_mouse_param_bx_a = 0: mouse_call g_mouse_param_ax_a, g_mouse_param_bx_a, minx, maxx
g_mouse_param_ax_b = 8: g_mouse_param_bx_b = 0: mouse_call g_mouse_param_ax_b, g_mouse_param_bx_b, miny, maxy
END SUB

SUB mouse_call (axr, bxr, cxr, dxr)
IF g_mouse_state = 0 THEN
DEF SEG = 0
g_mouse_handler_seg = PEEK(&HCF) * 256& + PEEK(&HCE)
g_mouse_handler_off = PEEK(&HCD) * 256& + PEEK(&HCC)
DEF SEG = g_mouse_handler_seg
IF (g_mouse_handler_seg = 0 AND g_mouse_handler_off = 0) OR PEEK(g_mouse_handler_off) = &HCF THEN
g_mouse_changed = 0
g_mouse_state = -1
DEF SEG
END IF
END IF
IF g_mouse_changed = 0 AND g_mouse_state = -1 THEN
EXIT SUB
END IF
g_mouse_regs.ax = axr
g_mouse_regs.bx = bxr
g_mouse_regs.cx = cxr
g_mouse_regs.dx = dxr
g_mouse_int_no = &H33: CALL INTERRUPT(g_mouse_int_no, g_mouse_regs, g_mouse_regs)
axr = g_mouse_regs.ax
bxr = g_mouse_regs.bx
cxr = g_mouse_regs.cx
dxr = g_mouse_regs.dx
IF g_mouse_state <> 0 THEN EXIT SUB
IF axr AND NOT g_mouse_state THEN
g_mouse_changed = -1
DEF SEG
END IF
g_mouse_state = -1
END SUB

SUB mouse_hide
mouse_call 2, 0, 0, 0
END SUB

SUB mouse_reset
b = 0: c = 0: d = 0
mouse_call a, b, c, d
IF a = 0 THEN
ans = MSGBOX("Mouse not present or mouse driver not installed. End program?", 4, "Error")
IF ans = 6 THEN END
END IF
END SUB

SUB mouse_poll (y, x, left, right)
g_mouse_func = 3: mouse_call g_mouse_func, g_mouse_buttons, x, y
video_mode_info g_video_class_b, g_video_columns_b
g_video_class_copy = g_video_class_b
IF g_video_class_copy = 0 THEN
y = y / 8 + 1
x = x / 8 + 1
ELSEIF g_video_class_copy = 1 OR g_video_class_copy = 7 OR g_video_class_copy = 13 THEN
x = x / 2
ELSEIF g_video_class_copy = 2 OR g_video_class_copy = 3 OR g_video_class_copy = 4 OR g_video_class_copy = 8 OR g_video_class_copy = 9 OR g_video_class_copy = 10 OR g_video_class_copy = 11 OR g_video_class_copy = 12 THEN
GOTO after_video
END IF
after_video:
IF g_mouse_buttons AND 1 THEN
left = -1
ELSE
left = 0
END IF
IF g_mouse_buttons AND 2 THEN
right = -1
ELSE
right = 0
END IF
END SUB

SUB mouse_show
mouse_call 1, 0, 0, 0
END SUB

SUB palette_apply
DEF SEG = VARSEG(pal(0))
BLOAD frame_src, VARPTR(pal(0))
ofs = 0
DEF SEG = VARSEG(pal(0))
FOR i = 0 TO 255
OUT &H3C8, i
OUT &H3C9, PEEK(ofs)
OUT &H3C9, PEEK(ofs + 1)
OUT &H3C9, PEEK(ofs + 2)
ofs = ofs + 3
NEXT i
DEF SEG
END SUB

SUB video_mode_info (mode, columns)
DIM regs AS RegType
regs.ax = &HF00
intno = &H10: CALL INTERRUPT(intno, regs, regs)
columns = (regs.ax AND &HFF00) \ &H100
mode = regs.ax AND &HFF
SELECT CASE mode
CASE 3
mode = 0
CASE 4
mode = 1
CASE 6
mode = 2
CASE 13
mode = 7
CASE 14
mode = 8
CASE 15
mode = 10
CASE 16
mode = 9
CASE 17
mode = 11
CASE 18
mode = 12
CASE 19
mode = 13
CASE ELSE
mode = 3
END SELECT
END SUB

SUB probe_screen_mode
ON LOCAL ERROR RESUME NEXT
FOR i = 12 TO 0 STEP -1
SCREEN i
IF ERR = 0 THEN EXIT SUB
NEXT i
END SUB
