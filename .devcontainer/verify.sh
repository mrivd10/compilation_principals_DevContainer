#!/usr/bin/env bash
set -Eeuo pipefail
trap 'printf "Verification failed at line %s: %s\n" "$LINENO" "$BASH_COMMAND" >&2' ERR

test "$(uname -m)" = x86_64
test "$(dpkg --print-architecture)" = amd64
test "$(id -u)" -ne 0
sudo -n true
test "$(locale charmap)" = UTF-8
source /etc/os-release
printf '%s (%s)\n' "$PRETTY_NAME" "$(uname -m)"
test "$ID" = ubuntu
test "$VERSION_ID" = 24.04

for tool in bash gcc g++ gdb make nasm ld as objdump pkg-config git curl wget \
    unzip zip file rlwrap strace valgrind python3; do
    command -v "$tool" >/dev/null
done

(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && ocaml hw1.ml)

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cd "$scratch"

scheme_version=$(petite --version 2>&1)
printf 'Petite Chez Scheme %s\n' "$scheme_version"
test "$scheme_version" = 8.4
cat > smoke.scm <<'SCHEME'
(display (+ 20 22))
(newline)
SCHEME
test "$(petite --script smoke.scm)" = 42

printf 'OCaml %s\n' "$(ocamlc -version)"
ocaml -version
ocamlopt -version
ocamlfind query stdlib
ocamllsp --version
printf 'Dune %s\n' "$(dune --version)"
printf 'opam %s\n' "$(opam --version)"
test "$(opam switch show)" = course
test "$(opam exec -- ocamlc -version)" = "$(ocamlc -version)"
cat > smoke.ml <<'OCAML'
let () = print_endline "ocaml-smoke-ok"
OCAML
ocamlc -o smoke-ocaml smoke.ml
test "$(./smoke-ocaml)" = ocaml-smoke-ok
timeout 15s utop smoke.ml > utop.log 2>&1 || { cat utop.log >&2; exit 1; }
grep -Fxq ocaml-smoke-ok utop.log || { cat utop.log >&2; exit 1; }
printf '(lang dune 3.0)\n' > dune-project
printf '(executable (name smoke))\n' > dune
test "$(dune exec ./smoke.exe)" = ocaml-smoke-ok

cat > smoke.c <<'C'
#include <stdio.h>

int main(void) {
    return puts("c-smoke-ok") < 0;
}
C
gcc -g -Wall -Wextra -Werror -o smoke-c smoke.c
test "$(./smoke-c)" = c-smoke-ok
gdb -q -nx -batch -ex 'set disable-randomization off' -ex 'break main' \
    -ex run ./smoke-c > gdb.log 2>&1
grep -Eq '^Breakpoint 1, main ' gdb.log || { cat gdb.log >&2; exit 1; }

cat > smoke.asm <<'ASM'
global _start
section .text
_start:
    mov eax, 60
    xor edi, edi
    syscall
ASM
nasm -f elf64 -o smoke.o smoke.asm
ld -m elf_x86_64 -o smoke-asm smoke.o
./smoke-asm

printf '\nInstalled Ubuntu package versions\n'
dpkg-query -W -f='${Package} ${Version}\n' \
    bash binutils ca-certificates curl file gcc gcc-13 g++ g++-13 gdb git libc6-dev libncurses-dev \
    make nasm opam pkg-config python3 rlwrap strace sudo unzip valgrind wget zip
printf '\nInstalled opam package versions\n'
opam list --installed --columns=name,version --color=never
printf '\nAll checks passed.\n'
