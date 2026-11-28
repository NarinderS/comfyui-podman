FROM ghcr.io/prefix-dev/pixi:0.85.0

WORKDIR /env
COPY pixi.toml .
RUN --mount=type=cache,target=/root/.cache/rattler \
    --mount=type=bind,source=ComfyUI/requirements.txt,target=/tmp/requirements.txt \
    pixi import --format pypi-txt --feature comfyui --environment default /tmp/requirements.txt && \
    pixi install

WORKDIR /ComfyUI
EXPOSE 8080
CMD ["pixi", "run", "--manifest-path", "/env", "--frozen", "python", "-u", "main.py", "--listen", "--port", "8080"]
