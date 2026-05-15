SUMMARY = "Hello Merlin"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://hello.c"
S = "${WORKDIR}"

TARGET_LDFLAGS:append = " -Wl,--hash-style=gnu"

#INSANE_SKIP:${PN} += "ldflags" - to skip error

do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS}   hello.c -o hello
}

do_install() {
    install -d ${D}${bindir}
    install -m 0755 hello ${D}${bindir}
}

