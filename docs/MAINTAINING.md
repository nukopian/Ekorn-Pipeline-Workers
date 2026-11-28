# Maintaining Ekorn-Pipeline-Workers

How this distribution is kept, from a commit to a CPAN release. While
it's run from Ekorn-Pipeline's session (`CLAUDE.md`), its steps are
Ekorn-Pipeline's, in that project's `docs/MAINTAINING.md`, with this
distribution's name in place of Ekorn-Pipeline's. What differs:

- **Its decisions** are in Ekorn-Pipeline's record of 2026-0065, not
  here.
- **Its libraries** are `perl-<version>@ekorn-pipeline-workers`, one for
  each Perl Ekorn uses, with this `cpanfile`'s modules, Ekorn::Pipeline
  from CPAN among them. To fill one afresh:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers cpanm -n --installdeps --with-develop .
  ```

- **Its tests** run with `prove`, from this directory. They need nothing
  from CPAN but Ekorn::Pipeline and the test modules:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers prove -l t xt
  ```

  To try a change to Ekorn::Pipeline before it's on CPAN, put its
  working copy first, with `-I../Ekorn-Pipeline/lib`.
- **Coverage** has floors in `scripts/coverage`, below 100% for what
  only the system failing, or Windows, reaches, as the script says. Its
  arguments go to `prove`:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers scripts/coverage
  ```

- **What it costs** is measured by `scripts/benchmark`: the speed-up for
  work that waits, what starting workers costs a run, and a value's
  cost. Run it before and after a change to the pool.
- **DBIx-Squirrel's checks** run in CI from its commit; when its session
  sends a newer one, the workflow's `ref` changes.
- **There are no generated manuals.** `xt/` has the POD's spelling, as
  Minilla's release test checks it.
- **Installed in other libraries:** Iain had the distribution installed
  in the `ekorn-pipeline` and `dbix-squirrel-2` libraries, from this
  working copy, before its first release. Until then, install it there
  again after a change, from a clean, committed working copy, and tell DBIx-Squirrel's session:

  ```sh
  perlbrew exec --with perl-5.36.3@dbix-squirrel-2 cpanm -n --reinstall .
  ```


- **Minilla builds from what git tracks.** `minil build` and `minil
  dist` gather the files `git ls-files` lists, so a new test or module
  isn't in the tarball, nor in `META.json`'s view, until it's committed,
  or at least added: commit, then build, then read the tarball.
- **`minil build` points the README's CI badge at the branch it's run
  on,** `develop` usually. Put it back to `branch=main`, as the
  published README shows the release's, before committing `README.md`.

When it stands alone, this file takes its own steps.
