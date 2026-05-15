SUMMARY = "AdGuard Home DNS server"
DESCRIPTION = "Network-wide ads and trackers blocking DNS server"
LICENSE = "GPL-3.0-only"
LIC_FILES_CHKSUM = "file://LICENSE.txt;md5=1ebbd3e34237af26da5dc08a4e440464"

SRC_URI = "https://github.com/AdguardTeam/AdGuardHome/releases/download/v${PV}/AdGuardHome_linux_arm64.tar.gz \
           file://AdGuardHome.service \
           file://AdGuardHome.yaml"

SRC_URI[sha256sum] = "2718ad45db96769e2e24272847b140dbaa6b0c873af02cec14ebe27a1c434712"

S = "${WORKDIR}/AdGuardHome"

inherit systemd

SYSTEMD_SERVICE:${PN} = "AdGuardHome.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

INSANE_SKIP:${PN} += "already-stripped"

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${S}/AdGuardHome ${D}${bindir}/AdGuardHome

    install -d ${D}${sysconfdir}/adguardhome
    install -m 0644 ${WORKDIR}/AdGuardHome.yaml ${D}${sysconfdir}/adguardhome/AdGuardHome.yaml

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/AdGuardHome.service ${D}${systemd_system_unitdir}/AdGuardHome.service
}

FILES:${PN} += "\
    ${bindir}/AdGuardHome \
    ${sysconfdir}/adguardhome/AdGuardHome.yaml \
    ${systemd_system_unitdir}/AdGuardHome.service \
"
