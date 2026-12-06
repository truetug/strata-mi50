#!/bin/sh
# Guarded two-card split trial (LAB-011): Qwen on strata-split-2 over 2x MI50. It takes both cards, so it must not
# start while a serving container runs or any host process holds the GPUs (KFD proc entries). Nothing here stops or
# removes another container, and it never removes an existing trial container of its own name: docker rm it first.
# Run deploy/mi50/run.sh once first: setup downloads the model and writes the strata-*.json config this one is made from.
# Trial defaults, kept apart from the serving config: container strata-split-2, config split-2.json, one request lane,
# 8192-token context (the image picks the engine from STRATA_SPLIT_CARDS), and the port bound to loopback only.
# The model weights mount read-only at /models (set MODELS to the host folder; DATA holds config, mtp and packs).
set -e
NAME="${NAME:-strata-split-2}"
IMAGE="${IMAGE:-strata-mi50-split-2:0.2.24-lab011}"
DATA="${DATA:-$HOME/strata-data}"
MODELS="${MODELS:-/mnt/work/models}"
PORT="${PORT:-8096}"
KFD_PROC_DIR="${KFD_PROC_DIR:-/sys/class/kfd/kfd/proc}"
RENDER_GID="$(getent group render | cut -d: -f3)"
for other in strata-new strata-mi50 strata-glm5 strata-split; do
  if [ "$(docker inspect -f '{{.State.Running}}' "$other" 2>/dev/null)" = "true" ]; then
    echo "$other is running: stop it first (docker stop $other)" >&2
    exit 1
  fi
done
if docker inspect "$NAME" >/dev/null 2>&1; then
  echo "$NAME exists: this launcher never removes it; docker rm $NAME first" >&2
  exit 1
fi
if ! KFD_PIDS="$(ls -A "$KFD_PROC_DIR" 2>/dev/null)"; then
  echo "cannot read $KFD_PROC_DIR: GPU occupancy unchecked, refusing to start $NAME" >&2
  exit 1
fi
if [ -n "$KFD_PIDS" ]; then
  echo "GPU process(es) on the host (PIDs: $KFD_PIDS in $KFD_PROC_DIR): stop the holder first" >&2
  exit 1
fi
[ -d "$MODELS" ] || { echo "models mount $MODELS is missing: set MODELS to the host folder with the GGUF shards" >&2; exit 1; }
# shellcheck disable=SC2086
docker run -d --name "$NAME" \
  --device=/dev/kfd --device=/dev/dri --group-add video ${RENDER_GID:+--group-add $RENDER_GID} \
  --ipc=host --ulimit memlock=-1 --security-opt seccomp=unconfined \
  -p "127.0.0.1:$PORT:8080" \
  -v "$DATA:/data" \
  -v "$MODELS:/models:ro" \
  -e SPLIT_CONFIG=/data/config/split-2.json \
  -e HSA_ENABLE_SDMA=0 -e HSA_FORCE_FINE_GRAIN_PCIE=1 -e GPU_MAX_HW_QUEUES=8 \
  ${STRATA_EXTRA_ENV:-} \
  "$IMAGE"
echo "started $NAME ($IMAGE) on 127.0.0.1:$PORT; logs: docker logs -f $NAME"
