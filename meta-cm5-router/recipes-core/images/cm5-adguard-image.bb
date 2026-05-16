SUMMARY = "CM5 AdGuard image"
LICENSE = "MIT"

inherit core-image

IMAGE_FEATURES = "ssh-server-openssh"
IMAGE_FEATURES += "debug-tweaks"

IMAGE_INSTALL += "\
    fzf \
    e2fsprogs-resize2fs \
    ppp rp-pppoe libpcap \
    glibc \
    mc \
    tmux \
    adguardhome \
    openssh \
    iproute2 \
    iptables \
    nftables \
    curl \
    vim \
"
IMAGE_FSTYPES += " wic"
