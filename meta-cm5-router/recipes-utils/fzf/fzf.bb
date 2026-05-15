SUMMARY = "Command-line fuzzy finder"
HOMEPAGE = "https://github.com/junegunn/fzf"
LICENSE = "CLOSED"
# fzf is MIT, 'CLOSED' should only be used for proprietary code
LIC_FILES_CHKSUM = "file://LICENSE;md5=f32230113c23315a6b09339e875df583"

SRC_URI = " \
    git://github.com/junegunn/fzf.git;branch=master;protocol=https \
    file://fzf.sh \
"

SRCREV = "d579e335b5aa30e98a2ec046cb782bbb02bc28ad"



# Use the Go classes to handle the heavy lifting
inherit go go-mod
# This tells the Go class not to try to fetch things during compile

# S usually points to the root of the git repo
S = "${WORKDIR}/git"

# Most Go projects require these to map the import path correctly
GO_IMPORT = "github.com/junegunn/fzf"

do_compile() {
    # 1. Force Go to stay local and not look for modules globally
    export GOTOOLCHAIN=local
    export GO111MODULE=on
    
    # 2. Move to the actual source directory where go.mod is
    cd ${S}
    
    # 3. Build specifically from the current directory
    # We use -mod=vendor because we know the folder exists, 
    # even if it's slightly inconsistent, it's our only offline source.
    go build -mod=vendor -v -o ${B}/fzf .
}

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${B}/${GO_BUILD_BINDIR}/fzf ${D}${bindir}/fzf

    install -d ${D}${sysconfdir}/profile.d
    install -m 0755 ${WORKDIR}/fzf.sh ${D}${sysconfdir}/profile.d/fzf.sh
}
