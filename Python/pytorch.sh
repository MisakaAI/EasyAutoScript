#!/usr/bin/env bash

set -euo pipefail

# PyTorch
# https://pytorch.org/get-started/locally/

# 官方源
# python3 -m pip install torch --index-url https://download.pytorch.org/whl/cu134/

# PyTorch 软件仓库
# https://help.mirrors.cernet.edu.cn/pytorch/

# 上海交通大学镜像站
python3 -m pip install torch torchvision --index-url https://ftp.sjtu.edu.cn/pytorch-wheels/cu134/
# uv add torch torchvision --index pytorch-cu134=https://ftp.sjtu.edu.cn/pytorch-wheels/cu134

# 南京大学镜像站
# python3 -m pip install torch torchvision --index-url https://mirror.nju.edu.cn/pytorch/whl/cu134/
# uv add torch torchvision --index pytorch-cu134=https://mirror.nju.edu.cn/pytorch/whl/cu134

# 检查
python3 -c "import torch; print('GPU:', torch.cuda.get_device_name(0)) if torch.cuda.is_available() else print('CPU only')"
