# Builds the Echoes of Grace project end to end: the default goal of the
# top-level Makefile (`make -j10`) produces PDFs, SVGs, MIDI files, lyrics,
# MP3s, the HTML index, and the LaTeX book.
#
# Tested with rootless podman on linux/arm64.

# LilyPond version pinned as in the project's CI (docker/Dockerfile and
# .github/workflows/lilypond.yml).
ARG LILYPOND_VERSION=2.24.1
FROM docker.io/jeandeaual/lilypond:${LILYPOND_VERSION} AS lilypond

FROM debian:trixie-slim AS deps
COPY --from=lilypond /lilypond /lilypond
ENV PATH "/lilypond/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        bzip2 \
        # Build machinery and version stamping for booklayout/revision.tex
        make \
        git \
        # LilyPond run dependencies of the copied toolchain (package names
        # adjusted for the Debian time64 transition).
        libglib2.0-0t64 \
        guile-2.2 \
        libpangoft2-1.0-0 \
        fontconfig \
        fonts-dejavu \
        fonts-urw-base35 \
        ghostscript \
        libcairo2 \
        extractpdfmark \
        qpdf \
        # MIDI rendering chain: midish, fluidsynth, lame, tagging
        midish \
        fluidsynth \
        lame \
        id3v2 \
        # Packaging and compression
        zip \
        zopfli \
        brotli \
        # SVG postprocessing
        xmlstarlet \
        inkscape \
        bc \
        # Rasterizing PDF pages for book metrics
        imagemagick \
        ghostscript \
        # JavaScript tooling (svgo)
        nodejs \
        npm \
        # Perl module dependencies of scripts/*.pl (mp3info2 ships in
        # libmp3-tag-perl)
        libmp3-tag-perl \
        libcgi-pm-perl \
        libfile-slurp-perl \
        libarray-group-perl \
        liblist-moreutils-perl \
        liblingua-stem-perl \
        libperl6-slurp-perl \
        libregexp-common-perl \
        libtext-trim-perl \
        libtext-aspell-perl \
        aspell \
        aspell-en \
        # Fonts referenced by the LaTeX book covers
        fonts-texgyre \
    && rm -rf /var/lib/apt/lists/*

# ImageMagick must be allowed to rasterize PDFs for the metrics extraction.
# (Same workaround as docker/Dockerfile; see
# https://stackoverflow.com/a/59193253.)
RUN sed -i '/PDF/{/rights=.*none/d}' /etc/ImageMagick-*/policy.xml

# svgo optimizes the generated SVGs. Pinned to 3.x, which supports
# the --multipass flag used by the Makefile.
RUN npm install -g svgo@3

# Tectonic typesets the book; there is no Debian package.
ARG TECTONIC_VERSION=0.15.0
RUN curl -fsSL \
        "https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${TECTONIC_VERSION}/tectonic-${TECTONIC_VERSION}-aarch64-unknown-linux-musl.tar.gz" \
        | tar -xz -C /usr/local/bin tectonic

# Piano soundfont for fluidsynth: YDP Grand Piano (CC-BY-3.0), from
# https://freepats.zenvoid.org/Piano/acoustic-grand-piano.html
RUN curl -fsSL -o /tmp/ydp-grand-piano.tar.bz2 \
        "https://freepats.zenvoid.org/Piano/YDP-GrandPiano/YDP-GrandPiano-SF2-20160804.tar.bz2" \
    && mkdir /tmp/ydp \
    && tar -xjf /tmp/ydp-grand-piano.tar.bz2 -C /tmp/ydp \
    && install -D -m 644 "$(find /tmp/ydp -name '*.sf2')" \
        /usr/local/share/soundfonts/YDP-GrandPiano.sf2 \
    && rm -rf /tmp/ydp /tmp/ydp-grand-piano.tar.bz2

FROM deps AS build

WORKDIR /src
COPY . .

# Point the fluidsynth configurations at the installed soundfont.
RUN sed -i "s|soundfont\.file\.path\.here\.changem|/usr/local/share/soundfonts/YDP-GrandPiano.sf2|" variants/MP3/*/fluid.cfg

# booklayout/revision.tex stamps the build with `git describe`; synthesize a
# repository so that it works from a plain source copy.
RUN rm -rf .git \
    && git init -q \
    && git add -A \
    && git -c user.name=build -c user.email=build@localhost commit -qm snapshot \
    && git config --global --add safe.directory '*'

RUN make -j10