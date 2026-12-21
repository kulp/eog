# LilyPond 2.26.0. Upstream publishes no linux binaries for every
# architecture we build on, so the image mixes two distributions'
# artifacts, both pinned by URL:
#   - the binary and core data from Debian sid's lilypond packages
#     (sid's guile-3.0 stack is ABI-compatible with trixie's);
#   - the font set from Alpine edge's community package, because neither
#     the Debian packages nor Fedora's rpm ship the Emmentaler OTFs.
ARG LILYPOND_VERSION=2.26.0
ARG ALPINE_ARCH=aarch64

FROM debian:trixie-slim AS lilypond26
ARG LILYPOND_VERSION
ARG ALPINE_ARCH
ARG DEBIAN_RELEASE=3
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir /opt/lp26 \
    && curl -fsSL -o /tmp/lp.deb \
        "http://ftp.debian.org/debian/pool/main/l/lilypond/lilypond_${LILYPOND_VERSION}-${DEBIAN_RELEASE}_${TARGETARCH:-arm64}.deb" \
    && curl -fsSL -o /tmp/lpd.deb \
        "http://ftp.debian.org/debian/pool/main/l/lilypond/lilypond-data_${LILYPOND_VERSION}-${DEBIAN_RELEASE}_all.deb" \
    && curl -fsSL -o /tmp/lp.apk \
        "https://dl-cdn.alpinelinux.org/alpine/edge/community/${ALPINE_ARCH}/lilypond-${LILYPOND_VERSION}-r0.apk" \
    && dpkg-deb -x /tmp/lp.deb /opt/lp26 \
    && dpkg-deb -x /tmp/lpd.deb /opt/lp26 \
    && mkdir /tmp/apk \
    && tar -xzf /tmp/lp.apk -C /tmp/apk \
    && cp -a /tmp/apk/usr/share/lilypond/${LILYPOND_VERSION}/. \
        /opt/lp26/usr/share/lilypond/${LILYPOND_VERSION}/ \
    && rm -rf /tmp/lp.deb /tmp/lpd.deb /tmp/lp.apk /tmp/apk \
    && rm -f /opt/lp26/usr/share/python3/runtime.d/lilypond-data.rtupdate

FROM debian:trixie-slim AS base
COPY --from=lilypond26 /opt/lp26 /

RUN apt update
RUN \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    # LilyPond run dependencies
    libglib2.0-0t64 \
    guile-3.0-libs \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libgc1 \
    libpng16-16t64 \
    zlib1g \
    fontconfig \
    fonts-dejavu \
    # Not installed by LilyPond anymore since 2.23.80
    fonts-urw-base35 \
    # Remove if / when Ghostscript gets replaced by Cairo
    ghostscript \
    # Required when building with --enable-cairo-backend
    libcairo2 \
    # For convert-ly
    python-is-python3 \
    # LilyPond optional dependencies
    extractpdfmark \
    # To transform PDFs (e.g. rotate)
    qpdf

RUN apt install -y make

# Install dependencies for book build:
RUN apt install \
    git \
    imagemagick \
    libarray-group-perl \
    libfile-slurp-perl \
    liblingua-stem-perl \
    libperl6-slurp-perl \
    libregexp-common-perl \
    libtext-trim-perl \
    -y # end of list

# Disable a security workaround for Ghostscript:
# (see https://stackoverflow.com/a/59193253)
RUN sed -i '/PDF/{/rights=.*none/d}' /etc/ImageMagick*/policy.xml

RUN lilypond --version
