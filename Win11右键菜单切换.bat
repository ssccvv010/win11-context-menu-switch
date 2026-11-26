@echo off
chcp 936 >nul 2>&1
setlocal enabledelayedexpansion
title Win11 右键菜单切换工具

set "K1=HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
set "K2=HKCU\Software\Classes\CLSID\{51668040-5e31-4023-bbe3-149163bd80f1}"

for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v DisplayVersion 2^>nul ^| find /i "DisplayVersion"') do set "DVER=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuild 2^>nul ^| find /i "CurrentBuild"') do set "BUILD=%%b"

call :CHECKSTATE

:MENU
cls
echo.
echo   ==================================================
echo       Win11 右键菜单切换工具
echo   ==================================================
echo.
echo     系统版本 : Windows 11  %DVER%  (Build %BUILD%)
echo     当前状态 : %STATETXT%
echo.
echo   ------------------------------------------------
echo     1   改回 Win10 经典右键菜单
echo     2   还原成 Win11 新式右键菜单
echo     3   刷新资源管理器（只重启界面）
echo     0   退出
echo   ------------------------------------------------
echo.
set "choice="
set /p "choice=  请输入数字后回车: "
if not defined choice goto END

if "%choice%"=="1" goto INSTALL
if "%choice%"=="2" goto UNINSTALL
if "%choice%"=="3" goto RESTART
if "%choice%"=="0" goto END
goto MENU

:INSTALL
cls
echo.
echo   [1/3] 写入注册表...
reg add "%K1%\InprocServer32" /ve /f >nul 2>&1
if errorlevel 1 goto FAIL
echo         第 1 个键 OK
reg add "%K2%\InprocServer32" /ve /f >nul 2>&1
if errorlevel 1 goto FAIL
echo         第 2 个键 OK
echo.
echo   [2/3] 校验...
call :CHECKSTATE
echo         状态代码: %STcode%
if not "%STcode%"=="11" goto FAIL
echo         校验通过
echo.
echo   [3/3] 重启资源管理器...
call :RESTARTEXPLORER
call :CHECKSTATE
echo.
echo   ==================================================
echo      完成！右键桌面看看吧。
echo   ==================================================
echo.
pause
goto MENU

:UNINSTALL
cls
echo.
echo   [1/3] 删除注册表键...
reg delete "%K1%" /f >nul 2>&1
echo         第 1 个键已处理
reg delete "%K2%" /f >nul 2>&1
echo         第 2 个键已处理
echo.
echo   [2/3] 校验...
call :CHECKSTATE
echo         状态代码: %STcode%
echo.
echo   [3/3] 重启资源管理器...
call :RESTARTEXPLORER
call :CHECKSTATE
echo.
echo   ==================================================
echo      完成！右键菜单已还原成 Win11 新式菜单。
echo   ==================================================
echo.
pause
goto MENU

:RESTART
cls
echo.
echo   正在重启资源管理器...
call :RESTARTEXPLORER
echo   完成。
timeout /t 2 /nobreak >nul
goto MENU

:CHECKSTATE
set "A=0"
set "B=0"
reg query "%K1%\InprocServer32" >nul 2>&1
if not errorlevel 1 set "A=1"
reg query "%K2%\InprocServer32" >nul 2>&1
if not errorlevel 1 set "B=1"

set "STcode=%A%%B%"
if "%STcode%"=="11" set "STATETXT=已改回经典菜单 (两个键都在)"
if "%STcode%"=="10" set "STATETXT=只写了第 1 个键，新系统上会失效，请重选 1"
if "%STcode%"=="01" set "STATETXT=只写了第 2 个键，不完整，请重选 1"
if "%STcode%"=="00" set "STATETXT=Win11 新式菜单 (未修改)"
goto :eof

:RESTARTEXPLORER
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 /nobreak >nul
start "" explorer.exe
timeout /t 3 /nobreak >nul
goto :eof

:FAIL
echo.
echo   ==================================================
echo      操作没有成功
echo   ==================================================
echo.
echo   可能的原因：
echo.
echo   1. 装了 StartAllBack 或 ExplorerPatcher
echo      这类界面替换工具会接管右键菜单，注册表方法无效。
echo.
echo   2. explorer 没有真正重启
echo      重启一次电脑再试。
echo.
echo   3. 系统更新重置了设置
echo      重新运行本工具选 1 即可。
echo.
echo   ==================================================
echo.
pause
goto MENU

:END
endlocal
exit /b 0
