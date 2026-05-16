# Use Ubuntu 22.04 LTS as base
FROM ubuntu:22.04

# Avoid interaction during package install
ENV DEBIAN_FRONTEND=noninteractive

# Install necessary dependencies (Yocto + PetaLinux)
RUN apt-get update && apt-get install -y \
    \
    # Core build & Yocto
    gawk \
    wget \
    git \
    diffstat \
    unzip \
    zip \
    texinfo \
    gcc \
    build-essential \
    chrpath \
    socat \
    cpio \
    file \
    debianutils \
    \
    # Python (Yocto / PetaLinux scripts)
    python3 \
    python3-pip \
    python3-pexpect \
    python3-git \
    python3-jinja2 \
    \
    # Compression / archives
    xz-utils \
    zstd \
    lz4 \
    \
    # Networking / fetch / DNS / SSL
    curl \
    iputils-ping \
    dnsutils \
    ca-certificates \
    \
    # Locale & shell utilities
    locales \
    sudo \
    vim \
    nano \
    xterm \
    \
    # Repo helper
    repo \
    \
    # PetaLinux REQUIRED tools
    autoconf \
    libtool \
    rsync \
    bc \
    gcc-multilib \
    \
    # Kernel / U-Boot / Kconfig
    flex \
    bison \
    kconfig-frontends \
    \
    # ncurses (menuconfig, mconf)
    libncurses5-dev \
    libncursesw5-dev \
    ncurses-dev \
    libtinfo5 \
    \
    # Graphics / SDK compatibility
    libegl1-mesa \
    libsdl1.2-dev \
    \
    && rm -rf /var/lib/apt/lists/*


# Set locale (important for Yocto / PetaLinux)
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Create a non-root user (yocto)
#RUN useradd -m yocto && echo "yocto ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Set work directory and give permissions
#WORKDIR /home/yocto

# Change ownership
#RUN chown -R yocto:yocto /home/yocto

# Switch to user
#USER yocto

RUN git config --global user.name "Yair Gadelov" && \
    git config --global user.email "yair.gadelov@gmainl.com"

# Default to bash
CMD ["/bin/bash"]

#SSL_CERT_FILE=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/certs/ca-certificates.crt
#GIT_SSL_CAINFO=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/certs/ca-certificates.crt

#SSL_CERT_FILE=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/certs/ca-certificates.crt
#GIT_SSL_CAINFO=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/c



#export SSL_CERT_FILE=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/certs/ca-certificates.crt
#export GIT_SSL_CAINFO=/opt/Xilinx/sdk/sysroots/x86_64-petalinux-linux/etc/ssl/certs/ca-certificates.crt

#petalinux-build -x mrproper
#GIT_SSL_CAINFO
