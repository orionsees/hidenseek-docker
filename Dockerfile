FROM ubuntu:16.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# basic tools + build deps for compiling Python 3.6 from source
RUN apt-get update && apt-get install -y \
    software-properties-common \
    build-essential \
    wget curl git unzip ca-certificates \
    libssl-dev zlib1g-dev libffi-dev \
    libbz2-dev libreadline-dev libsqlite3-dev \
    patchelf \
    libgl1-mesa-dev libgl1-mesa-glx \
    libglew-dev libosmesa6-dev \
    libglfw3 libglfw3-dev \
    libxrandr2 libxinerama1 libxcursor1 libxi6 \
    ffmpeg \
    libopenmpi-dev openmpi-bin \
    && rm -rf /var/lib/apt/lists/*

# build Python 3.6.15 from source (deadsnakes PPA dropped Xenial/16.04 support)
RUN wget https://www.python.org/ftp/python/3.6.15/Python-3.6.15.tgz && \
    tar xzf Python-3.6.15.tgz && \
    cd Python-3.6.15 && \
    ./configure --enable-optimizations --with-ensurepip=install && \
    make -j$(nproc) altinstall && \
    cd .. && rm -rf Python-3.6.15 Python-3.6.15.tgz

# pip for python3.6
RUN curl -sS https://bootstrap.pypa.io/pip/3.6/get-pip.py -o /tmp/get-pip.py && \
    python3.6 /tmp/get-pip.py && rm /tmp/get-pip.py

# legacy pins + all build-time deps for mujoco-py
# cffi must be pre-installed — mujoco-py's builder.py imports it before pip can inject it
RUN python3.6 -m pip install --no-cache-dir \
    "pip<22" "setuptools<60" wheel \
    "Cython==0.29.21" \
    "numpy==1.19.5" \
    "scipy==1.3.1" \
    "cffi>=1.10" \
    glfw lockfile imageio pillow pytest

# project pip requirements
#
# opencv-python: pinned to 3.4.11.45 — the last cp36 manylinux *pre-built* wheel.
#   Any newer version (4.x) has no cp36 wheel and compiles from source (~30 min).
#
# baselines + gym: baselines==0.1.5 transitively pulls gym[mujoco] which requires
#   mujoco-py, which in turn needs the MuJoCo binaries at *build* time.
#   We install baselines with --no-deps and satisfy its actual runtime deps manually,
#   then pin gym to 0.12.5 (last version before mujoco became a hard dependency).
RUN python3.6 -m pip install --no-cache-dir \
    "tensorflow==1.13.1" \
    "cloudpickle==0.5.2" \
    "opencv-python==3.4.11.45" \
    "pytest==5.0.1"

RUN python3.6 -m pip install --no-cache-dir \
    "gym==0.12.5" \
    "mpi4py" \
    "tqdm" \
    "dill" \
    "progressbar2" \
    "click"

RUN python3.6 -m pip install --no-cache-dir --no-deps \
    "baselines==0.1.5"

ENV MUJOCO_PY_MUJOCO_PATH=/workspace/hidenseek-docker/mujoco/mjpro150
ENV MUJOCO_PY_MJKEY_PATH=/workspace/hidenseek-docker/mujoco/mjkey.txt
ENV LD_LIBRARY_PATH=/workspace/hidenseek-docker/mujoco/mjpro150/bin

# mujoco-py needs the MuJoCo binaries present at install time,
# provided either from the repo mount or a dedicated /root/.mujoco mount at runtime.
# Install it on first container start via entrypoint.
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /workspace/hidenseek-docker
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]

# python3.6 -m pip install --no-cache-dir "mujoco-py==1.50.1.68"
# python3.6 -m pip install -r /workspace/hidenseek-docker/mujoco-worldgen/requirements.txt
# python3.6 -m pip install -e /workspace/hidenseek-docker/mujoco-worldgen
# python3.6 -m pip install -e /workspace/hidenseek-docker/multi-agent-emergence-environments