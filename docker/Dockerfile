ARG LILYPOND_VERSION=2.24.1

FROM jeandeaual/lilypond:$LILYPOND_VERSION AS lilypond

FROM debian:bullseye-slim AS base
COPY --from=lilypond /lilypond /lilypond
ENV PATH="/lilypond/bin:${PATH}"

RUN sed -i 's|deb.debian.org/debian-security|archive.debian.org/debian-security|' /etc/apt/sources.list && \
  apt update
# See https://github.com/jeandeaual/docker-lilypond/blob/b9ccedde161cf7258844c9b9c5a17d37b64887c9/Dockerfile#L77
RUN \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    # LilyPond run dependencies
    libglib2.0-0 \
    guile-2.2 \
    libpangoft2-1.0-0 \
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
    libtext-aspell-perl \
    libtext-trim-perl \
    -y # end of list

# Install tectonic
ARG TECTONIC_VERSION=0.17.0
RUN apt install -y curl
RUN curl --location https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${TECTONIC_VERSION}/tectonic-${TECTONIC_VERSION}-$(uname -m)-unknown-linux-musl.tar.gz | tar -C /usr/bin --extract --gzip

# Disable a security workaround for Ghostscript:
# (see https://stackoverflow.com/a/59193253)
RUN sed -i '/PDF/{/rights=.*none/d}' /etc/ImageMagick*/policy.xml
