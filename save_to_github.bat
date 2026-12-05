@echo off
title Save Gridiron Legends to GitHub
cd /d "%~dp0"
set /p msg="What changed? (press Enter for a default message): "
if "%msg%"=="" set msg=Update
git add -A
git commit -m "%msg%"
git push
echo.
echo Saved to https://github.com/lewafflecopter/GridironLegends
pause
