SUMMARY = "Create /etc/rcS.d and start dnsmasq with static IP at boot"
LICENSE = "CLOSED"

SRC_URI = "file://mpsoc-net file://dnsmasq.conf"
S = "${WORKDIR}"

RDEPENDS:${PN} += "dnsmasq"

do_install() {
    install -d ${D}${sysconfdir}
    install -m 0644 ${WORKDIR}/dnsmasq.conf ${D}${sysconfdir}/dnsmasq.conf

    install -d ${D}${sysconfdir}/init.d
    install -m 0755 ${WORKDIR}/mpsoc-net ${D}${sysconfdir}/init.d/mpsoc-net

    # rcS runner expects this directory; create it
    install -d ${D}${sysconfdir}/rcS.d

    # start late
    ln -sf ../init.d/mpsoc-net ${D}${sysconfdir}/rcS.d/S99mpsoc-net
}

FILES:${PN} += "${sysconfdir}/dnsmasq.conf ${sysconfdir}/init.d/mpsoc-net ${sysconfdir}/rcS.d/S99mpsoc-net"

