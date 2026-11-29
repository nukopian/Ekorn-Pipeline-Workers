# Working on Ekorn-Pipeline-Workers

The shared practice, from its working copy beside this one
([nukopian/claude-practice](https://github.com/nukopian/claude-practice)):

@../claude-practice/PRACTICE.md

## What it is

Stages for Ekorn::Pipeline that run each value in a worker process, for
blocking libraries, such as the DBI, and work for the CPU:
`in_workers($n, 'Module::function')`, giving results in the order the
values came; `in_workers_as_ready`, giving them as they're back; and
`once_per($key, $n, 'Module::function', join => ...)`, running the
function once a key. Each worker is a fresh perl, never a clone, on
every platform, talking to the program on a loopback socket of its
own, so the function, `init` and `done` are ones a new perl can load:
a name, `'Module::function'`, or a code reference to a named sub in a
module, never an anonymous sub (2026-0065's D7, as amended).

## Run from Ekorn-Pipeline's session

Iain made this repository on 2026-11-28 for Ekorn-Pipeline's roadmap
2026-0065, and has Ekorn-Pipeline's session keep control of it, its code
and its distribution, until it can stand alone as a neighbouring project
with its own roadmap. Until then, these differ from the practice:

- **No `ROADMAP.md` or `docs/changes/` here.** The item and its
  decisions are Ekorn-Pipeline's 2026-0065, in its `ROADMAP.md` and its
  record, `docs/changes/2026-0065-mce-worker-stages.md`, beside this
  working copy. A decision about this distribution is settled there, as
  one of that record's, and work follows it.
- **No `TODO.md` here either.** The next steps are the plan in that
  record, with what's done under its "What happened", where Iain
  decided on 2026-11-28 they'd be kept, rather than a second list here
  that could drift from it. Read that record at the start of a session
  that works on this distribution.
- **The prototypes** this grew from are on Ekorn-Pipeline's tag
  `archive/2026-0065-mce-worker-stages`, once the branch
  `experiment/2026-0065-mce-worker-stages`: `fresh-perls/` is this one;
  the MCE pool beside it was tried and dropped, as Windows tears its
  workers down. Its README has what was found.
- **Ekorn-Pipeline's rules apply here** where they're about Perl, tests,
  style and releases: its `CLAUDE.md`'s Perl, Tests, Style and Commits
  sections, and its `docs/MAINTAINING.md`, with this distribution's
  name. Where this file says otherwise, this file wins.

When Iain says it stands alone, it takes a `ROADMAP.md`, records and a
`CLAUDE.md` of its own, and this section goes.

## Perl

- **Perl 5.36 or later;** modules start `use v5.36`.
- **It needs Ekorn::Pipeline v0.5.x and Perl's own modules, and nothing
  else** (2026-0065's D6, as D7 amended it): not MCE. Adding a runtime
  dependency is Iain's decision.
- **Ekorn::Pipeline's range is `>= v0.5.0, < v0.6.0`,** in `cpanfile`,
  for `kept_origin` (Ekorn-Pipeline's 2026-0060). A v0.6.0 of Ekorn is a
  task for this distribution, as it is for DBIx-Squirrel.
- **No clones, ever.** A worker is a fresh perl: `fork` then `exec` on
  Unix, `system 1` on Windows. Code that forks without an `exec`, or
  uses threads, would bring back what failed on Windows (2026-0065's
  D7): a clone tears down its copy of the program as it leaves.
- **Minilla builds the distribution,** as Ekorn-Pipeline's does: the
  README is `README.pod`, `Changes` keeps an "Unreleased" heading, and a
  release does its own git steps, as Ekorn's `docs/MAINTAINING.md` says.
- **Run everything with the library named,** never `perlbrew switch` or
  `use`: `perlbrew exec --with perl-5.36.3@ekorn-pipeline-workers ...`.
  Iain made a library of that name for each Perl Ekorn uses, 5.36.3,
  5.38.5, 5.40.5, 5.42.3 and 5.44.0, each with this `cpanfile`'s
  modules, its develop ones included.

## Tests

- **Test2::V0, never Test::More,** with Test2::Plugin::NoWarnings in
  every file. The functions the tests' workers run are in `t/lib/`.
- **The CI runs on Windows too,** with Strawberry Perl: it's where every
  earlier design failed.
- **A worker is reaped by `waitpid`'s answer,** which the pool keeps in
  `%Ekorn::Pipeline::Workers::REAPED`: `kill 0` can't say on Windows,
  where a pid is soon another process's.
- **DBIx-Squirrel's checks of its rows** run in CI from its commit, on
  SQLite: its rows are this distribution's hardest case.
- **Every promise is tried against the stages it doesn't mention:**
  stages that hold values back, split, stop, die or nest, as
  Ekorn-Pipeline's 2026-0062 asks.

## Style

- **Perl::Tidy and Perl::Critic,** with the same `.perltidyrc` and
  `.perlcriticrc` as Ekorn-Pipeline's, run on Perl 5.44.
- **Every regex takes `x`, and its operator with parentheses.**

## Commits

- Conventional, signed, saying why as well as what; pushed to
  `develop`. `main` moves only at a release, by fast-forward, with a
  signed tag, which Iain agrees first.
- **On CPAN, Iain is `Iain Campbell <cpanic@cpan.org>`,** the only
  address in the distribution; `.mailmap` maps his GitHub noreply
  address to it.
- **Secrets:** betterleaks scans history in CI; a commit is scanned
  before it's pushed, with `betterleaks dir --config .betterleaks.toml
  --redact --exit-code 1` on what it changed. A finding stops the work.
