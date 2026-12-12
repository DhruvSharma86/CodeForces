@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem Place this file in a Git working-tree folder (normally the repository root).
rem Double-click it to run: git add . -> git commit -m "current date/time" -> git push
rem Run "Git-Auto-Commit-Push.cmd /?" to see the optional command-line switch.

if /i "%~1"=="/?" goto :Usage
if /i "%~1"=="--help" goto :Usage

set "SCRIPT_DIR=%~dp0."
set "ERROR_LOG=%TEMP%\GitAutoPushError_%RANDOM%_%RANDOM%.log"
set "REPO_ROOT="
set "GIT_EXE="
set "LAST_EXIT=1"
set "FAILED_STAGE="
set "IN_REPO_DIR="
set "FINAL_EXIT=1"
set "HAS_POWERSHELL="

where powershell.exe >nul 2>&1
if "%ERRORLEVEL%"=="0" set "HAS_POWERSHELL=1"

call :FindGit
if defined GIT_EXE goto :GitFound

> "%ERROR_LOG%" echo Git could not be found. Install Git for Windows or add git.exe to PATH.
set "REPO_ROOT=%SCRIPT_DIR%"
set "FAILED_STAGE=locating Git"
goto :CriticalFailure

:GitFound
set "AUTOGIT_GIT=%GIT_EXE%"
"%GIT_EXE%" -C "%SCRIPT_DIR%" rev-parse --show-toplevel > "%ERROR_LOG%" 2>&1
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :RepositoryFound

set "REPO_ROOT=%SCRIPT_DIR%"
set "FAILED_STAGE=checking for a Git working tree"
goto :CriticalFailure

:RepositoryFound
set /p "REPO_ROOT=" < "%ERROR_LOG%"
if defined REPO_ROOT goto :RepositoryPathFound

set "REPO_ROOT=%SCRIPT_DIR%"
set "FAILED_STAGE=reading the repository path"
goto :CriticalFailure

:RepositoryPathFound
pushd "%REPO_ROOT%" >nul 2>&1
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :InRepository

set "FAILED_STAGE=opening the repository folder"
goto :CriticalFailure

:InRepository
set "IN_REPO_DIR=1"
echo.
echo Git repository: "%REPO_ROOT%"
echo Staging changes with git add . ...
call :RunGit add
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :ChangesStaged

set "FAILED_STAGE=running git add ."
goto :CriticalFailure

:ChangesStaged
call :RunGit diff
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :NothingToCommit
if "%LAST_EXIT%"=="1" goto :CreateCommit

set "FAILED_STAGE=checking staged changes"
goto :CriticalFailure

:NothingToCommit
echo No staged changes were found. Skipping the commit.
goto :PushChanges

:CreateCommit
set "COMMIT_TIME="
if not defined HAS_POWERSHELL goto :FallbackTimestamp
for /f "usebackq delims=" %%T in (`powershell.exe -NoLogo -NoProfile -NonInteractive -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss K'" 2^>nul`) do set "COMMIT_TIME=%%T"
if defined COMMIT_TIME goto :TimestampFound

:FallbackTimestamp
set "COMMIT_TIME=%DATE% %TIME%"

:TimestampFound
echo Creating commit: "%COMMIT_TIME%"
call :RunGit commit
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :PushChanges

set "FAILED_STAGE=creating the commit"
goto :CriticalFailure

:PushChanges
echo.
echo Pushing with git push ...
call :RunGit push
set "LAST_EXIT=%ERRORLEVEL%"
if "%LAST_EXIT%"=="0" goto :Success

set "FAILED_STAGE=running git push"
goto :CriticalFailure

:Success
echo.
echo Done. Git add, commit (if needed), and push completed successfully.
if exist "%ERROR_LOG%" del /q "%ERROR_LOG%" >nul 2>&1
set "FINAL_EXIT=0"
goto :Finish

:CriticalFailure
echo.
echo Git Auto Commit and Push stopped while %FAILED_STAGE%.
call :OpenGitBash
set "BASH_RESULT=%ERRORLEVEL%"
if "%BASH_RESULT%"=="0" goto :BashOpenedWithLog
if "%BASH_RESULT%"=="2" goto :BashOpenedWithoutLog
echo Git Bash could not be opened, so the error is shown in this window.
goto :ShowFailure

:BashOpenedWithLog
echo A Git Bash window has been opened with the full error details.
goto :ShowFailure

:BashOpenedWithoutLog
echo A Git Bash window has been opened. Full details are also shown below.

:ShowFailure
echo.
if exist "%ERROR_LOG%" type "%ERROR_LOG%"
echo.
echo A copy of the error was saved to:
echo %ERROR_LOG%
set "FINAL_EXIT=%LAST_EXIT%"
goto :Finish

:FindGit
for /f "delims=" %%G in ('where git.exe 2^>nul') do if not defined GIT_EXE set "GIT_EXE=%%G"
if defined GIT_EXE exit /b 0
if exist "%ProgramFiles%\Git\cmd\git.exe" set "GIT_EXE=%ProgramFiles%\Git\cmd\git.exe"
if defined GIT_EXE exit /b 0
if exist "%ProgramFiles(x86)%\Git\cmd\git.exe" set "GIT_EXE=%ProgramFiles(x86)%\Git\cmd\git.exe"
if defined GIT_EXE exit /b 0
if exist "%LocalAppData%\Programs\Git\cmd\git.exe" set "GIT_EXE=%LocalAppData%\Programs\Git\cmd\git.exe"
exit /b 0

:RunGit
if /i "%~1"=="add" goto :RunGitAdd
if /i "%~1"=="diff" goto :RunGitDiff
if /i "%~1"=="commit" goto :RunGitCommit
if /i "%~1"=="push" goto :RunGitPush
> "%ERROR_LOG%" echo Internal error: unknown Git operation "%~1".
exit /b 1

:RunGitAdd
if not defined HAS_POWERSHELL goto :RunGitAddDirect
powershell.exe -NoLogo -NoProfile -Command "$gitCommand = [string][char]34 + $env:AUTOGIT_GIT + [char]34 + ' add . 2>&1'; $captured = @(); & cmd.exe /d /c $gitCommand | Tee-Object -Variable captured; $exitCode = $LASTEXITCODE; [System.IO.File]::WriteAllLines($env:ERROR_LOG, [string[]]@($captured | ForEach-Object { $_.ToString() }), (New-Object System.Text.UTF8Encoding($false))); exit $exitCode"
exit /b %ERRORLEVEL%

:RunGitAddDirect
"%GIT_EXE%" add . > "%ERROR_LOG%" 2>&1
exit /b %ERRORLEVEL%

:RunGitDiff
if not defined HAS_POWERSHELL goto :RunGitDiffDirect
powershell.exe -NoLogo -NoProfile -Command "$gitCommand = [string][char]34 + $env:AUTOGIT_GIT + [char]34 + ' diff --cached --quiet 2>&1'; $captured = @(); & cmd.exe /d /c $gitCommand | Tee-Object -Variable captured; $exitCode = $LASTEXITCODE; [System.IO.File]::WriteAllLines($env:ERROR_LOG, [string[]]@($captured | ForEach-Object { $_.ToString() }), (New-Object System.Text.UTF8Encoding($false))); exit $exitCode"
exit /b %ERRORLEVEL%

:RunGitDiffDirect
"%GIT_EXE%" diff --cached --quiet > "%ERROR_LOG%" 2>&1
exit /b %ERRORLEVEL%

:RunGitCommit
if not defined HAS_POWERSHELL goto :RunGitCommitDirect
powershell.exe -NoLogo -NoProfile -Command "$gitCommand = [string][char]34 + $env:AUTOGIT_GIT + [char]34 + ' commit -m ' + [string][char]34 + $env:COMMIT_TIME + [char]34 + ' 2>&1'; $captured = @(); & cmd.exe /d /c $gitCommand | Tee-Object -Variable captured; $exitCode = $LASTEXITCODE; [System.IO.File]::WriteAllLines($env:ERROR_LOG, [string[]]@($captured | ForEach-Object { $_.ToString() }), (New-Object System.Text.UTF8Encoding($false))); exit $exitCode"
exit /b %ERRORLEVEL%

:RunGitCommitDirect
"%GIT_EXE%" commit -m "%COMMIT_TIME%" > "%ERROR_LOG%" 2>&1
exit /b %ERRORLEVEL%

:RunGitPush
if not defined HAS_POWERSHELL goto :RunGitPushDirect
powershell.exe -NoLogo -NoProfile -Command "$gitCommand = [string][char]34 + $env:AUTOGIT_GIT + [char]34 + ' push 2>&1'; $captured = @(); & cmd.exe /d /c $gitCommand | Tee-Object -Variable captured; $exitCode = $LASTEXITCODE; [System.IO.File]::WriteAllLines($env:ERROR_LOG, [string[]]@($captured | ForEach-Object { $_.ToString() }), (New-Object System.Text.UTF8Encoding($false))); exit $exitCode"
exit /b %ERRORLEVEL%

:RunGitPushDirect
"%GIT_EXE%" push > "%ERROR_LOG%" 2>&1
exit /b %ERRORLEVEL%

:OpenGitBash
set "GIT_BASH="
for /f "delims=" %%B in ('where git-bash.exe 2^>nul') do if not defined GIT_BASH set "GIT_BASH=%%B"
if defined GIT_BASH goto :GitBashFound
if exist "%ProgramFiles%\Git\git-bash.exe" set "GIT_BASH=%ProgramFiles%\Git\git-bash.exe"
if defined GIT_BASH goto :GitBashFound
if exist "%ProgramFiles(x86)%\Git\git-bash.exe" set "GIT_BASH=%ProgramFiles(x86)%\Git\git-bash.exe"
if defined GIT_BASH goto :GitBashFound
if exist "%LocalAppData%\Programs\Git\git-bash.exe" set "GIT_BASH=%LocalAppData%\Programs\Git\git-bash.exe"
if defined GIT_BASH goto :GitBashFound

if not defined GIT_EXE exit /b 1
for %%G in ("%GIT_EXE%") do set "GIT_EXE_DIR=%%~dpG"
if exist "%GIT_EXE_DIR%..\git-bash.exe" set "GIT_BASH=%GIT_EXE_DIR%..\git-bash.exe"
if defined GIT_BASH goto :GitBashFound
if exist "%GIT_EXE_DIR%..\..\git-bash.exe" set "GIT_BASH=%GIT_EXE_DIR%..\..\git-bash.exe"
if not defined GIT_BASH exit /b 1

:GitBashFound
for %%B in ("%GIT_BASH%") do set "GIT_ROOT=%%~dpB"
set "BASH_EXE=%GIT_ROOT%bin\bash.exe"
set "MINTTY_EXE=%GIT_ROOT%usr\bin\mintty.exe"
set "AUTOGIT_ERROR_LOG=%ERROR_LOG%"
set "AUTOGIT_REPO_ROOT=%REPO_ROOT%"
set "BASH_SCRIPT=%TEMP%\GitAutoPushError_%RANDOM%_%RANDOM%.sh"
call :WriteBashErrorScript

if not exist "%BASH_EXE%" goto :OpenPlainGitBash
if not exist "%MINTTY_EXE%" goto :OpenBashConsole

start "" "%MINTTY_EXE%" --title "Git Auto Push - Error" "%BASH_EXE%" "%BASH_SCRIPT%"
if errorlevel 1 exit /b 1
exit /b 0

:OpenBashConsole
start "" "%BASH_EXE%" "%BASH_SCRIPT%"
if errorlevel 1 exit /b 1
exit /b 0

:OpenPlainGitBash
start "" "%GIT_BASH%"
if errorlevel 1 exit /b 1
exit /b 2

:WriteBashErrorScript
> "%BASH_SCRIPT%" echo #!/usr/bin/env bash
>> "%BASH_SCRIPT%" echo clear
>> "%BASH_SCRIPT%" echo printf 'Git Auto Push stopped during: %FAILED_STAGE%\n\n'
>> "%BASH_SCRIPT%" echo cat "$AUTOGIT_ERROR_LOG"
>> "%BASH_SCRIPT%" echo printf '\nRepository: %%s\n' "$AUTOGIT_REPO_ROOT"
>> "%BASH_SCRIPT%" echo printf '\nAn interactive Git Bash session is open. Type exit to close it.\n'
>> "%BASH_SCRIPT%" echo exec bash --noprofile --norc -i
exit /b 0

:Finish
if defined IN_REPO_DIR popd
if /i not "%~1"=="/nopause" pause
exit /b %FINAL_EXIT%

:Usage
echo.
echo Usage: %~nx0 [/nopause]
echo.
echo Put this file in a Git working-tree folder and double-click it. It stages
echo all changes, creates a timestamped commit when there is anything to commit,
echo and runs git push. /nopause is useful when calling it from another script.
exit /b 0
