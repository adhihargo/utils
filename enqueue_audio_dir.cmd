@ECHO OFF
TITLE %~n0
SETLOCAL EnableDelayedExpansion

IF NOT 'x%1'=='x' IF NOT DEFINED AUDIO_FOLDER (
    SET AUDIO_FOLDER=%1
)
SET AUDIO_EXT=m4a
SET BATCH_SIZE=15
SET FILE_COUNT=0
SET FILE_LIST=

FOR /f "delims=" %%F IN ('dir /b /a-d /o-n !AUDIO_FOLDER!\*.!AUDIO_EXT!') DO (
    SET FILE_LIST=!FILE_LIST! "!AUDIO_FOLDER!\%%F"
    SET /a FILE_COUNT+=1

    IF !FILE_COUNT! EQU %BATCH_SIZE% (
        pyw %~dp0\vlc.py -r !FILE_LIST!
        SET FILE_COUNT=0
        SET FILE_LIST=
    )
)
IF DEFINED FILE_LIST (
    pyw %~dp0\vlc.py -r !FILE_LIST!
)

ENDLOCAL
