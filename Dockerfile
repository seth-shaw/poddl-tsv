# Two-stage build:

# Stage 1: Build poddl from source.

FROM debian:bookworm-slim AS builder

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    g++ \
    libcurl4-openssl-dev \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 https://github.com/freshe/poddl.git . \
  && g++ *.cpp -O2 -std=c++11 -lcurl -o /usr/local/bin/poddl

# Stage 2: Build run environment.

FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    wget \
	libcurl4 \
  && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/bin/poddl /usr/local/bin/poddl
COPY download_podcasts.sh /usr/local/bin/download_podcasts.sh
RUN chmod +x /usr/local/bin/download_podcasts.sh

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/download_podcasts.sh"]
