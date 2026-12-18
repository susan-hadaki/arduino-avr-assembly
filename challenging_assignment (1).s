; Coursework of Susan Hadaki k26065107
; Generative AI was used for task 2.2 Hardware Timing

; These are the ATmega328P register definitions used by the program.
.equ SREG, 0x3f
.equ PORTB, 0x05
.equ DDRB, 0x04
.equ PORTD, 0x0B
.equ DDRD, 0x0A
.equ TCCR1A, 0x80
.equ TCCR1B, 0x81
.equ OCR1AH, 0x89
.equ OCR1AL, 0x88
.equ TIFR1, 0x36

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

hardwaretiming:

; Timer1 runs at 16 MHz. A prescaler of 1024 reduces the timer frequency
; to 15,625 Hz. A 200 ms interval therefore needs 15,625 x 0.2 = 3,125
; timer counts. OCR1A is set to 3124 because counting begins at 0.

; Two registers are required to store 3124 since Timer1 is a 16-bit
; timer. The instrution sts has been used rather than out since the timer
; registers are in the memory space rather than the low I/O addresses.

	ldi r20, 0x0C
	sts OCR1AH, r20		; High byte

	ldi r20, 0x34
	sts OCR1AL, r20		; Low byte

; Configure Timer1 for CTC (Clear Timer on Compare Match) mode. In CTC
; mode, the timer repeatedly counts from 0 to OCR1A, generates a compare
; match event, then automatically resets to 0 and repeats.

	ldi r20, 0x00
	sts TCCR1A, r20

; WGM12 = 1 selects CTC mode.
; CS12 = 1 and CS10 = 1 select a prescaler of 1024.
; The timer therefore increments at: 16,000,000 / 1024 = 15,625 Hz.

	ldi r20, 0x0D
	sts TCCR1B, r20

; Clear any existing compare-match flag before entering the main loop.
; This prevents the first call to wait200 from immediately returning
; due to a previously set OCF1A flag.

	ldi r20, 0x02
	sts TIFR1, r20

graycode:

	ldi r16, 0x00	; Binary (Also counts loops).
	ldi r17, 0x00	; Gray code.

gcloop:
	mov r18, r16	; Acts as a mask (positive value).
	mov r19, r16	; Used as the other mask (negative value).

	com r19		; One's complement.
	inc r19		; Becomes two's complement.

	and r19, r18	; Isolates right most set bit of original r16.
	eor r17, r19	; Flips relevant bit.

	call display	; Gray code is displayed on LEDs.
	call wait200	; LEDs for this pattern displayed for 200ms.
	
	inc r16		; Binary is incremented for next iteration.
	
	cpi r16, 0x80	; Checks whether all 128 patterns have been
			; displayed.
	brne gcloop	; If not, iteration is looped again from
			; 'gcloop'.
	
	rjmp graycode	; Once 128 iterations are complete, it loops back
			; to 'graycode' to reinitialise the registers.


; End of main code - subroutines begin from here.


display:

; Turns on LEDs according to the value that r17 (gray code) is currently holding.

	out PORTB, r17
	out PORTD, r17
	
	ret

wait200:

; Polls the Timer1 compare-match flag (OCF1A). The routine repeatedly
; checks TIFR1 until Timer1 reaches OCR1A, indicating that approximately
; 200 ms has elapsed.

wait:
	lds r20, TIFR1      ; Read timer flag register
	
; SBRS skips the next instruction if bit 1 (OCF1A) is set.
; If the flag is not set, execution jumps back to 'wait' and
; continues polling.

	sbrs r20, 1         ; Skip next instruction if bit 1 is set
	rjmp wait           ; If bit 1 is not set, keep polling
	
; The compare-match flag is cleared by writing a 1 to bit 1.
; This allows the next 200 ms timer interval to be detected.
	
	ldi r20, 0x02
	sts TIFR1, r20

	ret
