; =======================
; | Input Test in ASM   |
; | @squach90           |
; | github.com/squach90 |
; =======================

INCLUDE "hardware.inc"

SECTION "HRAM Variables", HRAM
hCurrentKeys: ds 1      ; Key already pressed
hNewKeys:     ds 1      ; Key new pressed

SECTION "Header", ROM0[$0100]
    nop
    jp main
    ds $150 - $104

SECTION "Tileset", ROM0
InputTS:
    INCBIN "input.bin"
InputTSEnd:

SECTION "Main", ROM0

UpdateJoypad:
    ; --- Read A, B, Start, Select ---
    ld a, JOYP_GET_BUTTONS
    ldh [rP1], a
    ; Lots reading to stabilize the signal
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    or $F0            ; Mask upper byte
    ld b, a           ; Save button state (A, B, Select, Start) in B

    ; --- Read Up, Down, Left, Right ---
    ld a, JOYP_GET_CTRL_PAD
    ldh [rP1], a
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    or $F0

    ; --- Combine and Inverse ---
    swap a            ; Set D-Pad in upper byte
    xor b             ; Combine D-Pad and button

    ld b, a           ; B get complete state

    ; -- Desactive P1 --
    ld a, JOYP_GET_NONE
    ldh [rP1], a

    ; --- Calcul NewKeys (Just Pressed) ---
    ldh a, [hCurrentKeys] ; Old state
    xor b
    and b
    ldh [hNewKeys], a

    ; --- Save CurrentKeys ---
    ld a, b
    ldh [hCurrentKeys], a
    ret

; ====================================
;              PutTile
; ====================================
PutTile:
    PUSH AF
    PUSH BC
    LD A, C
    LD L, A
    LD H, 0
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    ADD HL, HL
    LD A, B
    LD E, A
    LD D, 0
    ADD HL, DE
    LD DE, $9800
    ADD HL, DE
    POP BC
    POP AF
    LD [HL], A
    RET

; ====================================
;             WaitVBlank
; ====================================
WaitVBlank:
    LDH A, [rLY]
    CP 144
    JR C, WaitVBlank
    RET

; ====================================
;             MAIN PROGRAM
; ====================================
main:
    DI
    XOR A
    LDH [rLCDC], A      ; LCD OFF

    XOR A
    LDH [hCurrentKeys], A
    LDH [hNewKeys], A

    ; === Copy tiles ===
    LD HL, InputTS
    LD DE, $8000
    LD BC, InputTSEnd - InputTS

.copy_tiles:
    LD A, [HL+]
    LD [DE], A
    INC DE
    DEC BC
    LD A, B
    OR C
    JR NZ, .copy_tiles

    ; === Clear tilemap ===
    LD HL, $9800
    LD BC, $400
    XOR A

.clear:
    LD [HL+], A
    DEC BC
    LD D, A
    LD A, B
    OR C
    LD A, D
    JR NZ, .clear


; === Configuration LCD et Palette ===
LD A, %11100100
LDH [rBGP], A

LD A, %10010001
LDH [rLCDC], A

; ====================================
;            Main Loop
; ====================================
.loop:
    CALL WaitVBlank
    CALL UpdateJoypad

    ; Check A button state
    LDH A, [hCurrentKeys]
    BIT 0, A              ; byte 0 -> A Button
    JR NZ, .pressedA      ; if 1 (Non-Zero), A Button is press

.releasedA:
    LD D, 11              ; Initial tile
    JR .drawButtonA

.pressedA:
    LD D, 15              ; Pressed Tile

.drawButtonA:
    ; D -> tile index
    ; Top Left (Tile D)
    LD A, D
    LD B, 14
    LD C, 8
    CALL PutTile

    ; Top Right (Tile D+1)
    INC A               ; A = D + 1
    LD B, 15
    LD C, 8
    CALL PutTile

    ; Bottom Left (Tile D+2)
    INC A               ; A = D + 2
    LD B, 14
    LD C, 9
    CALL PutTile

    ; 3.4. Bottom Right (Tile D+3)
    INC A               ; A = D + 3
    LD B, 15
    LD C, 9
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 1, A              ; byte 1 -> B Button
    JR NZ, .pressedB

.releasedB:
    LD D, 11
    JR .drawButtonB

.pressedB:
    LD D, 15

.drawButtonB:
    LD A, D
    LD B, 12
    LD C, 10
    CALL PutTile


    INC A               ; A = D + 1
    LD B, 13
    LD C, 10
    CALL PutTile


    INC A
    LD B, 12
    LD C, 11
    CALL PutTile


    INC A
    LD B, 13
    LD C, 11
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 2, A
    JR NZ, .pressedSelect

.releasedSelect:
    LD D, 9
    JR .drawButtonSelect

.pressedSelect:
    LD D, 10

.drawButtonSelect:
    LD A, D
    LD B, 8
    LD C, 13
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 3, A
    JR NZ, .pressedStart

.releasedStart:
    LD D, 9
    JR .drawButtonStart

.pressedStart:
    LD D, 10

.drawButtonStart:

    LD A, D
    LD B, 10
    LD C, 13
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 4, A
    JR NZ, .pressedRight

.releasedRight:
    LD A, 4
    JR .drawRight

.pressedRight:
    LD A, 6

.drawRight:
    LD B, 7
    LD C, 9
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 5, A
    JR NZ, .pressedLeft

.releasedLeft:
    LD A, 3
    JR .drawLeft

.pressedLeft:
    LD A, 5

.drawLeft:
    LD B, 5
    LD C, 9
    CALL PutTile

    LDH A, [hCurrentKeys]
    BIT 6, A
    JR NZ, .pressedUp

.releasedUp:
    LD A, 1
    JR .drawUp

.pressedUp:
    LD A, 2

.drawUp:
    LD B, 6
    LD C, 8
    CALL PutTile

    ; ====================================
    ; D-PAD
    ; ====================================
    LDH A, [hCurrentKeys]
    BIT 7, A              ; Bit 7 -> Bottom
    JR NZ, .pressedDown

.releasedDown:
    LD A, 7
    JR .drawDown

.pressedDown:
    LD A, 8

.drawDown:
    LD B, 6
    LD C, 10
    CALL PutTile

    JP .loop