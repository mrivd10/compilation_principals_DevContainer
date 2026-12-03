# BGU Compiler Construction Dev Container

The course tools run in an Ubuntu 24.04 LTS container on `linux/amd64`. The repository is bind-mounted at `/workspace`, so edits survive a rebuild. Keep course files, including the university's `pc.ml`, in the repository.

## Open in VS Code

1. Start Docker Desktop in Linux container mode. Under **Settings → Resources → WSL Integration**, enable your WSL2 distribution. Check that `docker version` shows a server from your WSL shell.
2. Install the **WSL** and **Dev Containers** extensions in VS Code. From the repository in WSL, run `code .`.
3. Run **Dev Containers: Reopen in Container** from the Command Palette. The first build downloads and compiles the OCaml switch. Subsequent builds can reuse that Docker layer.

## Work and verify

Open a VS Code terminal in the container and run `bash .devcontainer/verify.sh`. The script runs smoke tests in a temporary directory and prints installed package versions.

Run `ocaml hw1.ml` from `/workspace` to load the homework and its `pc.ml` dependency. Both files are available through the workspace mount. The homework loads successfully once its dependencies are available, and `Jelly.jelly` requires an implementation of `nt_number` before it can parse input.

- `petite` opens the Scheme REPL. Run Scheme scripts with `petite --script file.scm`. Petite Chez Scheme 8.4 interprets Scheme and lacks the full Chez compiler's compilation facilities.
- `ocaml` and `utop` open OCaml REPLs. Use `ocamlc` for standalone files and `dune build` for Dune projects. VS Code uses the `course` opam switch for OCaml language support.
- Use `gcc -g` or `g++ -g` for debug builds and `gdb ./program` to debug them. For VS Code's C/C++ debugger, use `cppdbg` with `MIMode` set to `gdb` and `miDebuggerPath` set to `/usr/bin/gdb`.
- Assemble x86-64 ELF objects with `nasm -f elf64 file.asm`. Link with `ld` for standalone entry points or `gcc` when using the C runtime.

For a command-line build and smoke test, run these from the WSL repository root.

```bash
docker build --platform linux/amd64 -t bgu-compiler-dev .devcontainer
docker run --rm --platform linux/amd64 --cap-add SYS_PTRACE \
  --mount "type=bind,source=$PWD,target=/workspace" \
  bgu-compiler-dev bash /workspace/.devcontainer/verify.sh
```

The Dockerfile verifies the official Petite archive against the SHA-256 of the downloaded release and pins the main opam tools. Ubuntu package revisions and transitive opam dependencies can vary across fresh builds.
