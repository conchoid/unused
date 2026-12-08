FROM haskell:slim-bookworm AS builder

ENV AG_VERSION=0.33.0

RUN DEBIAN_FRONTEND=noninteractive apt-get update && apt-get install -y \
                    wget \
                    automake \
                    pkg-config \
                    libpcre3-dev \
                    zlib1g-dev \
                    liblzma-dev && \
                    rm -rf /var/lib/apt/lists/*

RUN gpg --keyserver hkp://keyserver.ubuntu.com --recv-keys 3F0A04B6 && \
  wget http://geoff.greer.fm/ag/releases/the_silver_searcher-$AG_VERSION.tar.gz -O /tmp/ag.tar.gz && \
  wget http://geoff.greer.fm/ag/releases/the_silver_searcher-$AG_VERSION.tar.gz.asc -O /tmp/ag.tar.gz.asc && \
  gpg --verify  /tmp/ag.tar.gz.asc && \
  tar --directory /tmp -xvzf /tmp/ag.tar.gz && \
  cd /tmp/the_silver_searcher* && ./configure CFLAGS="-D_GNU_SOURCE -fcommon" && make CFLAGS="-D_GNU_SOURCE -fcommon" && make install && \
  rm -r /tmp/*

COPY stack.yaml unused.cabal /app/

WORKDIR /app
RUN stack upgrade && stack setup --install-ghc && stack build --only-dependencies

COPY . /app
RUN stack install

FROM debian:bookworm-slim

COPY --from=builder /usr/local/bin/ag /usr/local/bin/ag
COPY --from=builder /root/.local/bin/unused /usr/local/bin/unused

RUN DEBIAN_FRONTEND=noninteractive apt-get update && apt-get install -y \
                    git \
                    exuberant-ctags \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /code
