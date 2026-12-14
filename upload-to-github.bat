@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Upload custody-app to GitHub

set "REPO=https://github.com/etqa/custody-app.git"
set "BRANCH=main"

where git >nul 2>&1
if errorlevel 1 goto :nogit

if not exist ".git" (
  echo Initializing a new Git repository...
  git init
  git symbolic-ref HEAD refs/heads/%BRANCH%
)

for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"

git remote get-url origin >nul 2>&1
if errorlevel 1 (
  git remote add origin %REPO%
) else (
  git remote set-url origin %REPO%
)

set "GE="
for /f "delims=" %%e in ('git config user.email') do set "GE=%%e"
if not defined GE (
  echo Git needs your identity once. It is saved for this project only.
  set /p GN=Your name: 
  set /p GM=Your email: 
  git config user.name "%GN%"
  git config user.email "%GM%"
)

set "MSG="
set /p MSG=Commit message (press Enter for automatic date/time): 
if "%MSG%"=="" set "MSG=Update %date% %time%"

git add -A
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "%MSG%"
) else (
  echo No new changes to commit.
)

git ls-remote --exit-code --heads origin %BRANCH% >nul 2>&1
if not errorlevel 1 (
  echo Syncing with the remote branch...
  git pull origin %BRANCH% --allow-unrelated-histories --no-edit
  if errorlevel 1 goto :conflict
)

echo Pushing to GitHub...
git push -u origin %BRANCH%
if errorlevel 1 goto :pushfail

echo.
echo Done. Files were uploaded to:
echo   %REPO%
echo Site address after enabling GitHub Pages:
echo   https://etqa.github.io/custody-app/
echo.
pause
exit /b 0

:nogit
echo Git is not installed. Download it from https://git-scm.com/download/win then run this file again.
pause
exit /b 1

:conflict
echo.
echo Sync failed because of a conflict. Resolve it in the files, then run this file again.
pause
exit /b 1

:pushfail
echo.
echo Push failed. Check your internet connection and sign in to GitHub when asked.
echo If the repository does not exist yet, create it on GitHub first with the same name.
pause
exit /b 1
