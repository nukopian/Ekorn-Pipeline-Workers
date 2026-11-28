# Maintaining Ekorn-Pipeline-Workers

How this distribution is kept, from a commit to a CPAN release. While
it's run from Ekorn-Pipeline's session (`CLAUDE.md`), its steps are
Ekorn-Pipeline's, in that project's `docs/MAINTAINING.md`, with this
distribution's name in place of Ekorn-Pipeline's. What differs:

- **Its decisions** are in Ekorn-Pipeline's record of 2026-0065, not
  here.
- **Its tests** run with `prove`, from this directory, with Ekorn's
  `lib` beside it until Ekorn::Pipeline v0.5.x is installed. They need
  nothing from CPAN but the test modules:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline prove -Ilib -I../Ekorn-Pipeline/lib t
  ```

- **What it costs** is measured by `scripts/benchmark`: the speed-up for
  work that waits, what starting workers costs a run, and a value's
  cost. Run it before and after a change to the pool.
- **DBIx-Squirrel's checks** run in CI from its commit; when its session
  sends a newer one, the workflow's `ref` changes.
- **There are no generated manuals** and no `xt/` yet.

When it stands alone, this file takes its own steps.
