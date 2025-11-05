# Docker Ubuntu VNC Chrome Container

A Docker container based on Ubuntu 24.04 with a headless desktop environment, VNC/noVNC access, and Google Chrome.

## Specifications

- **Base Image**: Ubuntu 24.04
- **Desktop Environment**: XFCE4 (headless)
- **VNC Server**: TigerVNC
- **Web VNC**: noVNC
- **Browser**: Google Chrome (Official Release)
- **Default User**:
  - Username: `scraper`
  - Password: `password1234`

## Ports

- **5901**: VNC port
- **6901**: noVNC web interface
- **9223**: Chrome remote debugging port (forwards to internal 9222)

## Building the Container

### Using Docker Compose (Recommended)

```bash
docker-compose up -d
```

### Using Docker directly

```bash
docker build -t ubuntu-vnc-chrome .
docker run -d -p 5901:5901 -p 6901:6901 -p 9223:9222 --shm-size=2g ubuntu-vnc-chrome
```

## Accessing the Desktop

### Via noVNC (Web Browser)

1. Open your web browser
2. Navigate to: `http://localhost:6901`
3. Enter password: `password1234`

### Via VNC Client

1. Connect to: `localhost:5901`
2. Enter password: `password1234`

## Running Google Chrome

Once connected to the desktop, you can:

1. Open Terminal (Applications > Terminal)
2. Run Chrome:
   ```bash
   google-chrome --no-sandbox
   ```

### Running Chrome with Remote Debugging

To enable remote debugging on port 9222 (exposed as 9223):

```bash
google-chrome --no-sandbox --remote-debugging-port=9222 --remote-debugging-address=0.0.0.0
```

## Environment Variables

You can customize the following environment variables:

- `VNC_RESOLUTION`: Screen resolution (default: 1280x720)
- `VNC_COL_DEPTH`: Color depth (default: 24)
- `VNC_PW`: VNC password (default: password1234)

Example:
```bash
docker run -d \
  -p 5901:5901 -p 6901:6901 -p 9223:9222 \
  -e VNC_RESOLUTION=1920x1080 \
  -e VNC_COL_DEPTH=24 \
  --shm-size=2g \
  ubuntu-vnc-chrome
```

## Stopping the Container

### Using Docker Compose

```bash
docker-compose down
```

### Using Docker directly

```bash
docker stop <container_id>
```

## Troubleshooting

### Chrome crashes or won't start

- Ensure `--shm-size=2g` is set (Chrome needs shared memory)
- Use `--no-sandbox` flag when running Chrome

### Can't connect via VNC/noVNC

- Verify ports 5901 and 6901 are not in use by other applications
- Check if the container is running: `docker ps`
- Check logs: `docker-compose logs` or `docker logs <container_id>`

### Display issues

- Try adjusting `VNC_RESOLUTION` environment variable
- Restart the container
