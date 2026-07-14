@echo off
setlocal EnableDelayedExpansion
color 90
cls

:menu
ECHO.
ECHO ...............................................
ECHO What type of files do you want to download?
ECHO ...............................................
ECHO.
ECHO 1 - pictures
ECHO 2 - music
ECHO 3 - video
ECHO 4 - ebooks
ECHO 5 - software
ECHO 6 - custom
ECHO 7 - exit
ECHO.

SET "M="
SET /P M=What do you want?
IF "%M%"=="1" GOTO pictures
IF "%M%"=="2" GOTO music
IF "%M%"=="3" GOTO video
IF "%M%"=="4" GOTO ebooks
IF "%M%"=="5" GOTO software
IF "%M%"=="6" GOTO custom
IF "%M%"=="7" GOTO end
ECHO Invalid choice, please try again.
GOTO menu

:pictures
set "dirpre=pictures"
set "accept=jpg,gif,png,jpeg"
GOTO AskSite

:music
set "dirpre=music"
set "accept=mp3,wav,ac3,ogg,flac,wma,m4a"
GOTO AskSite

:video
set "dirpre=video"
set "accept=mkv,mp4,avi,mov,mpg,wmv"
GOTO AskSite

:ebooks
set "dirpre=ebooks"
set "accept=pdf,mobi,cbz,cbr,epub,rtf,doc,docx"
GOTO AskSite

:software
set "dirpre=software"
set "accept=exe,iso,tar,rar,zip,apk"
GOTO AskSite

:custom
set "dirpre=custom"
SET "accept="
SET /P accept=Enter a custom extension list (comma separated, e.g. pdf,txt):
GOTO AskSite

:AskSite
ECHO.
ECHO Enter a website to download from
ECHO.
SET "website="
SET /P website=Website URL:
cls

IF "%website%"=="" (
    ECHO No URL entered, returning to menu.
    GOTO menu
)

REM --recursive with a real depth, structure preserved (no --no-directories),
REM  --no-clobber to allow safe re-runs, a short wait to be polite to servers.
wget --directory-prefix="%dirpre%" --recursive --level=5 --no-clobber ^
     --wait=1 --random-wait --accept "%accept%" "%website%"

ECHO.
ECHO Done. Press any key to return to the menu.
pause >nul
GOTO menu

:end
endlocal
exit /b 0
