//-------------------------------------------------------------------------------
// Atari ST C Language - Hello World Application
//
// This is a basic "Hello, World!" program written in C for the Atari ST.
// It demonstrates fundamental C programming constructs for this platform,
// typically compiled using a cross-compiler like GCC (MiNT/m68k-atari-mint)
// or an older native C compiler (e.g., Lattice C, Alcyon C).
//
// Key Features:
// - Includes standard input/output library (<stdio.h>).
// - Uses the 'main' function as the program's entry point.
// - Prints a string to the console using 'printf'.
// - Pauses execution, waiting for a character input using 'getchar'.
// - Returns 0 to indicate successful program termination.
//
// Author: Andy McCall, mailme@andymccall.co.uk
// Date: July 9, 2025
//-------------------------------------------------------------------------------

#include <stdio.h>  // Include the standard input/output library for printf and getchar

// main function: the entry point of the program
int main(void) {
	
	// printf function: Prints the string "Hello, World!" followed by a newline character (\n)
	// to the standard output (console).
	printf("Hello, World!\n");

	// getchar function: Reads a single character from the standard input (keyboard)
	// and waits until a character is entered. This is used here to pause the program
	// execution, allowing the user to see the output before the program closes.
	getchar();

	// return 0: Indicates that the program executed successfully.
	// This value is typically returned to the operating system.
	return 0;
}
