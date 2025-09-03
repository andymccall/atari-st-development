;-------------------------------------------------------------------------------
; Atari ST 68000 Assembly Language - Development Environment Test Program
;
; This is a minimal program designed specifically for testing the Atari ST
; development environment, including the assembler, makefile, and emulator.
; It performs a simple action (waits for a key press) and then terminates,
; allowing for quick verification of the toolchain setup.
;
; It uses the BIOS Bconin function (trap #13) to wait for a key press and
; terminates using the GEMDOS Pterm0 function (trap #1).
;
; Assembler: Compatible with most 68k assemblers (e.g., DevPac, GFA-Assembler)
;
; Author: Andy McCall, mailme@andymccall.co.uk
; Date: July 8, 2025
;-------------------------------------------------------------------------------

; Program entry point. For a .PRG file, the loader handles relocation.
; The 'start' label marks where execution begins.
start:
	
	; --- Call BIOS Bconin (Function #2) to wait for a key press ---
	; Bconin waits for a character from the console and returns it in D0.
	; In this test program, we use it simply to pause execution,
	; allowing the user to observe the program running before it exits.

	move.w	#2,-(a7)		; Push the device ID (2 = console) onto the stack
	move.w	#2,-(a7)		; Push the BIOS function number (2 = Bconin) onto the stack
	trap	#13			; Execute a BIOS call (trap #13)

	; Clean up the stack after the BIOS call.
	; Bconin consumed 2 words (4 bytes) from the stack.
	addq.l	#4,a7

	; --- Terminate the program using GEMDOS Pterm0 (Function #0) ---
	; Pterm0 returns control to the operating system (e.g., GEM desktop).
	; This ensures a clean exit from the test program.

	clr.w	-(a7)			; Push the GEMDOS function number (0 = Pterm0) onto the stack
	trap	#1			; Execute a GEMDOS call (trap #1)

;-------------------------------------------------------------------------------
; End of Assembly File
;-------------------------------------------------------------------------------
; END directive (optional, but good practice for some assemblers)
; END
