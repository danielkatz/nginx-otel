FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y \
    cmake \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    libpcre3-dev \
    pkg-config \
    libc-ares-dev \
    libre2-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN git clone --depth 1 https://github.com/nginx/nginx.git
WORKDIR /build/nginx
RUN auto/configure --with-compat --with-http_ssl_module

WORKDIR /build
COPY . /build/nginx-otel

WORKDIR /build/nginx-otel/build
RUN cmake -DNGX_OTEL_NGINX_BUILD_DIR=/build/nginx/objs .. && make -j$(nproc)

WORKDIR /build/nginx
RUN auto/configure \
    --prefix=/usr/local/nginx \
    --with-compat \
    --with-http_ssl_module \
    --with-http_v2_module \
    && make -j$(nproc) && make install

RUN mkdir -p /usr/local/nginx/modules && \
    cp /build/nginx-otel/build/ngx_otel_module.so /usr/local/nginx/modules/


FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    libssl3 \
    libpcre3 \
    zlib1g \
    libc-ares2 \
    libre2-9 \
    curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/nginx /usr/local/nginx

EXPOSE 8080

CMD ["/usr/local/nginx/sbin/nginx", "-g", "daemon off;"]

