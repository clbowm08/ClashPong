
    ORG    $1000
LoadMusic:          
    *--------------------------------------------------------------
    *Saves music in directx music memory and setting a queue number
    *for easy memory calling. uses d2
    *--------------------------------------------------------------
    lea     GameMusic, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #GAME_MUSIC,d1
    trap #15
    lea     TitleCardMusic, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #TITLE_CARD_MUSIC,d1
    trap #15
    lea     HEE, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #KING_LAUGH,d1
    trap #15
    lea     StartUpSound, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #START_UP_SOUND,d1
    trap #15
    lea     KingCry, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #KING_CRY,d1
    trap #15
    lea     OvertimeMusic, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #OVERTIME_MUSIC,d1
    trap #15
    lea     IntroMusic, a1
    move.b  #SAVE_MUSIC_TRAP, d0
    move.b  #INTRO_MUSIC,d1
    trap #15
    rts
    
PlayMusic:                  
    *------------------------------------------------------------------
    *Plays the music when called using the reference number assigned in 
    *the SaveMusic subroutine. uses d2
    *------------------------------------------------------------------
    clr.b   d0
    clr.b   d1
    move.b  d2,d1
    move.b  #PLAY_MUSIC_TRAP, d0
    trap #15
    rts
    
StopMusic:
    *----------------------------------------------
    *Stop desired music using assigned number in d2 
    *----------------------------------------------
    move.b  d2,d1
    move.b  #2,d2
    move.b  #STOP_MUSIC_TRAP,d0
    trap #15
    rts








*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
