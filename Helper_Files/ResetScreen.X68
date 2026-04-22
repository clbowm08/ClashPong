
    ORG    $2000

ResetBall:
    *------------------------------------------------------------
    *Writes over the previous ball location after every movement
    *------------------------------------------------------------
   lea  MainMap,     a1
   move.l   PrevballX, d0    ;Move X Pos
   sub.l    #BALL_CHUNK_OFFSET,    d0
   move.l   PrevballY, d1    ;Move Y Pos
   sub.l    #BALL_CHUNK_OFFSET,    d1
   move.l   #BALL_CHUNK_SIZE,   d2
   move.l   #BALL_CHUNK_SIZE,   d3 
   jsr  ChunkLoad
   clr.l        d0
   clr.l        d1
   clr.l        d2
   clr.l        d3
   rts

ResetPaddle0:
    *------------------------------
    *clearing screen above paddle 0
    *------------------------------
    lea MainMap,     a1
    move.l  paddle0X, d0 
    sub.l   #PADDLE_X_OFFSET,        d0 
    move.l  paddle0Y, d1
    sub.l   #PADDLE_TOP_Y_OFFSET,    d1 
    move.l  #PADDLE_X_CHUNK_SIZE,    d2
    move.l  #PADDLE_Y_CHUNK_SIZE,    d3
    jsr  ChunkLoad
    clr.l        d0
    clr.l        d1
    clr.l        d2
    clr.l        d3
    *------------------------------
    *clearing screen below paddle 0
    *------------------------------
    lea MainMap,     a1
    move.l  paddle0X, d0 
    sub.l   #PADDLE_X_OFFSET,        d0 
    move.l  paddle0Y, d1
    add.l   #PADDLE_BOTTOM_Y_OFFSET, d1 
    move.l  #PADDLE_X_CHUNK_SIZE,    d2
    move.l  #PADDLE_Y_CHUNK_SIZE,    d3
    jsr  ChunkLoad
    clr.l        d0
    clr.l        d1
    clr.l        d2
    clr.l        d3
    *------------------------------
    *clearing screen above paddle 1
    *------------------------------
    lea MainMap,     a1
    move.l  paddle1X, d0 
    sub.l   #PADDLE_X_OFFSET,        d0 
    move.l  paddle1Y, d1
    sub.l   #PADDLE_TOP_Y_OFFSET,    d1 
    move.l  #PADDLE_X_CHUNK_SIZE,    d2
    move.l  #PADDLE_Y_CHUNK_SIZE,    d3
    jsr  ChunkLoad
    clr.l        d0
    clr.l        d1
    clr.l        d2
    clr.l        d3
    *------------------------------
    *clearing screen below paddle 1
    *------------------------------
    lea MainMap,     a1
    move.l  paddle1X, d0 
    sub.l   #PADDLE_X_OFFSET,        d0 
    move.l  paddle1Y, d1
    add.l   #PADDLE_BOTTOM_Y_OFFSET, d1 
    move.l  #PADDLE_X_CHUNK_SIZE,    d2
    move.l  #PADDLE_Y_CHUNK_SIZE,    d3
    jsr  ChunkLoad
    clr.l   d0
    clr.l   d1
    clr.l   d2
    clr.l   d3
    rts
    
*-----------------------------------------------------------------------
* enable double buffering to use for the future
*-----------------------------------------------------------------------
SwitchLoadBuffer:
    move.b  #92,d0
    move.b  #17,d1
    trap #15
    move.b  #2,d0
    rts
    
*-----------------------------------------------------------------------
* switch screen buffer routine. called every main loop iteration
*-----------------------------------------------------------------------
SwitchScreenBuffer:
    move.b  #94,d0
    trap #15
    rts
    
*-----------------------------------------------------------------------
* routine to handle game start and initialize game features like start 
* ball and paddle positions, ball velocity, and intro sequence
*-----------------------------------------------------------------------
GameStart
    move.l  #TITLE_CARD_MUSIC, d2
    jsr StopMusic
    jsr SwitchScreenBuffer
    move.l  #INTRO_MUSIC, d2
    jsr PlayMusic      ;play intro music
    
    lea FightScreen,    a1
    move.l  #294,  d0
    move.l  #130,  d1
    move.l  #366,  d2
    move.l  #341,  d3
    jsr ChunkLoad
    jsr SwitchScreenBuffer
    
    lea MainMap,    a1
    move.l  #294,  d0
    move.l  #241,  d1
    move.l  #366,  d2
    move.l  #104,  d3
    jsr ChunkLoad
    jsr SwitchScreenBuffer
    
    move.l  #GAME_MUSIC, d2
    jsr PlayMusic      ;play game music

    
    
* Echo off 
    move.b   #ECHO_OFF_TRAP, D0 
    move.b   #0, D1 
    trap   #15 

* Ball stuff 
    move.l   #BALL_INITIAL_X, ballX 
    move.l   #BALL_INITIAL_Y, ballY 
    move.l   #BALL_INITIAL_DELTA_X, deltaX 
    move.l   #BALL_INITIAL_DELTA_Y, deltaY 
    move.l   #BALL_SIZE, ballSize 

* Paddle stuff 
    move.l   #PADDLE_SIZE, paddleSize 

* Paddle 0 
    move.l   #PADDLE_0_INITIAL_X, paddle0X 
    move.l   #PADDLE_INITIAL_Y, paddle0Y 
    move.l   #PADDLE_INITIAL_DIRECTION, paddle0Delta

* Paddle 1 
    move.l   #PADDLE_1_INITIAL_X, paddle1X 
    move.l   #PADDLE_INITIAL_Y, paddle1Y 
    move.l   #PADDLE_INITIAL_DIRECTION, paddle1Delta
  
* Enable Double Buffering   
    move.b   #ENABLE_DOUBLE_BUFFERING, D0 
    move.b   #17, D1 
    trap   #15
    rts









*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
