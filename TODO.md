# Planned work

## Before a first release of Ekorn-Pipeline-Workers

**From:** Ekorn-Pipeline's session, 2026-11-28 (Ekorn-Pipeline
7df64b794d442aea39001ac7913f990fbe4086e5, work uncommitted)
**Waiting on:** nothing

**What:** the distribution is set up from the prototype `fresh-perls/`
on Ekorn-Pipeline's branch `experiment/2026-0065-mce-worker-stages`,
with its decisions in Ekorn-Pipeline's record
`docs/changes/2026-0065-mce-worker-stages.md`. Before a first release:

1. **The CI green on every job,** Windows and DBIx-Squirrel's checks
   included, on `develop`.
2. **The promises tried against the stages they don't mention,** as
   Ekorn-Pipeline's 2026-0062 asks: beside `take_last` and `batch`,
   read every way, as Ekorn-Pipeline-Futures' `t/00-plain.t` does.
3. **Coverage,** with floors in a `scripts/coverage`, as Ekorn's.
4. **`docs/MAINTAINING.md`'s release steps** tried once with `minil
   dist`, and the tarball's files read, before anything goes to CPAN.
5. **Branch protection on `main`,** as Ekorn-Pipeline's: a GitHub
   setting, so Iain's to agree.

**Why:** a first release on CPAN can't be taken back, and the practice
asks for a wash-up before one.

**Files:** `lib/Ekorn/Pipeline/Workers.pm`, `t/`,
`.github/workflows/test.yml`, `docs/MAINTAINING.md`.

**Check it's done:** each step done or moved, with Iain's say where it
names him, and this task removed in the commit that finishes it.
