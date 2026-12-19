' Alphabet Box - DOS QBasic port of the FUN OS game
DEFINT A-Z
DIM filled(1 TO 32)
DIM record$ AS STRING * 32
DIM rr(1 TO 6), xx(1 TO 6), target(1 TO 6), sym$(1 TO 6), bomb(1 TO 6)
OPEN "WORDS.DAT" FOR BINARY AS #1
wordCount& = LOF(1) \ 32
RANDOMIZE TIMER
SCREEN 0: WIDTH 80: COLOR 7, 0: CLS
LOCATE 1, 1, 0
COLOR 14: PRINT "ALPHABET BOX - DOS EDITION"
COLOR 7: PRINT : PRINT "Catch letters to complete a mystery word."
PRINT "Red O = bomb. Yellow O = letter."
PRINT "Left/Right or A/D to move. Q or Esc quits."
PRINT : PRINT "Press Enter to play."
GOSUB WaitEnter
DO
    recordNum& = CLNG(INT(RND * wordCount&))
GET #1, recordNum& * 32 + 1, record$
word$ = LEFT$(record$, INSTR(record$, CHR$(0)) - 1)
    remaining = LEN(word$): player = 22: result = 0: spawn = 1
    FOR i = 1 TO 32: filled(i) = 0: NEXT i
    FOR i = 1 TO 6
        rr(i) = 0: xx(i) = 0: target(i) = 0: sym$(i) = "": bomb(i) = 0
    NEXT i
    COLOR 7, 0: CLS
    LOCATE 1, 1: COLOR 14: PRINT "ALPHABET BOX - DOS EDITION";
    LOCATE 2, 1: COLOR 7: PRINT "Word: ";
    LOCATE 3, 15: PRINT "+---------------+";
    LOCATE 4, 15: PRINT "| ALPHABET BOX  |";
    LOCATE 5, 15: PRINT "+------   ------+";
    LOCATE 20, 1: PRINT STRING$(43, "-");
    LOCATE 21, 1: PRINT "Arrows/A/D   Red O = bomb   Q/Esc quits";
    GOSUB DrawWord
    GOSUB DrawPlayer
    last! = TIMER
    DO WHILE result = 0
        k$ = UCASE$(INKEY$)
        old = player
        SELECT CASE k$
            CASE "Q", CHR$(27): GOTO QuitGame
            CASE "A", CHR$(0) + CHR$(75): IF player > 3 THEN player = player - 1
            CASE "D", CHR$(0) + CHR$(77): IF player < 41 THEN player = player + 1
        END SELECT
        IF old <> player THEN
            LOCATE 18, old - 1: PRINT "   ";
            LOCATE 19, old: PRINT " ";
            GOSUB DrawPlayer
        END IF
        now! = TIMER: elapsed! = now! - last!
        IF elapsed! < 0 THEN elapsed! = elapsed! + 86400!
        IF elapsed! >= .11 THEN
            last! = now!
            GOSUB UpdateObjects
        END IF
    LOOP
    GOSUB DrawWord
    LOCATE 22, 1
    IF result = 1 THEN
        COLOR 10: PRINT "You caught every letter!";
        SOUND 880, 2: SOUND 1320, 3
    ELSE
        COLOR 12: PRINT "A bomb hit the catcher!";
        SOUND 120, 5
    END IF
    COLOR 7: PRINT "  Word: "; word$;
    LOCATE 23, 1: PRINT "Enter plays again. Q or Esc quits.";
    GOSUB WaitEnter
LOOP
QuitGame:
CLOSE #1
COLOR 7, 0: CLS: LOCATE 1, 1, 1
END

WaitEnter:
DO
    k$ = UCASE$(INKEY$)
    IF k$ = "Q" OR k$ = CHR$(27) THEN GOTO QuitGame
LOOP UNTIL k$ = CHR$(13)
RETURN

DrawWord:
COLOR 11, 0: LOCATE 2, 7
FOR j = 1 TO LEN(word$)
    IF filled(j) THEN
        PRINT MID$(word$, j, 1); " ";
    ELSE
        PRINT "_ ";
    END IF
NEXT j
RETURN

DrawPlayer:
COLOR 10, 0: LOCATE 18, player - 1: PRINT "-o-";
LOCATE 19, player: PRINT "A";
RETURN

UpdateObjects:
COLOR 7, 0
FOR i = 1 TO 6
    IF rr(i) > 0 THEN LOCATE rr(i), xx(i): PRINT " ";
NEXT i
FOR i = 1 TO 6
    IF rr(i) > 0 THEN
        rr(i) = rr(i) + 1
        IF rr(i) = 18 THEN
            rr(i) = 0
            IF ABS(target(i) - player) <= 1 THEN
                IF bomb(i) THEN
                    result = 2
                ELSE
                    FOR j = 1 TO LEN(word$)
                        IF filled(j) = 0 AND MID$(word$, j, 1) = sym$(i) THEN
                            filled(j) = -1: remaining = remaining - 1
                            SOUND 660, 1
                            EXIT FOR
                        END IF
                    NEXT j
                END IF
            END IF
        ELSE
            xx(i) = 22 + FIX((target(i) - 22) * (rr(i) - 5) / 13)
        END IF
    END IF
NEXT i
IF result = 2 THEN RETURN
IF remaining = 0 THEN result = 1: RETURN
spawn = spawn - 1
IF spawn = 0 THEN
    spawn = 4
    FOR i = 1 TO 6
        IF rr(i) = 0 THEN
            rr(i) = 5: xx(i) = 22: target(i) = INT(RND * 37) + 4
            roll = INT(RND * 8): bomb(i) = 0
            IF roll < 2 THEN
                bomb(i) = -1: sym$(i) = "O"
            ELSEIF roll < 4 THEN
                sym$(i) = CHR$(65 + INT(RND * 26))
            ELSE
                pick = INT(RND * remaining) + 1
                FOR j = 1 TO LEN(word$)
                    IF filled(j) = 0 THEN
                        pick = pick - 1
                        IF pick = 0 THEN sym$(i) = MID$(word$, j, 1): EXIT FOR
                    END IF
                NEXT j
            END IF
            EXIT FOR
        END IF
    NEXT i
END IF
FOR i = 1 TO 6
    IF rr(i) > 0 THEN
        IF bomb(i) THEN COLOR 12, 0 ELSE COLOR 14, 0
        LOCATE rr(i), xx(i): PRINT sym$(i);
    END IF
NEXT i
GOSUB DrawWord
RETURN
