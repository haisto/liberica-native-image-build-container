FROM ubuntu:16.04 AS builder

ARG TARGETPLATFORM
ARG JDK_MAJOR_VERSION=25
ARG JDK_VERSION=25.0.1
ARG JDK_BUILD=+8.1
ARG GRAALVM_PKG_TEMPLATE=https://github.com/graalvm/graalvm-ce-builds/releases/download/jdk-${JDK_VERSION}/graalvm-community-jdk-${JDK_VERSION}_%s_bin.tar.gz

ARG ZLIB_VERSION="1.3.2"
ARG ZLIB_LOCATION="https://zlib.net/fossils/zlib-$ZLIB_VERSION.tar.gz"

ENV LANG=en_US.UTF-8 \
    JAVA_HOME=/opt/graalvm-community-java$JDK_MAJOR_VERSION

RUN sed -i 's@//.*ports.ubuntu.com@//mirrors.ustc.edu.cn@g' /etc/apt/sources.list \
    && sed -i 's@//.*archive.ubuntu.com@//mirrors.ustc.edu.cn@g' /etc/apt/sources.list \
    && apt-get update \
    && apt-get install -y apt-transport-https gnupg wget curl gzip \
    && apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys C8EC952E2A0E1FBDC5090F6A2C277A0A352154E5 \
    && echo "deb https://ppa.launchpadcontent.net/ubuntu-toolchain-r/test/ubuntu xenial main" > /etc/apt/sources.list.d/ubuntu-toolchain-r-test.list \
    && apt-get update \
    && apt-get install -y gcc-9 g++-9 binutils dpkg-dev libc6-dev \
    && update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-9 90 \
    && update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-9 90 \
    && rm /etc/apt/sources.list.d/ubuntu-toolchain-r-test.list \
    && apt-key del C8EC952E2A0E1FBDC5090F6A2C277A0A352154E5 \
    && apt-get autoremove --purge -y \
    && apt-get clean \
    && apt-get update && apt-get install -y wget curl gzip \
    GRAALVM_ARCH=$( [ "$TARGETPLATFORM" = "linux/amd64" ] && echo "linux-x64" || echo "linux-aarch64" ) && \
    GRAALVM_PKG=$(printf "$GRAALVM_PKG_TEMPLATE" "$GRAALVM_ARCH") && \
    wget --tries=100 -c -O graalvm.tar.gz ${GRAALVM_PKG} \
    && tar -xzvf graalvm.tar.gz -C /opt/ \
    && rm graalvm.tar.gz \
    && mv /opt/graalvm-community-openjdk-$JDK_VERSION$JDK_BUILD $JAVA_HOME \
    # Set alternative links \
    && mkdir -p "/usr/java" \
    && ln -sfT "$JAVA_HOME" /usr/java/default \
    && ln -sfT "$JAVA_HOME" /usr/java/latest \
    && for bin in "$JAVA_HOME/bin/"*; do \
    base="$(basename "$bin")"; \
    [ ! -e "/usr/bin/$base" ]; \
    update-alternatives --install "/usr/bin/$base" "$base" "$bin" 20000; \
    done

RUN wget -c --tries=100 $ZLIB_LOCATION && tar -xvf zlib-$ZLIB_VERSION.tar.gz \
    && cd zlib-$ZLIB_VERSION \
    && ./configure --static \
    && make -j"$(nproc)" libz.a && make install \
    && cd .. \
    && rm -rf zlib-$ZLIB_VERSION zlib-$ZLIB_VERSION.tar.gz

CMD java --version
