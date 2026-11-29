FROM --platform=linux/amd64 ubuntu:24.04

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN test "$(dpkg --print-architecture)" = amd64 \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash binutils bzip2 ca-certificates curl file gcc g++ gdb git libc6-dev \
        libncurses-dev make nasm opam patch pkg-config python3 rlwrap strace \
        sudo unzip valgrind wget xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

# Relink the vendor's 8.4 objects for current ncurses and GCC's PIE default.
RUN set -eu; \
    build_dir="$(mktemp -d)"; \
    cd "$build_dir"; \
    curl -fsSL --retry 3 -o petite.tar.gz https://www.scheme.com/csv8.4/pcsv8.4-a6le.tar.gz; \
    echo '464391966661abfbb917a0af479840daf9486baabe2d5831df09bc92fdb0d946  petite.tar.gz' | sha256sum -c -; \
    tar -xzf petite.tar.gz; \
    cd csv8.4/custom; \
    ./configure --64 --force-relink --installprefix=/usr/local; \
    make install 'C=gcc -m64 -no-pie'; \
    test "$(petite --version 2>&1)" = 8.4; \
    cd /; \
    rm -rf "$build_dir"

# Ubuntu 24.04 already reserves UID 1000 for ubuntu. Reuse it for WSL bind mounts.
RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu \
    && visudo -cf /etc/sudoers.d/ubuntu

USER ubuntu
ENV HOME=/home/ubuntu
WORKDIR /home/ubuntu

# Build the switch once. Docker isolates the build, so opam needs no nested sandbox.
RUN opam init --bare --disable-sandboxing --no-setup --yes \
    && opam switch create course ocaml-base-compiler.4.14.3 --yes --jobs=2 \
    && opam install --switch=course --yes --jobs=2 \
        dune.3.17.2 ocamlfind.1.9.8 ocaml-lsp-server.1.17.0 utop.2.15.0 \
    && opam clean --all-switches --download-cache --logs

ENV PATH=/home/ubuntu/.opam/course/bin:$PATH \
    CAML_LD_LIBRARY_PATH=/home/ubuntu/.opam/course/lib/stublibs:/home/ubuntu/.opam/course/lib/ocaml/stublibs
RUN printf '\n# Load the selected opam switch in interactive shells.\neval "$(opam env --shell=bash)"\n' >> "$HOME/.bashrc"
WORKDIR /workspace
