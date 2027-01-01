FROM debian:bookworm-slim

ARG PACKETVER=20220406
ARG RENEWAL=yes

RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential libmariadb-dev libmariadb-dev-compat libpcre3-dev zlib1g-dev libssl-dev \
      ca-certificates mariadb-client \
    && apt-get clean

WORKDIR /rathena
COPY . /rathena

RUN ./configure --enable-packetver=${PACKETVER} --enable-prere=$([ "$RENEWAL" = "yes" ] && echo no || echo yes) \
    && make clean && make -j"$(nproc)" server

COPY --from=scripts --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
