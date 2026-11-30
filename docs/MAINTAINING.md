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
- **The how-to and the reference are manuals,** as Ekorn's are: edit
  `docs/HOWTO.md` and `docs/REFERENCE.md`, never the POD, then make
  `lib/Ekorn/Pipeline/Workers/Manual/HowTo.pod` and `Reference.pod`
  from them, and run `xt/`, which runs each recipe, and each of the
  reference's examples, alone, as it stands (2026-0064's D7), with the
  modules they save beside them (2026-0065's D10), checks the manuals
  are current, and the POD's spelling, as Minilla's release test checks
  it:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers scripts/manuals
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers prove -l xt
  ```

  `scripts/manuals`, `xt/manuals.t` and `xt/lib/Examples.pm` are
  Ekorn's, copied; a change to them that suits Ekorn's copies goes to
  those too, and to Futures'. `xt/lib/Programs.pm`, which finds the
  modules a doc saves and runs its programs, and `xt/examples.t` are
  this distribution's own, which Futures copies; a change to either
  goes to its copy too. A PDF of either, for reading, is
  `scripts/readme-pdf.sh docs/HOWTO.md` or `docs/REFERENCE.md`.
- **The recipes need Ekorn::Pipeline::Futures,** which isn't on CPAN
  until its first release, so `cpanfile` doesn't name it yet, and CI
  installs it from its git `develop` (2026-0065's D11). Into a library,
  from its working copy beside this one, leaving no `blib/` there, as
  its `scripts/coverage` refuses to run with one:

  ```sh
  perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers cpanm -n ../Ekorn-Pipeline-Futures
  rm -rf ../Ekorn-Pipeline-Futures/blib ../Ekorn-Pipeline-Futures/Build ../Ekorn-Pipeline-Futures/_build_params
  ```

  Once it's on CPAN, `cpanfile` requires it on develop, and CI's step
  goes.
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
- **`minil build` points the README's CI badge at GitHub's default
  branch,** `main` since 2026-11-30, and `develop` before. If GitHub
  can't be reached it writes `master`: put it back to `branch=main`
  before committing `README.md`.

- **`main` is protected by a ruleset,** not by the classic branch
  protection Ekorn-Pipeline's `main` has, as 2026-0065's D9 says. Its rules
  are the same: signed commits, a linear history, every CI job passing,
  and no force-push or deletion, by admins either. It was made before
  `main` existed, so the first release's push is checked too. To see
  the rules that apply to `main`:

  ```sh
  gh api repos/nukopian/Ekorn-Pipeline-Workers/rules/branches/main --jq '.[] | .type, (.parameters.required_status_checks[]?.context)'
  ```

- **Changing the CI matrix:** `main` requires each CI job by name, so a
  job renamed, added or removed means changing the required checks to
  match; otherwise `main` waits for a check that never reports. DBIx-Squirrel's checks are among
  them; a new `ref` for them changes no job's name, so not the list.
  Once the jobs have passed on `develop`, this makes the checks the
  jobs that ran on `develop`'s tip, keeping the other rules. It's a
  GitHub setting, so Iain runs it, or says Claude may, from this
  directory, then reads the rules again with the command above:

  ```sh
  git fetch -q origin
  id=$(gh api repos/nukopian/Ekorn-Pipeline-Workers/rulesets --jq '.[] | select(.name == "main") | .id')
  gh api "repos/nukopian/Ekorn-Pipeline-Workers/commits/$(git rev-parse origin/develop)/check-runs?per_page=100" | jq '{rules: [{type: "deletion"}, {type: "non_fast_forward"}, {type: "required_signatures"}, {type: "required_linear_history"}, {type: "required_status_checks", parameters: {strict_required_status_checks_policy: false, do_not_enforce_on_create: false, required_status_checks: ([.check_runs[].name] | unique | map({context: ., integration_id: 15368}))}}]}' | gh api --method PUT "repos/nukopian/Ekorn-Pipeline-Workers/rulesets/${id}" --silent --input -
  ```

  `15368` is GitHub Actions, so only a job in this repository's
  workflows can satisfy a check.

When it stands alone, this file takes its own steps.
