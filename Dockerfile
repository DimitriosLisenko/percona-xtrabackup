FROM rockylinux:9 AS builder

COPY . /src
WORKDIR /src

RUN yum install -y \
    dnf-plugins-core \
    epel-release && \
    yum config-manager --set-enabled crb

RUN yum install -y cmake gcc gcc-c++ libaio libaio-devel bison ncurses-devel \
    libgcrypt-devel libcurl-devel libev-devel vim-common \
    python3-sphinx \
    gcc-toolset-12-gcc gcc-toolset-12-gcc-c++ gcc-toolset-12-binutils gcc-toolset-12-annobin-annocheck gcc-toolset-12-annobin-plugin-gcc \
    openssl-devel \
    procps-ng-devel \
    zlib-devel

RUN mkdir build && cd build && \
    cmake -DBUILD_CONFIG=xtrabackup_release -DDOWNLOAD_BOOST=1 -DWITH_BOOST=/src/boost .. && \
    make xbcloud -j$(nproc)

FROM percona/percona-xtrabackup:8.4.0-5

# Copy only the custom xbcloud binary
COPY --from=builder /src/build/bin/xbcloud /usr/bin/xbcloud
