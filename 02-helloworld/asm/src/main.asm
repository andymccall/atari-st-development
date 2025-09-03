;-------------------------------------------------------------------------------
; Atari ST 68000 Assembly Language - Hello World (BIOS/GEMDOS Hybrid)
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
	; Load the address of the 'text_msg' string into address register A3.
	; A3 will be used as a pointer to iterate through the string.
	move.l	#text_msg,a3

; Loop to print each character of the string until a null terminator is found.
loop:
	; Clear the lower word of data register D0.
	; This is important because Bconout expects the character in the lower byte.
	clr.w	d0

	; Move the byte pointed to by A3 into the lower byte of D0, then
	; increment A3 to point to the next character.
	move.b	(a3)+,d0

	; Check if the character loaded into D0 is the null terminator (0).
	; If it is, branch to the 'done' label to exit the loop.
	beq.s	done

	; --- Call BIOS Bconout (Function #3) to print the character ---
	; Bconout expects the character to be printed on the stack.
	; It also needs the console device ID (2 for console).

	move.w	d0,-(a7)		; Push the character (from D0) onto the stack
	move.w	#2,-(a7)		; Push the device ID (2 = console) onto the stack
	move.w	#3,-(a7)		; Push the BIOS function number (3 = Bconout) onto the stack
	trap	#13			; Execute a BIOS call (trap #13)

	; Clean up the stack after the BIOS call.
	; Bconout consumed 3 words (6 bytes) from the stack.
	addq.l	#6,a7

	; Branch unconditionally back to the 'loop' to process the next character.
	bra.s	loop

; Code execution reaches here after the entire string has been printed.
done:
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
; DATA Section - Contains initialized data (strings, variables)
;-------------------------------------------------------------------------------

; Define the string to be displayed.
; 'dc.b' means "Define Constant Byte(s)".
; 13 ($0D) is Carriage Return, 10 ($0A) is Line Feed.
; The final '0' is the null terminator, which signals the end of the string.
text_msg:
	dc.b	"Hello, world!",13,10,13,10
	dc.b	"Now waiting for the world",13,10
	dc.b	"to press a key...",0

;-------------------------------------------------------------------------------
; End of Assembly File
;-------------------------------------------------------------------------------
; END directive (optional, but good practice for some assemblers)
; END
