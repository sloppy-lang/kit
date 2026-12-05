# Writing Sloppy

This repository is written in Sloppy, and builds with the sloppy-lang commit that `sloppy.pin` names. `./compiler.sh` puts that commit in `.sloppy/` and builds its compiler there, as `.sloppy/compiler/build/sloppy`, which is what the tests use. Run it once, and again after moving the pin. Moving the pin is done on purpose, with the tests run after.

Run `.sloppy/compiler/build/sloppy reference` first: it's the language on one page, including what's different from what you'd assume. `sloppy doc` lists what's there to use, and `sloppy doc NAME` shows one package or thing, with its signature and comment. Both work offline.

`sloppy check FILE` is the fastest way to find out if something's right. Its errors usually say exactly what to write, so read the `help` line before guessing again. Once it checks, `sloppy lint FILE` reports what's unused, what can't run, and what's most likely not meant.

A dependency on another of these repositories, as `deps` in `sloppy.scoop`, names its checkout beside this one, as `../sloppy-kit`.
