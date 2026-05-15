SUMMARY = "PPPoE configuration for CM5 router"
DESCRIPTION = "Installs PPPoE configuration and systemd service"
LICENSE = "CLOSED"

inherit systemd

SRC_URI += " \
    file://provider \
    file://pap-secrets \
    file://chap-secrets \
    file://pppoe.service \
"

S = "${WORKDIR}"

RDEPENDS:${PN} += " \
    ppp \
    rp-pppoe \
"

SYSTEMD_SERVICE:${PN} = "pppoe.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

do_install() {

    install -d ${D}${sysconfdir}/ppp/peers
    install -d ${D}${sysconfdir}/systemd/system

    install -m 0644 ${WORKDIR}/provider \
        ${D}${sysconfdir}/ppp/peers/provider

    install -m 0600 ${WORKDIR}/pap-secrets \
        ${D}${sysconfdir}/ppp/pap-secrets

    install -m 0600 ${WORKDIR}/chap-secrets \
        ${D}${sysconfdir}/ppp/chap-secrets

    install -m 0644 ${WORKDIR}/pppoe.service \
        ${D}${sysconfdir}/systemd/system/pppoe.service
}

FILES:${PN} += " \
    ${sysconfdir}/ppp \
    ${sysconfdir}/systemd/system/pppoe.service \
"
