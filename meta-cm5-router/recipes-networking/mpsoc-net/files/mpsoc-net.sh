#!/bin/sh
set -e

# Static IP
ifconfig eth0 192.168.20.50 netmask 255.255.255.0 up

# Restart dnsmasq cleanly
killall dnsmasq 2>/dev/null || true
dnsmasq -C /etc/dnsmasq.conf

