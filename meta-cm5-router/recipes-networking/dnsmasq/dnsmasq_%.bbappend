# Tell Bitbake to look in your local 'files' directory first
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Add your custom files to the source list
SRC_URI += " \
    file://dnsmasq.conf \
    file://dnsmasq.service \
"

inherit systemd

SYSTEMD_SERVICE:${PN} = "dnsmasq.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"



# Use :append to modify the existing install task
do_install:append() {
    # Overwrite the default config with yours
    install -m 0644 ${WORKDIR}/dnsmasq.conf ${D}${sysconfdir}/dnsmasq.conf
    
    # Overwrite the service file (if yours is different)
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/dnsmasq.service ${D}${systemd_system_unitdir}/dnsmasq.service
}
