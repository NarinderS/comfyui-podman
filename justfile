image := "comfyui-podman"
name := "comfyui"
port := "8080"

_default:
    @just --list

# Start the container, rebuilding first if needed
run: build
    #!/usr/bin/env bash
    set -euo pipefail
    new=$(podman image inspect {{image}} --format '{{{{.Id}}')
    old=$(podman container inspect {{name}} --format '{{{{.Image}}' 2>/dev/null || true)
    if [ "$old" = "$new" ]; then
        podman restart {{name}}
    else
        podman rm -f --ignore {{name}}
        podman run -d -t --name {{name}} \
            --device nvidia.com/gpu=all \
            -p 127.0.0.1:{{port}}:8080 \
            -v ./ComfyUI:/ComfyUI \
            {{image}}
        [ -z "$old" ] || podman rmi "$old" || true
    fi
    echo "http://127.0.0.1:{{port}}"

# Build the image
build:
    podman build -t {{image}} .

# Follow the logs
logs:
    podman logs -f {{name}}

# Stop the container
stop:
    podman stop --ignore {{name}}

# Remove the container and images
clean:
    podman rm -f --ignore {{name}}
    podman rmi -f --ignore {{image}} $(sed -n 's/^FROM //p' Dockerfile)
