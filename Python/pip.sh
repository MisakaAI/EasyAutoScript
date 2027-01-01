#!/usr/bin/env bash

set -euo pipefail

# 安装 pip
apt install -y python3-pip

# 未设置系统默认索引时使用清华大学 TUNA 镜像站。
if ! python3 -m pip config --global get global.index-url >/dev/null 2>&1; then
    python3 -m pip config --global set global.index-url https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple
fi

# 使用 APT 安装常用依赖

# 科学计算
apt install -y python3-numpy             # NumPy：提供多维数组和数值计算功能。
apt install -y python3-pandas            # pandas：用于清洗、处理和分析表格数据。
apt install -y python3-scipy             # SciPy：提供数值积分、优化和信号处理等科学计算工具。
apt install -y python3-matplotlib        # Matplotlib：用于绘制图表和可视化数据。

# HTTP、网页解析和 API
apt install -y python3-requests          # Requests：用于发送 HTTP 请求。
apt install -y python3-websockets        # websockets：用于编写 WebSocket 客户端和服务器。
apt install -y python3-bs4               # Beautiful Soup：解析 HTML。
apt install -y python3-jwt python3-cryptography
apt install -y python3-openai            # OpenAI Python SDK。

# 图像
apt install -y python3-pil               # Pillow：用于读取、编辑和保存图像。

# 进度条
apt install -y python3-tqdm              # tqdm：为循环和长时间运行的任务显示进度条。

# Qt
apt install -y python3-pyside6.qtwidgets # PySide6：用于开发 Qt 6 桌面界面，自动安装 QtCore 和 QtGui，其他模块按需安装。
apt install -y python3-pyqtgraph         # PyQtGraph：基于 Qt 实时绘制曲线和显示图像。

# 串口
apt install -y python3-serial            # pySerial：用于通过串口与设备通信。

# 表格
apt install -y python3-openpyxl          # openpyxl：用于读写 Excel 工作簿（.xlsx）。

# 数据库
apt install -y python3-psycopg-c         # Psycopg 3：用于访问 PostgreSQL，自动安装 python3-psycopg，C 扩展使用系统 libpq。

# 打包
apt install -y pyinstaller               # PyInstaller：将 Python 程序及其依赖打包为可执行文件。

## 当前 APT 仓库未提供以下工具，可在虚拟环境中使用 pip 安装
# pip install ruff                      # Ruff：用于检查和格式化 Python 代码。
# pip install 'Nuitka[all]'             # Nuitka：将 Python 代码编译为可执行文件或扩展模块。

# 虚拟环境
apt install -y python3-venv              # venv：用于创建隔离的 Python 虚拟环境。

# 图形界面
apt install -y python3-tk                # tkinter：用于开发基于 Tk 的图形界面。

# 集成开发环境
apt install -y idle                      # IDLE：Python 集成开发环境，提供代码编辑器和交互式解释器。

# 其他常用库
apt install -y python3-segno             # Segno：用于生成二维码和微型二维码。

# 创建虚拟环境（默认隔离通过 APT 安装的第三方库）
# python3 -m venv .venv

# 如需访问系统第三方库，改用以下命令创建虚拟环境
# python3 -m venv --system-site-packages .venv

# 进入虚拟环境
# source .venv/bin/activate

# 使用 pip 安装常用依赖
# （虚拟环境）
# pip install -r requirements.txt

# （直接安装到主机，不推荐）
# pip install -r requirements.txt --break-system-packages

## 更新常用依赖
# pip install --upgrade -r requirements.txt
