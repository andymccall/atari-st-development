;-------------------------------------------------------------------------------
; Atari ST 68000 Assembly Language - Graphics and Text Demonstration
;
; This program demonstrates basic graphics drawing using the Atari ST's A-Line
; routines (part of the VDI/GEM system) and console output using BIOS calls.
; It draws a predefined set of lines, prints a message, and then waits for
; user input before terminating.
;
; Key Features:
; - Uses A-Line equates for VDI/graphics parameters.
; - Initializes A-Line system.
; - Sets VDI attributes (colors, line style, write mode).
; - Draws a complex shape using a series of line segments.
; - Prints a multi-line message to the console.
; - Waits for a key press before exiting.
; - Terminates cleanly using a GEMDOS call.
;
; Assembler: Compatible with most 68k assemblers (e.g., DevPac, GFA-Assembler)
;
; Author: Andy McCall, mailme@andymccall.co.uk
; Date: July 8, 2025
;-------------------------------------------------------------------------------

;;;-----------------------------------------------------------------------------
;;; A-Line Equates (VDI/GEM System Call Entry Points)
;;; These are specific entry points for the A-Line trap handler, which provides
;;; access to VDI (Virtual Device Interface) functions.
;;;-----------------------------------------------------------------------------
Init	= $A000                 ; VDI Init - initializes the VDI system.
ALine	= $A003                 ; VDI Line - draws a line segment.

;;;-----------------------------------------------------------------------------
;;; A-Line Variables (Offsets from A0 for VDI Parameter Block)
;;; When A-Line (VDI) functions are called, the address register A0 points
;;; to a parameter block in memory. These equates define the offsets within
;;; that block for various VDI attributes and parameters.
;;;-----------------------------------------------------------------------------
COLBIT0 = $18                   ; Offset for color register 0 (foreground color)
COLBIT1 = $1A                   ; Offset for color register 1
COLBIT2 = $1C                   ; Offset for color register 2 (background color)
COLBIT3 = $1E                   ; Offset for color register 3
LSTLIN	= $20                   ; Offset for line end style (e.g., pixel, arrow)
LNMASK	= $22                   ; Offset for line style mask (e.g., solid, dotted)
WMODE	= $24                   ; Offset for write mode (e.g., replace, OR, XOR)
X1	= $26                   ; Offset for X1 coordinate (start X of line)
                                ; X2, Y1, Y2 follow sequentially.
                                ; X1 = $26, Y1 = $28, X2 = $2A, Y2 = $2C

;-------------------------------------------------------------------------------
; Program Entry Point
; Execution begins here.
;-------------------------------------------------------------------------------
	; Clear the screen and reset cursor using BIOS Bconout escape sequences.
	; The 'cls' string contains ASCII escape codes for clear screen and home cursor.
	move.l	#cls,a3             ; Load address of 'cls' string into A3
	jsr	outstr              ; Call subroutine to print the string

	; --- A-Line Initialization ---
	; This section initializes the A-Line system, which is necessary before
	; making any VDI/graphics calls.
	dc.w	Init                ; Execute the A-Line Init entry point.
	                            ; This is a special A-Line instruction, not a 68k opcode.
	                            ; It sets up A0 to point to the VDI parameter block.

	; --- Set VDI Attributes ---
	; These instructions set various VDI attributes by writing directly to
	; the parameter block pointed to by A0.

	move.l	#1,COLBIT0(a0)      ; Set foreground color (COLBIT0) to color index 1 (e.g., black)
	clr.l	d0                  ; Clear D0 (sets it to 0)
	move.l	d0,COLBIT2(a0)      ; Set background color (COLBIT2) to color index 0 (e.g., white)
	move.w	d0,LSTLIN(a0)		; Set line end style (LSTLIN) to 0 (pixel)
	move.w	#$FFFF,LNMASK(a0)	; Set line style mask (LNMASK) to $FFFF (solid line)
	move.w	d0,WMODE(a0)		; Set write mode (WMODE) to 0 (replace mode)

	lea.l	X1(a0),a3	    	; Load the effective address of X1 (first coordinate in param block) into A3.
	                            ; A3 will now point to the memory location where line coordinates
	                            ; (X1, Y1, X2, Y2) need to be placed for the ALine call.

	; --- Graphics Drawing Loop ---
	; This loop reads coordinate pairs from the 'gfx' data and draws lines.
	; The 'gfx' data is structured as (X, Y) pairs for line segments.
	; A '0,0' pair indicates the end of a line segment and the start of a new disconnected one.

	move.w	#gfx_pt_count-2,d3  ; Initialize D3 with the number of coordinate pairs to process
	                            ; (gfx_pt_count / 2) - 1, as dbra counts down.
	                            ; -2 because dbra counts from N to -1 (N+1 iterations).
	move.l	#gfx,a4             ; Load the address of the graphics data ('gfx') into A4.
	                            ; A4 will be used as a pointer to read the graphics data.

	jsr	read_val            ; Call 'read_val' to read the first (X,Y) pair from 'gfx'
	                            ; and store it as X2, Y2 in the VDI parameter block.
	                            ; (Note: The first pair is treated as the *end* of the first line,
	                            ; effectively setting the starting point for the first line segment).

	move.l	4(a3),(a3)          ; Copy the X2,Y2 values (at X1+4) to X1,Y1 (at X1).
	                            ; This sets up the first line segment: (X1,Y1) = (X2,Y2) from read_val,
	                            ; so the first line starts where the 'pseudo-previous' one ended.

drawlp:
	jsr	read_val            ; Read the next (X,Y) pair from 'gfx' into X2,Y2 in the VDI param block.
	bne	ok                  ; If the character read (in D0 from read_val) is not zero (not end of line), branch to 'ok'.

	; If D0 was 0 (end of a line segment, start of a new one):
	jsr	read_val            ; Read the next (X,Y) pair (which should be the actual start of the new line)
	subq	#1,d3               ; Decrement D3 (as we effectively consumed an extra pair for the 0,0 marker)
	jmp	next                ; Jump to 'next' to prepare for the next iteration.

ok:	dc.w	ALine               ; If D0 was not 0, execute the A-Line Line entry point.
	                            ; This is a special A-Line instruction that draws a line from
	                            ; (X1,Y1) to (X2,Y2) using the current VDI attributes.

next:
	move.l	4(a3),(a3)          ; Copy the just-drawn line's end point (X2,Y2) to be the
	                            ; start point (X1,Y1) for the *next* line segment.
	dbra	d3,drawlp           ; Decrement D3 and branch back to 'drawlp' if D3 >= 0.
	                            ; This loop continues until all coordinate pairs are processed.

; After the drawing loop completes:
skip:
	; --- Wait for a Key Press ---
	; This uses the BIOS Bconin function (trap #13, function #2).
	; It waits for a character to be typed on the console.
	move.l	#$20002,-(a7)		; Push parameters for Bconin onto the stack:
	                            ; $20002 -> (Device ID 2 = console) and (Function #2 = Bconin)
	trap	#13                 ; Execute a BIOS call (trap #13)
	addq.l	#4,a7               ; Clean up the 4 bytes (2 words) pushed onto the stack.

	; --- Print "Now waiting for the world to press a key..." message ---
	move.l	#cursor_on,a3       ; Load address of 'cursor_on' string into A3
	jsr	outstr              ; Call subroutine to print the message

	; --- Terminate Program ---
	; This uses the GEMDOS Pterm0 function (trap #1, function #0).
	; It returns control to the operating system (e.g., GEM desktop).
	move.l	#0,-(sp)		    ; Push GEMDOS function number 0 (Pterm0) onto the stack.
	                            ; The '0' also serves as the program's exit code.
	trap	#1                  ; Execute a GEMDOS call (trap #1)

;-------------------------------------------------------------------------------
; Subroutines
;-------------------------------------------------------------------------------

; read_val: Subroutine to read a 2-byte (X,Y) coordinate pair from 'gfx' data.
; Input: A4 points to the current position in 'gfx' data.
; Output:
;   D0.b: The last byte read (used to check for null terminator).
;   (A3+4): X coordinate (stored at X2 offset in VDI param block).
;   (A3+6): Y coordinate (stored at Y2 offset in VDI param block).
;   A4: Incremented to point to the next byte in 'gfx'.
; Returns: via RTS
read_val:
	clr.w	d0                  ; Clear D0.w to ensure higher bits are zero for byte operations.
	move.b	(a4)+,d0            ; Read a byte from (A4) into D0.b, then increment A4.
	add.w	#gfx_x_bias,d0      ; Add gfx_x_bias to the X coordinate (in D0.w).
	                            ; This adjusts the X position, likely centering or offsetting the drawing.
	move.w	d0,4(a3)            ; Store the adjusted X coordinate into the X2 position (X1+4)
	                            ; in the VDI parameter block (pointed to by A3).

	clr.w	d0                  ; Clear D0.w again.
	move.b	(a4)+,d0            ; Read the next byte (Y coordinate) from (A4) into D0.b, then increment A4.
	move.w	d0,6(a3)            ; Store the Y coordinate into the Y2 position (X1+6)
	                            ; in the VDI parameter block.
	rts                         ; Return from subroutine.

; outstr: Subroutine to print a null-terminated string to the console.
; Input: A3 points to the null-terminated string.
; Output: String printed to console.
; Returns: via RTS
outstr:
	clr.w	d0                  ; Clear D0.w.
	move.b	(a3)+,d0            ; Read a byte from (A3) into D0.b, then increment A3.
	beq	.done               ; If the byte read is 0 (null terminator), branch to .done.

	; --- Call BIOS Bconout (Function #3) to print the character ---
	; Bconout expects the character to be printed on the stack.
	; It also needs the console device ID (2 for console).
	move.w	d0,-(sp)            ; Push the character (from D0.w) onto the stack.
	move.l	#$30002,-(sp)       ; Push parameters for Bconout onto the stack:
	                            ; $30002 -> (Device ID 2 = console) and (Function #3 = Bconout)
	trap	#13                 ; Execute a BIOS call (trap #13).
	addq.l	#6,sp               ; Clean up the 6 bytes (3 words) pushed onto the stack.
	jmp	outstr              ; Jump back to the beginning of 'outstr' to process the next character.
.done:
	rts                         ; Return from subroutine when null terminator is found.

;-------------------------------------------------------------------------------
; Data Section
;-------------------------------------------------------------------------------

;;; Graphics Data Parameters
gfx_x_bias	= $2e               ; X-coordinate bias for graphics data.
                                ; This value is added to X coordinates read from 'gfx'.
gfx_pt_count	= $e3               ; Total number of bytes in the 'gfx' data.
                                ; This is used to determine the loop count for drawing.

;;; Graphics Data
; This is raw byte data representing (X, Y) coordinate pairs for drawing lines.
; Each pair is 2 bytes: X then Y.
; A (0,0) pair indicates the end of a continuous line segment and the start
; of a new, disconnected one.
gfx:	dc.b	$2F,$78,$40,$90,$4B,$AB,$6D,$B1,$7A,$AE,$8A,$99,$91,$8B
	dc.b	$88,$92,$83,$94,$72,$95,$67,$91,$5C,$87,$56,$76,$56,$6D
	dc.b	$5D,$6D,$5F,$6A,$65,$6A,$65,$68,$68,$68,$68,$6A,$6B,$6A
	dc.b	$6B,$68,$6D,$68,$71,$6D,$71,$73,$6D,$7D,$70,$7F,$76,$81
	dc.b	$78,$81,$81,$7F,$7F,$7D,$7C,$7D,$7A,$7D,$77,$7D,$74,$7D
	dc.b	$74,$73,$75,$68,$72,$63,$6C,$63,$5F,$63,$58,$65,$57,$62
	dc.b	$5E,$5C,$65,$5B,$75,$53,$7E,$59,$91,$5F,$96,$61,$9C,$6B
	dc.b	$9D,$70,$A2,$74,$A4,$74,$A5,$76,$A4,$77,$A2,$77,$A0,$7A
	dc.b	$9C,$7E,$9B,$82,$98,$84,$9C,$8D,$98,$A5,$9C,$A5,$9C,$AF
	dc.b	$A4,$B3,$C2,$B3,$BA,$A2,$BC,$A0,$B8,$9E,$B3,$86,$B1,$7F
	dc.b	$A8,$6F,$AC,$6B,$A4,$5E,$A4,$54,$A7,$4F,$D8,$4E,$AC,$45
	dc.b	$AC,$43,$E9,$3B,$A7,$3B,$9E,$37,$CC,$12,$8C,$2F,$7E,$2D
	dc.b	$75,$0F,$6D,$2E,$5D,$2F,$1D,$12,$4C,$35,$4C,$37,$44,$3B
	dc.b	$01,$3B,$3F,$43,$3F,$45,$10,$4F,$43,$4F,$48,$55,$3F,$6C
	dc.b	$2F,$78,$00,$00,$14,$4E,$40,$4A,$3F,$44,$00,$00,$04,$3C
	dc.b	$40,$3F,$44,$3C,$00,$00,$1F,$12,$58,$33,$56,$38,$5C,$37
	dc.b	$62,$2E,$00,$00,$7D,$2D,$71,$33,$87,$35,$95,$39,$95,$31
	dc.b	$CC,$12,$00,$00,$9F,$38,$9F,$3E,$A8,$44,$A9,$3E,$E8,$3B
	dc.b	$00,$00,$AB,$43,$AB,$4A,$D8,$4E,$00,$00,$A7,$69,$A1,$5C
	dc.b	$9E,$4E,$A6,$48,$A3,$45,$9A,$4B,$97,$49,$9C,$40,$98,$3E
	dc.b	$91,$47,$8B,$46,$8E,$3C,$88,$3A,$86,$45,$7D,$44,$7D,$39
	dc.b	$78,$39,$78,$44,$71,$45,$71,$3A,$6C,$3A,$6D,$44,$64,$44
	dc.b	$60,$3B,$5C,$3C,$5F,$45,$58,$47,$51,$3E,$4E,$40,$54,$4A
	dc.b	$58,$4A,$64,$47,$54,$4E,$4F,$55,$53,$58,$5E,$59,$68,$55
	dc.b	$70,$51,$76,$4D,$85,$58,$90,$5C,$98,$5D,$9C,$5E,$A0,$62
	dc.b	$A3,$66,$A4,$6A,$A7,$6A,$00,$00,$80,$68,$80,$67,$82,$64
	dc.b	$89,$63,$90,$64,$94,$68,$92,$6A,$8F,$6A,$8D,$68,$8B,$68
	dc.b	$8D,$68,$8B,$68,$88,$69,$87,$68,$85,$68,$85,$6A,$80,$68
	dc.b	$00,$00,$4C,$94,$50,$81,$52,$81,$52,$95,$4C,$94,$00,$00
	dc.b	$68,$86,$6A,$86,$73,$83,$76,$83,$7B,$84,$7C,$83,$81,$84
	dc.b	$88,$86,$81,$86,$7D,$86,$7B,$86,$78,$86,$76,$86,$71,$86
	dc.b	$70,$87,$71,$89,$7E,$8A,$7A,$8C,$78,$8C,$74,$8B,$71,$8C
	dc.b	$6D,$89,$69,$86,$69,$86

;;; Console Control Strings (Null-terminated)
cls:	dc.b	27,'E',27,'f',0     ; ASCII escape codes:
	                            ; 27 = ESC
	                            ; 'E' = Clear screen
	                            ; 'f' = Home cursor
	                            ; 0 = Null terminator

cursor_on:
	dc.b	27,'e',0            ; ASCII escape codes:
	                            ; 27 = ESC
	                            ; 'e' = Turn cursor ON
	                            ; 0 = Null terminator
