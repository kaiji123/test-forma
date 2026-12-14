@echo off
setlocal
cd /d "%~dp0"
set "engine=..\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" if exist "..\..\Godot_v4.7.2-stable_win64.exe" set "engine=..\..\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" set "engine=godot"
for %%M in (gate rotor) do (
    if not exist "assets\forma_%%M.glb" call :export %%M
)
"%engine%" --log-file foundry.log
if errorlevel 1 pause
exit /b

:export
where sculta >nul 2>&1
if errorlevel 1 (
    call npx.cmd --yes sculta-3d eval --strict --out "assets\forma_%1.glb" "models\%1.sculta"
) else (
    call sculta eval --strict --out "assets\forma_%1.glb" "models\%1.sculta"
)
if errorlevel 1 echo Could not build %1. Blender is still playable.
exit /b
