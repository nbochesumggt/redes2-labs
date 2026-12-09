# Router del curso: FRRouting oficial + herramientas para NAT, firewall,
# relay DHCP, VPN y captura de trafico.
FROM quay.io/frrouting/frr:10.2.1

RUN apk add --no-cache \
      nftables conntrack-tools dnsmasq tcpdump \
      wireguard-tools curl iputils bind-tools
