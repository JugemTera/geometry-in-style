FROM nvidia/cuda:12.1.0-devel-ubuntu22.04

# 環境変数の設定
ENV DEBIAN_FRONTEND=noninteractive \
    CUDA_HOME=/usr/local/cuda-12.1 \
    PATH=/usr/local/cuda-12.1/bin:$PATH \
    LD_LIBRARY_PATH=/usr/local/cuda-12.1/lib64:$LD_LIBRARY_PATH \
    PYTHONUNBUFFERED=1 \
    NO_POLYSCOPE=1

# 基本パッケージのインストール
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3.10-dev \
    python3-pip \
    git \
    wget \
    build-essential \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    # X11とGLFW関連（Polyscope可視化用）
    libx11-dev \
    libxrandr-dev \
    libxinerama-dev \
    libxcursor-dev \
    libxi-dev \
    libglfw3-dev \
    libglew-dev \
    xvfb \
    x11-apps \
    && rm -rf /var/lib/apt/lists/*

# Python環境のセットアップ
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.10 1 && \
    update-alternatives --install /usr/bin/python python /usr/bin/python3.10 1 && \
    python3 -m pip install --upgrade pip

# Ninjaビルドシステムのインストール（C++拡張のコンパイルに必要）
RUN pip3 install ninja

# PyTorchと関連ライブラリのインストール
RUN pip3 install torch==2.5.0 torchvision --index-url https://download.pytorch.org/whl/cu121

# PyTorch3Dの依存関係
RUN pip3 install fvcore iopath

# PyTorch3Dのインストール
# RUN pip3 install --no-index --no-cache-dir pytorch3d -f https://dl.fbaipublicfiles.com/pytorch3d/packaging/wheels/py310_cu121_pyt250/download.html
RUN pip3 install 'git+https://github.com/facebookresearch/pytorch3d.git'

# その他のPythonパッケージのインストール
RUN pip3 install \
    "transformers[sentencepiece]<4.37.0" \
    diffusers[torch] \
    polyscope \
    "scipy>=1.10" \
    "numpy<2.0" \
    matplotlib \
    libigl==2.5.1 \
    cholespy \
    PyGLM \
    imageio

# nvdiffrastのインストール
RUN pip3 install git+https://github.com/NVlabs/nvdiffrast.git

# Hugging Face Hubのインストール
RUN pip3 install huggingface_hub --upgrade

# HuggingFace認証トークン用の引数
ARG HF_TOKEN=""
ENV HF_TOKEN=${HF_TOKEN}

# HuggingFace tokenの設定（トークンが提供された場合）
RUN if [ -n "$HF_TOKEN" ]; then \
        python3 -c "from huggingface_hub import login; login(token='${HF_TOKEN}')"; \
    fi

# 作業ディレクトリの設定
WORKDIR /workspace

# リポジトリファイルのコピー
COPY . /workspace/

# デフォルトコマンド
CMD ["/bin/bash"]
