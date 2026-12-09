# Imagen para hosts, switches y servidores de los laboratorios de Redes II
FROM alpine:3.20

RUN apk add --no-cache \
      bash iproute2 iputils bridge-utils ethtool \
      tcpdump nftables conntrack-tools \
      dnsmasq bind-tools curl netcat-openbsd iperf3 mtr \
      busybox-extras wireguard-tools

# Pagina por defecto para el servidor web de los labs (busybox httpd)
RUN mkdir -p /www && echo "Servidor web del laboratorio Redes II" > /www/index.html

CMD ["sleep", "infinity"]
