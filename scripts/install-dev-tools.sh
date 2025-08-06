#!/bin/bash
set -eux -o pipefail

cur_dir=$(pwd)

apt-get update; \
    apt-get install -y --no-install-recommends \
        g++ golang pkg-config cmake curl git ca-certificates autotools-dev automake autoconf libtool flex bison python3 xz-utils libltdl-dev groff-base ninja-build libnghttp2-dev libpcap-dev; \
    apt-get purge -y libssl-dev libcurl4-openssl-dev
    rm -rf /var/lib/apt/lists/* ; \
    mkdir /build

cd /build

curl -L -O https://github.com/aws/aws-lc/archive/refs/tags/v1.57.1.tar.gz; \
    tar -xzf v1.57.1.tar.gz; \
    mkdir aws-lc-build; \
    cd aws-lc-build; \
    cmake -GNinja -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=1 ../aws-lc-1.57.1; \
    ninja -C build run_tests; \
    ninja -C build install; \
    cd ..

curl -L -O https://github.com/c-ares/c-ares/releases/download/v1.34.5/c-ares-1.34.5.tar.gz; \
    tar -xzf c-ares-1.34.5.tar.gz; \
    cd c-ares-1.34.5; \
    ./configure --disable-static; \
    make; \
    make install; \
    cd ..

curl -L -O https://www.samba.org/ftp/talloc/talloc-2.4.3.tar.gz; \
    tar -xzf talloc-2.4.3.tar.gz; \
    cd talloc-2.4.3; \
    ./configure --disable-python; \
    make; \
    make install; \
    cd ..

curl -L -O https://curl.se/download/curl-8.15.0.tar.gz; \
    tar -xzf curl-8.15.0.tar.gz; \
    cd curl-8.15.0; \
    CFLAGS=-Wl,-rpath=/usr/local/lib ./configure --with-openssl --disable-static --enable-ares --without-libpsl --disable-docs --with-nghttp2; \
    make; \
    make install; \
    apt-get purge -y curl
    cd ..

cd $cur_dir
rm -rf /build
./configure \
    --with-openssl-lib-dir=/usr/local/lib \
    --with-openssl-include-dir=/usr/local/include \
    --with-large-files



