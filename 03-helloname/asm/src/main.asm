;-------------------------------------------------------------------------------
; Atari ST 68000 Assembly Language - Hello Name! Application
;
; This program demonstrates user input and dynamic string output on the
; Atari ST console.
;
; It performs the following steps:
; 1. Clears the screen and sets the cursor.
; 2. Prompts the user to enter their name.
; 3. Reads characters from the keyboard until the Enter key is pressed,
;    storing them in a buffer and echoing them to the screen.
; 4. Constructs and displays a personalized "Hello, <name>!" message.
; 5. Waits for any key press before terminating, allowing the user to
;    read the output.
; 6. Terminates cleanly using a GEMDOS call.
;
; Assembler: Compatible with most 68k assemblers (e.g., DevPac, GFA-Assembler)
;
; Author: Andy McCall, mailme@andymccall.co.uk (original base)
;         Gemini (modifications for Hello Name functionality)
; Date: July 9, 2025
;-------------------------------------------------------------------------------

; Define constants for buffer sizes
MAX_NAME_LEN = 79               ; Maximum characters for name (excluding null terminator)
NAME_BUFFER_SIZE = MAX_NAME_LEN + 1 ; Total buffer size including null terminator

; Program entry point. For a .PRG file, the loader handles relocation.
; The 'start' label marks where execution begins.
start:
	; --- Clear Screen and Set Cursor ---
	; Use BIOS Bconout escape sequences to clear the screen and home the cursor.
	move.l	#cls,a3             ; Load address of 'cls' string into A3
	jsr	outstr              ; Call subroutine to print the string

	; Use BIOS Bconout escape sequence to turn the cursor on.
	move.l	#cursor_on,a3       ; Load address of 'cursor_on' string into A3
	jsr	outstr              ; Call subroutine to print the string

	; --- Prompt for User's Name ---
	; Display the message "Please enter your name: ".
	move.l	#prompt_msg,a3      ; Load address of prompt message into A3
	jsr	outstr              ; Call subroutine to print the prompt

	; --- Read User's Name ---
	; Call the subroutine to read characters from the keyboard into 'name_buffer'.
	jsr	read_name           ; Call subroutine to read the name

	; --- Print a Newline after user input ---
	; This ensures "Hello, <name>!" appears on a new line.
	move.l	#newline_str,a3     ; Load address of newline string into A3
	jsr	outstr              ; Call subroutine to print the newline

	; --- Print "Hello, <name>!" Message ---
	; First, print the "Hello, " prefix.
	move.l	#hello_prefix,a3    ; Load address of "Hello, " string into A3
	jsr	outstr              ; Call subroutine to print the prefix

	; Next, print the user's entered name.
	move.l	#name_buffer,a3     ; Load address of the name buffer into A3
	jsr	outstr              ; Call subroutine to print the name

	; Finally, print the "!" suffix followed by a newline.
	move.l	#hello_suffix,a3    ; Load address of "!" and newline string into A3
	jsr	outstr              ; Call subroutine to print the suffix

	; --- Wait for a Key Press Before Terminating ---
	; This uses the BIOS Bconin function (trap #13, function #2).
	; It waits for a character to be typed on the console, pausing execution.
	move.l	#$20002,-(a7)		; Push parameters for Bconin onto the stack:
	                            ; $20002 -> (Device ID 2 = console) and (Function #2 = Bconin)
	trap	#13                 ; Execute a BIOS call (trap #13)
	addq.l	#4,a7               ; Clean up the 4 bytes (2 words) pushed onto the stack.

	; --- Terminate the Program ---
	; This uses the GEMDOS Pterm0 function (trap #1, function #0).
	; It returns control to the operating system (e.g., GEM desktop).
	move.l	#0,-(sp)		    ; Push GEMDOS function number 0 (Pterm0) onto the stack.
	                            ; The '0' also serves as the program's exit code.
	trap	#1                  ; Execute a GEMDOS call (trap #1)

;-------------------------------------------------------------------------------
; Subroutines
;-------------------------------------------------------------------------------

; read_name: Subroutine to read a string from the console into 'name_buffer'.
; Input: None
; Output: 'name_buffer' contains the entered string (null-terminated).
;         Characters are echoed to the screen.
; Returns: via RTS
read_name:
	; --- Clear the name buffer before reading ---
	; This ensures no old data remains from previous runs.
	lea	name_buffer,a0      ; A0 points to the start of the buffer
	move.w	#NAME_BUFFER_SIZE-1,d6 ; D6 = counter for clearing (size - 1 for dbra)
.clear_buffer_loop:
	clr.b	(a0)+               ; Clear byte at (A0) and then increment A0
	dbra	d6,.clear_buffer_loop ; Loop until the entire buffer is cleared

	lea	name_buffer,a1      ; A1 points to the start of the 'name_buffer' for input
	move.w	#MAX_NAME_LEN-1,d7  ; D7 = maximum characters to read (loop counter)

.read_loop:
	clr.l	d0                  ; Explicitly clear D0 before Bconin to ensure no garbage
	; --- Call BIOS Bconin (Function #2) to read a single character ---
	move.w	#2,-(sp)            ; Push device ID (2 = console)
	move.w	#2,-(sp)            ; Push BIOS function #2 (Bconin)
	trap	#13                 ; Execute BIOS call (waits for key press)
	addq.l	#4,sp               ; Clean up stack (2 words / 4 bytes)

	; Character read is now in D0.w (lower byte)
	cmp.b	#$0D,d0             ; Compare the character with Carriage Return ($0D, Enter key)
	beq.s	.end_read           ; If it's CR, branch to .end_read to terminate input

	; --- Echo character using BIOS Bconout (Function #3) ---
	; This prints the character the user just typed back to the screen.
	move.w	d0,-(sp)            ; Push the character to be echoed
	move.w	#2,-(sp)            ; Push device ID (2 = console)
	move.w	#3,-(sp)            ; Push BIOS function #3 (Bconout)
	trap	#13                 ; Execute BIOS call
	addq.l	#6,sp               ; Clean up stack (3 words / 6 bytes)

	; Store character in buffer and update pointer
	move.b	d0,(a1)+            ; Store the character in the buffer at (A1) and then increment A1
	dbra	d7,.read_loop       ; Decrement D7 (character counter) and branch back to .read_loop
	                            ; if D7 is not -1 (i.e., buffer limit not reached)

.end_read:
	; --- Output a newline when Enter is pressed ---
	; This provides immediate feedback that input was registered and moves cursor.
	move.w	#13,-(sp)           ; Push Carriage Return ($0D)
	move.w	#2,-(sp)            ; Push device ID (2 = console)
	move.w	#3,-(sp)            ; Push BIOS function #3 (Bconout)
	trap	#13                 ; Execute BIOS call
	addq.l	#6,sp               ; Clean up stack (3 words / 6 bytes)

	move.w	#10,-(sp)           ; Push Line Feed ($0A)
	move.w	#2,-(sp)            ; Push device ID (2 = console)
	move.w	#3,-(sp)            ; Push BIOS function #3 (Bconout)
	trap	#13                 ; Execute BIOS call
	addq.l	#6,sp               ; Clean up stack (3 words / 6 bytes)

	clr.b	(a1)                ; Null-terminate the string in the buffer.
	                            ; This is crucial for 'outstr' to know where the string ends.
	rts                         ; Return from subroutine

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

; Buffer for storing the user's entered name.
; 'ds.b' reserves uninitialized bytes.
name_buffer:
	ds.b	NAME_BUFFER_SIZE    ; Reserve bytes for the name + null terminator

; Console Control Strings (Null-terminated)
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

newline_str:
	dc.b	13,10,0             ; Carriage Return and Line Feed, then null.

; Program Messages (Null-terminated)
prompt_msg:
	dc.b	"Please enter your name: ",0

hello_prefix:
	dc.b	"Hello, ",0

hello_suffix:
	dc.b	"!",13,10,0         ; "!" followed by Carriage Return and Line Feed, then null.

;-------------------------------------------------------------------------------
; End of Assembly File
;-------------------------------------------------------------------------------
; END directive (optional, but good practice for some assemblers)
; END
