;-------------------------------------------------------------------------------
; Atari ST 68000 Assembly Language - Hello Char (BIOS/GEMDOS Hybrid)
;
; This program displays a "Hello, world!" message on the Atari ST console.
; It then waits for a key press before terminating, allowing the user to read
; the output.
;
; This version uses a loop to print the string character by character using
; the BIOS Bconout function (trap #13). It waits for a key press using the
; BIOS Bconin function (trap #13) and finally terminates using the GEMDOS
; Pterm0 function (trap #1).
;
; Assembler: Compatible with most 68k assemblers (e.g., DevPac, GFA-Assembler)
;
; Author: Andy McCall, mailme@andymccall.co.uk
; Date: July 8, 2025
;-------------------------------------------------------------------------------

; Program entry point. For a .PRG file, the loader handles relocation.
; The 'start' label marks where execution begins.
start:

	; --- Call BIOS Bconout (Function #3) to print the character ---
	; Bconout expects the character to be printed on the stack.
	; It also needs the console device ID (2 for console).

	move.w	#'A',-(a7)		; Push the character (from D0) onto the stack
	move.w	#2,-(a7)		; Push the device ID (2 = console) onto the stack
	move.w	#3,-(a7)		; Push the BIOS function number (3 = Bconout) onto the stack
	trap	#13			; Execute a BIOS call (trap #13)

	; Clean up the stack after the BIOS call.
	; Bconout consumed 3 words (6 bytes) from the stack.
	addq.l	#6,a7

	; --- Call BIOS Bconin (Function #2) to wait for a key press ---
	; Bconin waits for a character from the console and returns it in D0.
	; We don't use the returned character, just the pause effect.

	move.w	#2,-(a7)		; Push the device ID (2 = console) onto the stack
	move.w	#2,-(a7)		; Push the BIOS function number (2 = Bconin) onto the stack
	trap	#13			; Execute a BIOS call (trap #13)

	; Clean up the stack after the BIOS call.
	; Bconin consumed 2 words (4 bytes) from the stack.
	addq.l	#4,a7

	; --- Terminate the program using GEMDOS Pterm0 (Function #0) ---
	; Pterm0 returns control to the operating system (e.g., GEM desktop).

	clr.w	-(a7)			; Push the GEMDOS function number (0 = Pterm0) onto the stack
	trap	#1			; Execute a GEMDOS call (trap #1)

;-------------------------------------------------------------------------------
; End of Assembly File
;-------------------------------------------------------------------------------
; END directive (optional, but good practice for some assemblers)
; END
