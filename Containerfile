# Builds the Echoes of Grace project end to end: the default goal of the
# top-level Makefile (`make -j10`) produces PDFs, SVGs, MIDI files, lyrics,
# MP3s, the HTML index, and the LaTeX book.
#
# Tested with rootless podman on linux/arm64.

# LilyPond version pinned as in the project's CI (docker/Dockerfile and
# .github/workflows/lilypond.yml).
ARG LILYPOND_VERSION=2.24.1
FROM docker.io/jeandeaual/lilypond:${LILYPOND_VERSION} AS lilypond

# LilyPond 2.24.1 converts PostScript to PDF through the `finddevice`
# operator, which Ghostscript 10 removed. Harvest a pinned Ghostscript 9.53
# from the archived bullseye; its files are laid over the trixie root below,
# taking care never to overwrite existing files.
FROM docker.io/library/debian:bullseye-slim AS ghostscript9
RUN sed -i '/security/d' /etc/apt/sources.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends ghostscript \
    && rm -rf /var/lib/apt/lists/* \
    && { dpkg -L ghostscript libgs9 libgs9-common | while IFS= read -r p; do \
            [ -f "$p" ] && readlink -f "$p"; \
        done; \
        ldd /usr/bin/gs /usr/lib/aarch64-linux-gnu/libgs.so.9 \
            | awk '/=> \//{print $3}' | grep -E '^/(usr/)?lib/' \
            | xargs -r readlink -f; \
      } | grep -vE '^/usr/share/(man|doc)/' | sort -u > /tmp/paths \
    && tar cf /gs9.tar -T /tmp/paths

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
        rsync \
        zopfli \
        brotli \
        # SVG postprocessing
        xmlstarlet \
        inkscape \
        bc \
        # Rasterizing PDF pages for book metrics
        imagemagick \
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

# Lay the pinned Ghostscript 9 over the trixie root. --ignore-existing keeps
# every trixie-owned file (libraries, ImageMagick delegate data) intact; the
# only deliberate overwrite is the gs binary itself.
COPY --from=ghostscript9 /gs9.tar /gs9.tar
RUN mkdir /tmp/gs9root \
    && tar xf /gs9.tar -C /tmp/gs9root \
    && rsync -a --ignore-existing /tmp/gs9root/ / \
    && cp /tmp/gs9root/usr/bin/gs /usr/bin/gs \
    && for d in /usr/share/ghostscript/*/; do \
           [ -e "${d%/}/iccprofiles" ] || ln -s /usr/share/color/icc/ghostscript "${d%/}/iccprofiles"; \
       done \
    && ldconfig \
    && rm -rf /gs9.tar /tmp/gs9root

FROM deps AS build

WORKDIR /src
COPY . .

# Point the fluidsynth configurations at the installed soundfont.
RUN sed -i "s|soundfont\.file\.path\.here\.changem|/usr/local/share/soundfonts/YDP-GrandPiano.sf2|" variants/MP3/*/fluid.cfg

# LilyPond changes directory into the --output directory during compilation,
# which defeats cwd-relative include resolution; expose the shared inc/
# directory inside each variant directory so includes resolve absolutely.
RUN for d in variants/PDF/*/ variants/SVG/*/ variants/MIDI/*/; do \
        ln -s ../../../inc "${d%/}/inc"; \
    done

# LilyPond changes directory into the --output directory during compilation,
# which defeats cwd-relative include resolution; expose the shared inc/
# directory inside each variant directory so includes resolve absolutely.
RUN for d in variants/PDF/*/ variants/SVG/*/ variants/MIDI/*/; do \
        ln -s ../../../inc "${d%/}/inc"; \
    done

# booklayout/revision.tex stamps the build with `git describe`; synthesize a
# repository so that it works from a plain source copy.
RUN rm -rf .git \
    && git init -q \
    && git add -A \
    && git -c user.name=build -c user.email=build@localhost commit -qm snapshot \
    && git config --global --add safe.directory '*'

RUN make -j10