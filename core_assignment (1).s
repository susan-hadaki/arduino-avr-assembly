; Coursework of Susan Hadaki k26065107

; These are the ATmega328P register definitions used by the program.
.equ SREG, 0x3f
.equ PORTB, 0x05
.equ DDRB, 0x04
.equ PORTD, 0x0B
.equ DDRD, 0x0A


; This places the code at address 0, where the program will start.
.org 0

main:

; This initialises the microcontroller for the LED circuit. All the
; status flags are cleared and the data direction registers are
; configured so that PORTB bits 0-3 and PORTD bits 4-7 are used as
; outputs to drive the 8 LEDs.

	ldi r16, 0
	out SREG, r16

	ldi r16, 0x0F
	out DDRB, r16

	ldi r16, 0xF0
	out DDRD, r16

knumber:

; This section displays each number (from the k-number) for a second one
; by one. A subroutine was created for a display of one second despite
; the subroutine being only two lines since it is repeated a considerable
; amount of times.

	ldi r16, 0x02
	call secdisplay
	ldi r16, 0x06
	call secdisplay
	ldi r16, 0x00
	call secdisplay
	ldi r16, 0x06
	call secdisplay
	ldi r16, 0x05
	call secdisplay
	ldi r16, 0x01
	call secdisplay
	ldi r16, 0x00
	call secdisplay
	ldi r16, 0x07
	call secdisplay

; Provides a pause of one second between tasks.

	ldi r16, 0x00
	call secdisplay
	
	
initials:

; Each character is displayed one by one. A subroutine was not created
; for a display of 200ms like in the k-number section because this
; command is only required 3 times.

	ldi r16, 0x13
	call display
	call ms200
	ldi r16, 0x08
	call display
	call ms200
	ldi r16, 0x1B
	call display
	call ms200
	
; Provides a pause of one second between tasks.
	
	ldi r16, 0x00
	call secdisplay
	
	
morse:

; For this section, bit masking was used.

; r20 = iteration counter (1-50)
; r21 = odd/even mask (00000001)
; r22 = temporary register used for masking
; r23 = modulo 5 counter

	ldi r20, 0x00	; The iteration counter starts at 0 and is
			; incremented before each iteration, producing
			; iterations 1 to 50.
	ldi r21, 0x01	; Will be used as a bit mask which isolates only
			; bit 0. It's placed before the loop since it
			; won't be changed.
	ldi r23, 0x00	; Initialises register which will be used to
			; identify which iterations are multiples of 5.
	
morseloop:
	inc r20		; Increments to establish a new iteration.
	inc r23		; Also increments at the start of a new iteration
			; to keep track of multiples of 5 (it is reset
			; every 5 iterations).
	mov r22, r20	; The iteration counter is copied from r20 to r22
			; so it can be masked without modifying the
			; original value.
	and r22, r21	; Bit 0 of r22 is isolated since it is the bit
			; which identifies whether the integer is odd or
			; even.
	cpi r22, 0x00	; After masking, the result can only be 0x00
			; (even) or 0x01 (odd) so it is compared with
			; 0x00 to find out which case applies.
	breq even	; If the byte is in fact 0x00, the initial number
			; must be even and the code branches to the
			; 'even' commands.
	
	call inorder	; If the byte wasn't 0x00, it must be 0x01 and is
			; therefore odd. The morse code flashes in its
			; original order.
	rjmp five	; This skips over the 'even' code and continues
			; to the modulo 5 check.
	
even:	call reverse	; If the branch was even, it branches here, and
			; the morse code flashes in reverse order.

five:			; This section of code checks whether the current
			; iteration is divisible by 5.
	cpi r23, 0x05
	brne notfive	; If it's not divisible by 5, the commands of
			; this section are skipped.
	call isfive
	ldi r23, 0x00	; The register counting iterations up to 5 is
			; reset and starts from 0 again.
	
notfive:		; This section is executed every iteration. If
			; the iteration is not divisible by 5 the code
			; jumps directly to this point, hence the label.
	call wordspace	; The iteration has been completed and a time
			; delay is executed before the next iteration.
	cpi r20, 0x32	; This is to check whether 50 iterations have
			; been completed yet.
	brne morseloop	; If not, the code branches back to the start.
	
; Once the 50th iteration has been executed, a time delay of 1400ms is still executed (in the 'notfive' section) before moving onto 'pingpong'.
	
pingpong:

; For this section, bit shifting was used.

	ldi r16, 0x01	; r16 is initialised as 0x01 in order to begin by
			; lighting up the right-most LED.
	
left:	call display	; The 'left' section of code iterates until the
			; bits have been shifted as far left as possible
			; while still turning on a certain LED.
	call ms100
	
	cpi r16, 0x80	; This is to check whether the left-most LED has
			; been reached yet.
	breq if0x80	; If so, the code branches to a certain point of
			; the 'right' section of code.
	
; The code initially branches here (here being if0x01) from the 'right' section of code in order to avoid displaying 0x01 double the amount of time.
	
if0x01:	lsl r16		; Since the code has not reached the left-most
			; LED, the bits are shifted to the left once.
	rjmp left	; Begins a new iteration in the 'left' section.
	
right:	call display	; The 'right' section of code iterates until the
			; bits have been shifted as far right as possible
			; while still turning on a certain LED.
	call ms100
	
	cpi r16, 0x01	; This is to check whether the right-most LED has
			; been reached yet.
	breq if0x01	; If so, the code branches to a certain point of
			; the 'left' section of code.
	
; The code initially branches here (here being if0x80) from the 'left' section of code in order to avoid displaying 0x80 double the amount of time.
	
if0x80:	lsr r16		; Since the code has not reached the right-most
			; LED, the bits are shifted to the right once.
	rjmp right	; Begins a new iteration in the 'right' section.
	
; The 'pingpong' code runs in an infinite loop since any value that r16 could possibly hold will have commands to fulfil within the 'pingpong' section.


; This is the end of the main code - subroutines begin from here


display:

; Turns on LEDs according to the value r16 is currently holding.

	out PORTB, r16
	out PORTD, r16
	
	ret
	
	
delay:

; This creates a base delay of about 10ms. A single loop cannot provide
; enough cycles, so nested loops are used. Loop 2 repeatedly executes
; Loop 1.

try2:	ldi r18, 125
try1:	ldi r17, 255
loop1:	nop		; This is the inner loop (main loop), in which
			; the exact number of cycles is most important
			; (cycle count is calculated).
	dec r17		; Decrements during each iteration, starting from
			; 255 (max value a register can hold).
	cpi r17, 0	; Checks whether the value of r17 has reached 0.
	brne loop1	; If not, the iteration loops again.
	
loop2:	nop		; Loop 2 causes loop 1 to loop enough times to
			; create a delay of roughly 10ms.
	dec r18		; Decrements during each iteration, starting from
			; 125 (125 x 255 loops creates a delay of 		
			; approximately 10ms).
	cpi r18, 0	; Checks whether the value of r18 has reached 0.
	brne try1	; If not, the iteration loops from loop 1 again.
	
; Loop 1 and 2 are nested within loop 3 which allows the delay length to
; be adjusted. Register r19 is loaded before calling the subroutine, so
; the total delay becomes approximately r19 x 10 ms.
	
loop3:	nop
	dec r19		; Decrements during each iteration.
	cpi r19, 0	; Checks whether the value of r19 has reached 0.
	brne try2	; If not, the iteration loops from loop 1 again.
	
	ret
	
	
sec:

; Causes loop 3 in the delay subroutine, already containing a loop of
; 10ms, to run 100 times, creating a 1 second time delay.

	ldi r19, 100
	call delay
	
	ret
	
	
secdisplay:

	call display
	call sec
	
	ret
	
	
ms100:

; Causes loop 3 in the delay subroutine, already containing a loop of
; 10ms, to run 10 times, creating a 100ms time delay.

	ldi r19, 10
	call delay
	
	ret
	
	
ms200:

; Causes loop 3 in the delay subroutine, already containing a loop of
; 10ms, to run 20 times, creating a 200ms time delay.

	ldi r19, 20
	call delay
	
	ret
	
	
ms600:

; Causes loop 3 in the delay subroutine, already containing a loop of
; 10ms, to run 60 times, creating a 600ms time delay.

	ldi r19, 60
	call delay
	
	ret


dot:

; Turns on all LEDs for 200ms displaying a dot in morse code.

	ldi r16, 0xFF
	call display
	call ms200
	
	ret


dash:

; Turns on all LEDs for 600ms displaying a dash in morse code.

	ldi r16, 0xFF
	call display
	call ms600
	
	ret


symbolspace:

; Turns all LEDs off for 200ms, used predominantly between symbols i.e.
; dots/dashes.

	ldi r16, 0x00
	call display
	call ms200
	
	ret
	
	
letterspace:

; Turns all LEDs off for 600ms, used between letters/numbers of the same
; word/phrase.

	ldi r16, 0x00
	call display
	call ms600
	
	ret
	
	
wordspace:

; Turns all LEDs off for 1400ms, used predominantly between words.

	ldi r16, 0x00
	call display
	ldi r19, 140
	call delay
	
	ret
	
	
inorder:

; Executes morse code for SUA (taken from the name 'Susan').

	call dot
	call symbolspace
	call dot
	call symbolspace
	call dot
	
	call letterspace
	
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dash
	
	call letterspace
	
	call dot
	call symbolspace
	call dash
	
	ret
	
	
reverse:

; Executes morse code for SUA in reverse order, therefore becoming AUS.

	call dot
	call symbolspace
	call dash
	
	call letterspace
	
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dash
	call letterspace
	
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dot
	
	ret
	
	
isfive:	

; Executes morse code for the number 5.

	call letterspace	; This leaves a space between the morse
				; code for the last letter and connects 5
				; onto it as part of the word (hence why
				; 'wordspace' was not used).
	
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dot
	call symbolspace
	call dot
	
	ret
