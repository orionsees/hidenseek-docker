# Hide and Seek Docker Setup

## 1. Clone the Repository

Clone the project to your local machine.

```bash
git clone https://github.com/orionsees/hidenseek-docker.git
```

## 2. Set MuJoCo Environment Variables

Point Python to the MuJoCo binaries and add them to the library path.

```bash
export MUJOCO_PY_MJPRO_PATH="$HOME/hidenseek-docker/mujoco/mjpro150"
export LD_LIBRARY_PATH="$HOME/hidenseek-docker/mujoco/mjpro150/bin:$LD_LIBRARY_PATH"
```

## 3. Build the Docker Image

Build the Ubuntu 16.04-based image with all required dependencies.

```bash
sudo docker build -t hidenseek-u1604:latest .
```

## 4. Run the Container

Start the container with X11 display forwarding and the project folder mounted as a volume.

```bash
docker run -it \
  --name hidenseek-container \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v ~/hidenseek-docker:/workspace/hidenseek-docker \
  hidenseek-u1604:latest
```

## 5. Navigate to the Environment

Change into the multi-agent environments directory inside the container.

```bash
cd multi-agent-emergence-environments/
```

## 6. Run the Hide and Seek Simulation

Launch the viewer with the quadrant hide-and-seek config and pre-trained policy.

```bash
python3.6 bin/examine.py examples/hide_and_seek_quadrant.jsonnet examples/hide_and_seek_quadrant.npz
```

## 7. Restart the Container (subsequent runs)

Start and re-attach to the existing container without creating a new one.

```bash
docker start -ai hidenseek-container
```