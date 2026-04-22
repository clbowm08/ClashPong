*-----------------------------------------------------------------------
* This is the main loop of the game. On top of setting the order of 
* execution for the game, it also contains other various files that
* did not require an entirely seprate file to import like music and 
* cleaning the screen periodically
*-----------------------------------------------------------------------
    ORG    $50
*-----------------------------------------------------------------------
*Initializing equates
*-----------------------------------------------------------------------
WHITE                       EQU     $00FFFFFF 
GRAY                        EQU     $00808080 
BLACK                       EQU     $00000000 
RED                         EQU     $005A27FF 
BLUE                        EQU     $00FEA02C 
GREEN                       EQU     $0000FF00

SET_FILL_COLOR_TRAP         EQU     81
SET_PEN_COLOR_TRAP          EQU     80

BALL_CHUNK_OFFSET           EQU     9
BALL_CHUNK_SIZE             EQU     18
PADDLE_X_OFFSET             EQU     4
PADDLE_TOP_Y_OFFSET         EQU     36
PADDLE_BOTTOM_Y_OFFSET      EQU     33
PADDLE_X_CHUNK_SIZE         EQU     9
PADDLE_Y_CHUNK_SIZE         EQU     4

GAME_MUSIC                  EQU     2
TITLE_CARD_MUSIC            EQU     3
KING_LAUGH                  EQU     4
START_UP_SOUND              EQU     5
KING_CRY                    EQU     6
OVERTIME_MUSIC              EQU     7
INTRO_MUSIC                 EQU     8

SAVE_MUSIC_TRAP             EQU     74
PLAY_MUSIC_TRAP             EQU     75
STOP_MUSIC_TRAP             EQU     77

START_BUTTON_TRAP           EQU     19

ECHO_OFF_TRAP               EQU     12

BALL_INITIAL_X              EQU     500
BALL_INITIAL_Y              EQU     300
BALL_INITIAL_DELTA_X        EQU     1
BALL_INITIAL_DELTA_Y        EQU     3

BALL_SIZE                   EQU     8
PADDLE_SIZE                 EQU     32

PADDLE_0_INITIAL_X          EQU     250
PADDLE_INITIAL_Y            EQU     300
PADDLE_1_INITIAL_X          EQU     750
PADDLE_INITIAL_DIRECTION    EQU     0

ENABLE_DOUBLE_BUFFERING     EQU     92

SCREEN_ORGIN                EQU     0
MAIN_SCREEN_X               EQU     960
MAIN_SCREEN_Y               EQU     610

IGS_SCREEN_X                EQU     600
IGS_SCREEN_Y                EQU     163

END_GAME_X                  EQU     128
END_GAME_Y                  EQU     50
    

*-----------------------------------------------------------------------
* Very start of the program. calls house cleaning functions and 
* initializes things like music and double buffering
*-----------------------------------------------------------------------
START:                  ; first instruction of program
    jsr LoadMusic
    
    lea ClashKing, a2
    jsr FixScreen
    
    jsr SwitchLoadBuffer
    
*-----------------------------------------------------------------------
* Displaying the first Loading screen to a new buffer
*-----------------------------------------------------------------------
    lea Loading, a1
    move.l  #SCREEN_ORGIN,     d0
    move.l  #SCREEN_ORGIN,     d1
    move.l  #IGS_SCREEN_X,     d2
    move.l  #IGS_SCREEN_Y,     d3
    jsr ChunkLoad
    jsr SwitchScreenBuffer
    
    move.l  #START_UP_SOUND,d2
    jsr PlayMusic
    
*-----------------------------------------------------------------------
* following code cleans the .l68 and .s68 files from the directory
* to eliminate junk file production.
*-----------------------------------------------------------------------
Terminate:
    clr.l   d0
    move.b  #57,    d0
    lea MainLoopL,  a1
    trap    #15
    move.b  #57,    d0
    lea MainLoopS,  a1
    trap    #15
    
*-----------------------------------------------------------------------
* loads and Displays the Main screen. Plays the title screen music. 
*-----------------------------------------------------------------------
MenuStart
    lea ClashKing, a1
    move.l  #SCREEN_ORGIN,     d0
    move.l  #SCREEN_ORGIN,     d1
    move.l  #MAIN_SCREEN_X,    d2
    move.l  #MAIN_SCREEN_Y,    d3
    jsr ChunkLoad ;Displaying title screen
    jsr SwitchScreenBuffer
    
    move.l   #OVERTIME_MUSIC, d2
    jsr StopMusic
    
    move.l  #TITLE_CARD_MUSIC,d2
    jsr PlayMusic
    
*-----------------------------------------------------------------------
* Pre-loads the start of the game and then sends the program to a
* state of waiting for the user to start the game.
*-----------------------------------------------------------------------
    lea BattleIntro, a1
    move.l  #SCREEN_ORGIN,     d0
    move.l  #SCREEN_ORGIN,     d1
    move.l  #MAIN_SCREEN_X,    d2
    move.l  #MAIN_SCREEN_Y,    d3
    jsr ChunkLoad
    
*-----------------------------------------------------------------------
* Plays an audio cue when the game is loaded to let the user know
* The game is ready to play.
*-----------------------------------------------------------------------
    move.l  #KING_LAUGH, d2
    jsr PlayMusic
    
*-----------------------------------------------------------------------
* Loop to make the program 'pause' until the user hits the 'E' key
* In which it then proceedes into the game loop.
*-----------------------------------------------------------------------
EStartLoop  
    move.l  #START_BUTTON_TRAP,d0
    move.l  #'ERTY',d1
    trap #15
    cmp.l   #$00FF0000,d1
    beq     Terminate
    cmp.l   #$FF000000,d1   
    bne.l   EStartLoop       ;check for the 'e' key to start the game
    
*-----------------------------------------------------------------------
* Calls a sub-routine that Sets up initial values and loads proper bit-
* maps to make the intro scene to start the game
*-----------------------------------------------------------------------
StartGame
    move.l  #OVERTIME_MUSIC, d2
    jsr StopMusic
    
    jsr     GameStart
   
*-----------------------------------------------------------------------
* Main Game loop which handles all user input, Game physics, score 
* recognition, event handleing, music and sound effects, and collisions
*-----------------------------------------------------------------------
gameLoop  
    bsr   drawBall 
    bsr   drawPaddle0 
    bsr   drawPaddle1  

*-----------------------------------------------------------------------
* pause for a bit and intialize a counter for the program
*-----------------------------------------------------------------------
    move.b   #8, d0   ;Get initial counter value 
    trap   #15 
    move.l   d1, d2   ;Move it into temp space 

*-----------------------------------------------------------------------
* Loop section to record keyboard input and update paddle delta values
* to update next the next loop iteration placements. uses trap 7 and 5
* to see if the player even hit a key and if so, what key was hit.
*-----------------------------------------------------------------------
   jsr  InputCollection ;in file Input.x68
   jsr  CheckInputs
   jsr  CarryOutInputs
*-----------------------------------------------------------------------
* position the paddles and move them for next loop iteration
*----------------------------------------------------------------------- 
   move.l   paddle0Y, d6 
   add.l   paddle0Delta, d6 
   move.l   d6, paddle0Y 

   move.l   paddle1Y, d6 
   add.l   paddle1Delta, d6 
   move.l   D6, paddle1Y 
   

*-----------------------------------------------------------------------
* making sure that the paddles stay on screen and if on edge, prevent 
* movement.
*-----------------------------------------------------------------------
*-----------------------------------------------------------------------
* locate the new position of the ball, save old values into variable,
* change variable for current X and Y with the new values, and then 
* check collisions
*-----------------------------------------------------------------------
   move.l   ballX, d6 
   move.l   ballY, d7 
   move.l   d6, PrevballX
   move.l   d7, PrevballY
   
   add.l   deltaX, d6 
   add.l   deltaY, d7 
   move.l   d6, ballX 
   move.l   d7, ballY 

*-----------------------------------------------------------------------
* check balls position and change Deltas accordingly. (check collision
* routines)
*-----------------------------------------------------------------------
   bsr   screenCollide 
   bsr   paddle0Collide 
   bsr   paddle1Collide 
   
   move.b   #94, d0 
   trap   #15 
   bsr   ResetBall
   bsr   ResetPaddle0
   
   move.b   score0, d0 
   move.b   score1, d1 
   
*-----------------------------------------------------------------------
* make sure the game hasn't ended before re-looping
*-----------------------------------------------------------------------
   cmp.b    #1, redKingTower 
   beq   gameEnd 
   
   cmp.b    #1, blueKingTower 
   beq   gameEnd 
   
*-----------------------------------------------------------------------
* check to see if it is needed to enter into 'sudden death' (only king
* tower left)
*-----------------------------------------------------------------------
   move.b   redLeftTower,   d1
   add.b    redRightTower,  d1
   cmp.b    #2, d1
   beq   CheckSuddenDeath
   
   move.b   blueLeftTower,  d1
   add.b   blueRightTower, d1
   cmp.b    #2, d1
   beq   CheckSuddenDeath
   
   jmp   gameLoop    
   
*-----------------------------------------------------------------------
* ending the current game and promting the user to either play a new 
* game or return to title screen.
*-----------------------------------------------------------------------
gameEnd 
   move.b   #GAME_MUSIC, d2
   jsr  StopMusic
   
   move.b   #KING_LAUGH, d2
   jsr  StopMusic
   
   move.b   #KING_CRY, d2
   jsr  StopMusic
   
   move.b   #KING_LAUGH, d2
   jsr  PlayMusic
   
   lea  GameOver,    a1
   move.l   #SCREEN_ORGIN,  d0
   move.l   #SCREEN_ORGIN,  d1
   move.l   #END_GAME_X,    d2
   move.l   #END_GAME_Y,    d3
   jsr  ChunkLoad
   
   jsr  SwitchScreenBuffer
   
*-----------------------------------------------------------------------
* loop that waits for the user input
*-----------------------------------------------------------------------
ERestartLoop
    move.b  #19,d0
    move.l  #$4500001b,d1
    trap #15
    cmp.l   #$FF000000,d1   
    beq.l   Restart       ;check for the 'e' key to restart the game
    cmp.l   #$000000FF,d1
    beq.l   End           ;check for 'esc' to return to title screen
    bra     ERestartLoop
    
*-----------------------------------------------------------------------
* resets variables, redraws bitmaps, and resets music to then return
* back to the game start loop
*-----------------------------------------------------------------------
Restart
    lea RestartLoad, a1
    move.l   #SCREEN_ORGIN,  d0
    move.l   #SCREEN_ORGIN,  d1
    move.l   #END_GAME_X,    d2
    move.l   #END_GAME_Y,    d3
    jsr ChunkLoad
    jsr SwitchScreenBuffer
    
    lea BattleIntro, a1
    move.l  #SCREEN_ORGIN,    d0
    move.l  #SCREEN_ORGIN,    d1
    move.l  #MAIN_SCREEN_X,   d2
    move.l  #MAIN_SCREEN_Y,   d3
    jsr ChunkLoad
    
    move.b  #OVERTIME_MUSIC,    d2
    jsr StopMusic
    
    move.b  #KING_LAUGH, d2
    jsr PlayMusic
    
    clr.b   redLeftTower
    clr.b   redRightTower
    clr.b   redKingTower
    clr.b   blueLeftTower
    clr.b   blueRightTower
    clr.b   blueKingTower
    clr.b   suddenDeath
    
    jsr SwitchScreenBuffer
    bra StartGame
    
CheckSuddenDeath
    cmp.b   #1, suddenDeath
    beq gameLoop
    
    add.b   #1, suddenDeath
    
    move.b   #GAME_MUSIC, d2
    jsr  StopMusic
    
    move.b   #KING_LAUGH, d2
    jsr  StopMusic
    
    move.b   #OVERTIME_MUSIC, d2
    jsr  PlayMusic
    
    jmp gameLoop
    
*-----------------------------------------------------------------------
* loads title screen back up and sends user back to title screen loop
*-----------------------------------------------------------------------
End
    lea RestartLoad, a1
    move.l   #SCREEN_ORGIN,  d0
    move.l   #SCREEN_ORGIN,  d1
    move.l   #END_GAME_X,    d2
    move.l   #END_GAME_Y,    d3
    jsr ChunkLoad
    jsr SwitchScreenBuffer
    
    clr.b   redLeftTower
    clr.b   redRightTower
    clr.b   redKingTower
    clr.b   blueLeftTower
    clr.b   blueRightTower
    clr.b   blueKingTower
    clr.b   suddenDeath
    
    bra MenuStart

    SIMHALT             ; halt simulator
*-----------------------------------------------------------------------
* all variables
*-----------------------------------------------------------------------
ballX           ds.l   1
PrevballX       ds.l   1
ballY           ds.l   1 
PrevballY       ds.l   1
deltaX          ds.l   1 
deltaY          ds.l   1 

ballSize        ds.l   1 
paddleSize      ds.l   1 

paddle0X        ds.l   1 
paddle0Y        ds.l   1 
paddle0Delta    ds.l   1 

DeltaPad0       ds.l   1
paddle1X        ds.l   1 
paddle1Y        ds.l   1 
paddle1Delta    ds.l   1
DeltaPad1       ds.l   1 

score0          ds.b   1 
score1          ds.b   1  

RandomNumber    ds.l   1

redLeftTower    dc.b   0
redRightTower   dc.b   0
redKingTower    dc.b   0
blueLeftTower   dc.b   0
blueRightTower  dc.b   0
blueKingTower   dc.b   0

suddenDeath     dc.b   0

paddle0UpFlag   dc.b   0
paddle0DownFlag dc.b   0
paddle1UpFlag   dc.b   0
paddle1DownFlag dc.b   0


*-----------------------------------------------------------------------
* all x68 files included
*-----------------------------------------------------------------------
Music           INCLUDE "Helper_Files\Music.x68"
ResetScreen     INCLUDE "Helper_Files\ResetScreen.x68"
GamePlayStuff   INCLUDE "Helper_Files\GamePlayStuff.x68"
BitChunkLoad    INCLUDE "Helper_Files\BitChonk3.x68"
RandomNumbers   INCLUDE "Helper_Files\RandomNumbers.x68"
Input           INCLUDE "Helper_Files\Input.x68"

*-----------------------------------------------------------------------
* all bitmaps included
*-----------------------------------------------------------------------
MainMap         INCBIN  "Bitmaps\ClashRoyalePongMainScreen8.bmp"
DestroyedTower  INCBIN  "Bitmaps\DestroyedTower4.bmp"
GameOver        INCBIN  "Bitmaps\gameover.bmp"
RestartLoad     INCBIN  "Bitmaps\restartloading.bmp"
ClashKing       INCBIN  "Bitmaps\ClashKing4.bmp"        ;Title card image
Loading         INCBIN  "Bitmaps\loading.bmp"     ;loading screen image
BattleIntro     INCBIN  "Bitmaps\BattleIntro.bmp"
FightScreen     INCBIN  "Bitmaps\FightScreen.bmp"

*-----------------------------------------------------------------------
* all wav files included
*-----------------------------------------------------------------------
TitleCardMusic  dc.w 'WAV_Files\TitleCardMusic2.wav',0
StartUpSound    dc.w 'WAV_Files\Startup.wav',0
KingCry         dc.w 'WAV_Files\KingCry2.wav',0
OvertimeMusic   dc.w 'WAV_Files\OvertimeMusic.wav',0
GameMusic       dc.w 'WAV_Files\GameMusic.wav',0
HEE             dc.w 'WAV_Files\HEHEHEHA.wav',0
IntroMusic      dc.w 'WAV_Files\IntroMusic.wav',0

MainLoopS       dc.w 'MainLoop.S68',0
MainLoopL       dc.w 'MainLoop.L68',0

    END    START        ; last line of source


























*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
