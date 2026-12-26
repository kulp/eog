FROM debian:trixie-slim AS base

RUN apt update

# Avoid installing heavy TeX dependencies.
# EOG083 draws its star marks in DejaVu Sans; without it fontconfig falls
# back to URW Base 35, which lacks U+2605, and typesetting aborts.
RUN apt install -y --no-install-recommends lilypond=2.24.4-5 fonts-dejavu-core

# Install dependencies for book build:
RUN apt install --no-install-recommends \
    aspell-en \
    git \
    imagemagick \
    libarray-group-perl \
    libfile-slurp-perl \
    liblingua-stem-perl \
    libperl6-slurp-perl \
    libregexp-common-perl \
    libtext-aspell-perl \
    libtext-trim-perl \
    make \
    poppler-utils \
    -y # end of list

# Install tectonic
ARG TECTONIC_VERSION=0.17.0
RUN apt install -y curl
RUN curl --location https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${TECTONIC_VERSION}/tectonic-${TECTONIC_VERSION}-$(uname -m)-unknown-linux-musl.tar.gz | tar -C /usr/bin --extract --gzip

# Disable a security workaround for Ghostscript:
# (see https://stackoverflow.com/a/59193253)
RUN sed -i '/PDF/{/rights=.*none/d}' /etc/ImageMagick*/policy.xml

RUN lilypond --version
