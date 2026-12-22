#!/usr/bin/env bash
# QQXC 一键启动（macOS / Linux）
#   用法：./start.sh [端口]      默认 65535
#   macOS 也可以直接双击 start.command（效果相同）
# 首次运行会自动创建 .venv 并安装 requirements.txt 依赖；
# MySQL 未就绪时会给出各平台的明确安装/启动指令，不会默默失败。
set -euo pipefail
cd "$(dirname "$0")"

PORT="${1:-65535}"
VENV="$PWD/.venv"
VENV_PY=""

# ---------- 1. 找系统 Python ----------
SYS_PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1; then SYS_PY="$c"; break; fi
done
if [ -z "$SYS_PY" ]; then
  echo "[QQXC] 未找到 Python 3，请先安装 Python 3.10+："
  echo "  macOS : brew install python"
  echo "  Ubuntu: sudo apt install python3 python3-venv python3-pip"
  exit 1
fi

# ---------- 2. 准备虚拟环境 ----------
# Windows 拷来的 .venv 是 Windows 解释器/二进制包，mac/Linux 不能用：
# 检测到没有 pyvenv.cfg 的旧 .venv 时改名备份（不删用户文件），然后重建。
if [ -d "$VENV" ] && [ ! -x "$VENV/bin/python3" ] && [ ! -x "$VENV/bin/python" ]; then
  echo "[QQXC] 检测到不可用的旧 .venv（Windows 版或不完整），改名备份后重建…"
  mv "$VENV" "$VENV.windows-backup"
fi
if [ -x "$VENV/bin/python3" ]; then
  VENV_PY="$VENV/bin/python3"
elif [ -x "$VENV/bin/python" ]; then
  VENV_PY="$VENV/bin/python"
else
  echo "[QQXC] 首次运行：创建虚拟环境 $VENV（需要 python3-venv）…"
  "$SYS_PY" -m venv "$VENV" || {
    echo "[QQXC] 创建虚拟环境失败。Ubuntu 请先运行：sudo apt install python3-venv"
    exit 1
  }
  if [ -x "$VENV/bin/python3" ]; then VENV_PY="$VENV/bin/python3"; else VENV_PY="$VENV/bin/python"; fi
  echo "[QQXC] 安装依赖（requirements.txt）…"
  "$VENV_PY" -m pip install --upgrade pip
  "$VENV_PY" -m pip install -r requirements.txt
fi

# ---------- 3. 检查 MySQL ----------
if ! "$VENV_PY" - <<'PYEOF'
import socket, sys
try:
    s = socket.create_connection(("127.0.0.1", 3306), timeout=2)
    s.close()
    sys.exit(0)
except OSError:
    sys.exit(1)
PYEOF
then
  echo "[QQXC] MySQL (127.0.0.1:3306) 未运行，请先启动数据库："
  echo "  macOS : brew install mysql && brew services start mysql"
  echo "  Ubuntu: sudo apt install mysql-server && sudo systemctl start mysql"
  echo "  首次使用还需建库/用户（root 无密码时可省 -p）："
  echo "  mysql -u root -p -e \"CREATE DATABASE IF NOT EXISTS qqxc CHARACTER SET utf8mb4;"
  echo "    CREATE USER IF NOT EXISTS 'qqxc'@'127.0.0.1' IDENTIFIED BY 'qqxc';"
  echo "    GRANT ALL ON qqxc.* TO 'qqxc'@'127.0.0.1'; FLUSH PRIVILEGES;\""
  echo "  再从 Windows 机器导出的数据用 ./tools/mysql_migrate.py import <dump.sql> 导入。"
  exit 1
fi

# ---------- 4. 启动后自动打开浏览器（等 healthz 就绪，最多 60 秒）----------
"$VENV_PY" - "$PORT" <<'PYEOF' &
import sys, time, urllib.request, webbrowser
port = sys.argv[1]
for _ in range(60):
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{port}/api/healthz", timeout=1):
            webbrowser.open(f"http://127.0.0.1:{port}/")
            break
    except Exception:
        time.sleep(1)
PYEOF

# ---------- 5. 前台运行守护进程（Ctrl+C 停止；另一个终端可 ./stop.sh）----------
echo "[QQXC] 启动服务（端口 $PORT）…  Ctrl+C 停止"
exec "$VENV_PY" launcher.py "$PORT"

# ---------- 6. 测试----------
# ---------- 7. 测试2 ---------
# ---------- 8. 测试3 ---------
# ---------- 9. 测试4 ---------
# ---------- 10. 测试5 ---------
# ---------- 11. 测试6 ---------
