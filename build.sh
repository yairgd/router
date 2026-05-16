#!/usr/bin/env bash
set -euo pipefail

# -------------------------
# Paths / config HOST
# -------------------------
WORKDIR="${WORKDIR:-/run/media/yair/43e1e424-8ae8-48c9-bde4-4ccf4592b031/rpi5/yocto}"
DOCKER_IMAGE="${DOCKER_IMAGE:-yocto-xilinx-5.0.4}"
DOCKER_WORKDIR="/home/yocto"

YOCTO_BRANCH="${YOCTO_BRANCH:-scarthgap}"
MACHINE_NAME="${MACHINE_NAME:-cm5-adguard}"
DISTRO_NAME="${DISTRO_NAME:-cm5-router}"

IMAGE_NAME="${IMAGE_NAME:-cm5-adguard-image}"

DOCKER_UID="${DOCKER_UID:-$(id -u)}"
DOCKER_GID="${DOCKER_GID:-$(id -g)}"

SSH_SOCK="${SSH_AUTH_SOCK:-}"

die() { echo "ERROR: $*" >&2; exit 1; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Missing command: $1"
}

make_docker_identity_files() {
  getent passwd "$(id -u)" > ~/docker_passwd
  cp /etc/group ~/docker_group
}

make_clean() {
  echo "==> Cleaning workspace: $WORKDIR"
  rm -rf "$WORKDIR"
}

host_init() {
  need_cmd docker
  need_cmd git

  mkdir -p "$WORKDIR"
  make_docker_identity_files

  echo "==> Host init done."
}

run_yocto_docker() {
  need_cmd docker
  local cmd="$1"

  local ssh_args=()
  if [ -n "$SSH_SOCK" ] && [ -S "$SSH_SOCK" ]; then
    ssh_args+=( -v "$SSH_SOCK:/run/ssh-agent.sock" -e SSH_AUTH_SOCK=/run/ssh-agent.sock )
  fi

docker run --rm -it \
  --privileged \
  -u $(id -u):$(id -g) \
  -v /dev/bus/usb:/dev/bus/usb \
  -v /tmp:/tmp \
  -v "$WORKDIR:$DOCKER_WORKDIR" \
  -v /home/yair/.ssh:/home/yocto/.ssh:ro \
  -w "$DOCKER_WORKDIR" \
  "$DOCKER_IMAGE" \
  bash -lc "$cmd"
}

make_init() {
  echo "==> Yocto init for CM5 / Raspberry Pi"

  mkdir -p "$WORKDIR"

  run_yocto_docker "
    set -e

    cd '$DOCKER_WORKDIR'

    echo '==> Clone repos if missing'

    [ -d poky/.git ] || git clone git://git.yoctoproject.org/poky
    [ -d meta-raspberrypi/.git ] || git clone git://git.yoctoproject.org/meta-raspberrypi
    [ -d meta-openembedded/.git ] || git clone https://git.openembedded.org/meta-openembedded

    echo '==> Checkout branch: $YOCTO_BRANCH'

    cd '$DOCKER_WORKDIR/poky'
    git fetch --all
    git checkout '$YOCTO_BRANCH'

    cd '$DOCKER_WORKDIR/meta-raspberrypi'
    git fetch --all
    git checkout '$YOCTO_BRANCH'

    cd '$DOCKER_WORKDIR/meta-openembedded'
    git fetch --all
    git checkout '$YOCTO_BRANCH'

    echo '==> Init build dir'

    cd '$DOCKER_WORKDIR'
    source ./poky/oe-init-build-env

    echo '==> Add layers'

    bitbake-layers add-layer ../meta-raspberrypi || true
    bitbake-layers add-layer ../meta-openembedded/meta-oe || true
    bitbake-layers add-layer ../meta-openembedded/meta-python || true
    bitbake-layers add-layer ../meta-openembedded/meta-networking || true
    bitbake-layers add-layer ../meta-openembedded/meta-python || true
    bitbake-layers add-layer ../meta-cm5-router || true
    

    echo '==> Configure MACHINE and DISTRO'

    sed -i '/^DISTRO[[:space:]]*=/d' conf/local.conf
    sed -i '/^MACHINE[[:space:]]*=/d' conf/local.conf
    sed -i '/^VIRTUAL-RUNTIME_init_manager/d' conf/local.conf
    sed -i '/^DISTRO_FEATURES/d' conf/local.conf

    {
      echo ''
      echo 'MACHINE = \"$MACHINE_NAME\"'
      echo 'DISTRO = \"$DISTRO_NAME\"'
    } >> conf/local.conf

    echo '==> local.conf machine/distro:'
    grep -E '^(MACHINE|DISTRO)[[:space:]]*=' conf/local.conf || true

    echo '==> Layers:'
    bitbake-layers show-layers

    echo '==> Available Raspberry machines:'
    ls ../meta-raspberrypi/conf/machine | grep raspberrypi || true

    echo '==> Init done.'
  "
}


make_yocto() {
  echo "==> Build Yocto image"

  run_yocto_docker "
    set -e

    cd '$DOCKER_WORKDIR/poky'
    source oe-init-build-env build

    MACHINE="cm5-adguard" bitbake '$IMAGE_NAME'
  "
}

run_docker() {
  run_yocto_docker "/bin/bash"
}

flash_image() {
  local dev="${1:-}"
  [ -n "$dev" ] || die "Usage: $0 flash /dev/sdX"

  local image="$WORKDIR/poky/build/tmp/deploy/images/$MACHINE_NAME/$IMAGE_NAME-$MACHINE_NAME.wic"

  [ -f "$image" ] || die "Image not found: $image"

  echo "==> Flashing $image to $dev"
  sudo dd if="$image" of="$dev" bs=4M status=progress conv=fsync
  sync
}

usage() {
  cat <<EOF
Usage: $0 <command>

Commands:
  clean       - Remove workspace
  init        - Prepare host files
  make_init   - Clone Yocto repos, checkout branch, add layers
  build       - Build image
  flash DEV   - Flash image to device, example: ./build.sh flash /dev/sdb
  debug       - Open shell inside Docker
  all         - init -> make_init -> build

Env:
  WORKDIR=/path
  DOCKER_IMAGE=image
  YOCTO_BRANCH=scarthgap
  MACHINE_NAME=raspberrypi5
  IMAGE_NAME=core-image-minimal
EOF
  exit 1
}

[ $# -ge 1 ] || usage
COMMAND="$1"

case "$COMMAND" in
  clean)      make_clean ;;
  init)       host_init ;;
  make_init)  make_init ;;
  build)      make_yocto ;;
  flash)      flash_image "${2:-}" ;;
  debug)      run_docker ;;
  all)
    host_init
    make_init
    make_yocto
    ;;
  *) usage ;;
esac
