SUMMARY = "Command-line fuzzy finder"
HOMEPAGE = "https://github.com/junegunn/fzf"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://src/${GO_IMPORT}/LICENSE;md5=8f77823a833a556c88e2c696bdd45aac"

SRC_URI = " \
    git://github.com/junegunn/fzf.git;branch=master;protocol=https \
    file://fzf.sh \
"

SRCREV = "d579e335b5aa30e98a2ec046cb782bbb02bc28ad"

GO_IMPORT = "github.com/junegunn/fzf"
GO_INSTALL = "${GO_IMPORT}"

inherit go-mod

# Upstream has go.mod/go.sum but no vendor/; modules are fetched at build time.
do_compile[network] = "1"

do_install() {
    go_do_install

    install -d ${D}${sysconfdir}/profile.d
    install -m 0755 ${WORKDIR}/fzf.sh ${D}${sysconfdir}/profile.d/fzf.sh
}

FILES:${PN} += "${sysconfdir}/profile.d/fzf.sh"
RDEPENDS:${PN} += "bash"
