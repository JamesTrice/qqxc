@echo off
chcp 65001 >nul
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
cd /d "%~dp0"
set PORT=65535
if not "%1"=="" set PORT=%1
echo [QQXC] 正在启动服务（端口 %PORT%），请稍候...
echo        停止服务：运行 stop.bat；黑窗口内 [Shift+F10] 重启 / [Ctrl+F2] 关闭。
".venv\Scripts\python.exe" launcher.py %PORT%
set EC=%errorlevel%
if %EC% neq 0 (
  echo.
  echo [QQXC] 启动器异常退出（退出码 %EC%）。
  echo        常见原因：守护进程被外部强制结束、或启动过程中出现异常。
  echo        重新启动：再次双击本文件；运行中也可在黑窗口按 Shift+F10 重启。
  pause
) else (
  echo.
  echo [QQXC] 服务已停止，本窗口即将关闭...
  timeout /t 2 /nobreak >nul
)
