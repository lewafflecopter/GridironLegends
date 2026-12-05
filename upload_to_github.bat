@echo off
title Upload Gridiron Legends to GitHub
cd /d "%~dp0"
echo Uploading Gridiron Legends to https://github.com/lewafflecopter/GridironLegends
echo.
if not exist ".git" git init
git config user.name "lewafflecopter"
git config user.email "lewafflecopter@users.noreply.github.com"
git add -A
git commit -m "First version of Gridiron Legends"
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/lewafflecopter/GridironLegends.git
echo.
echo If a GitHub sign-in window pops up, sign in and allow access.
git push -u origin main
echo.
echo Done! Check https://github.com/lewafflecopter/GridironLegends
pause
