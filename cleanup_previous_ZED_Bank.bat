REM ============================================================================
REM GTA VI MOD — AI / MODDER CONTEXT (AUTHORITATIVE)
REM This repository is a GRAND THEFT AUTO VI single-player mod built for VISE.
REM It is NOT a GTA V or FiveM mod. Do not use GTA V/FiveM APIs or assumptions.
REM ============================================================================
@echo off
setlocal EnableExtensions
title ZED_Bank - Legacy BHM Cleanup

REM Run this BAT from the folder containing ZED_Bank.luau.
REM It removes ONLY the old BHM-named script/module files.
REM It does NOT touch ZED_Bank files, settings, saves, logs, or shared assets.

set "ROOT=%~dp0"
set "LIB=%ROOT%lib"
set /a REMOVED=0

echo.
echo ==========================================
echo       ZED_Bank - Previous BHM Cleanup
echo ==========================================
echo.
echo Target folder: "%ROOT%"
echo.

call :remove "%ROOT%bhm.luau"
call :remove "%ROOT%bhm.luauCLAUDE"
call :remove "%ROOT%bhm.luauORIGINAL"

call :remove "%LIB%\bhm_alarms.luau"
call :remove "%LIB%\bhm_cop_deployments.luau"
call :remove "%LIB%\bhm_drills.luau"
call :remove "%LIB%\bhm_menu_audio.luau"
call :remove "%LIB%\bhm_menu_controls.luau"
call :remove "%LIB%\bhm_menu_debug.luau"
call :remove "%LIB%\bhm_menu_inventory.luau"
call :remove "%LIB%\bhm_menu_mission.luau"
call :remove "%LIB%\bhm_runtime_alarms.luau"
call :remove "%LIB%\bhm_runtime_cop_deployments.luau"
call :remove "%LIB%\bhm_runtime_drills.luau"
call :remove "%LIB%\bhm_runtime_map_placements.luau"

echo.
echo ------------------------------------------
echo Cleanup complete. Legacy files removed: %REMOVED%
echo ------------------------------------------
echo.
echo Your ZED_Bank files and shared assets were not touched.
echo Press any key to close.
pause >nul
exit /b 0

:remove
if exist "%~1" (
    del /f /q "%~1" >nul 2>&1
    if not exist "%~1" (
        set /a REMOVED+=1
        echo [REMOVED] %~nx1
    ) else (
        echo [FAILED ] %~nx1 - check file permissions
    )
)
exit /b 0
