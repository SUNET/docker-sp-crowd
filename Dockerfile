FROM debian:trixie
LABEL maintainer="jarkko.leponiemi@eduix.fi"
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get -q update \
    && apt-get -y dist-upgrade \
    && apt-get -y install --no-install-recommends \
        apache2 \
        libapache2-mod-shib \
        ssl-cert \
        augeas-tools \
        libcgi-pm-perl \
        hostname \
        ca-certificates \
        iputils-ping \
        procps \
        bind9-host \
        netcat-openbsd \
        curl \
        less \
    && apt-get -y autoremove \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
RUN a2enmod rewrite ssl shib headers cgi proxy proxy_http remoteip
ENV SP_HOSTNAME=sp.example.com
ENV SP_CONTACT=noc@nordu.net
ENV SP_ABOUT=/
ENV METADATA_SIGNER=md-signer2.crt
ENV DEFAULT_LOGIN=md.nordu.net
RUN rm -f /etc/apache2/sites-available/*
RUN rm -f /etc/apache2/sites-enabled/*
ADD start.sh /start.sh
RUN chmod a+rx /start.sh
ADD certs/ /etc/shibboleth/
ADD attribute-map.xml /etc/shibboleth/attribute-map.xml
ADD secure /var/www/secure
RUN chmod a+rx /var/www/secure/index.cgi
COPY /apache2.conf /etc/apache2/
ADD shibd.logger /etc/shibboleth/shibd.logger
EXPOSE 443
EXPOSE 80
ENTRYPOINT ["/start.sh"]
