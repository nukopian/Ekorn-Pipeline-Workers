# Ekorn::Pipeline::Workers user guide

<!-- stopwords: roadmap Ekorn macOS -->

Ekorn::Pipeline::Workers gives you three stages: `in_workers`,
`in_workers_as_ready` and `once_per`. Each one lets a pipeline hand its
values to several *workers*, which do the work side by side, instead
of one value after another.

A worker is a separate perl, started for you. You write the work for
one value as a function, in a module of your own. Each worker loads
that module, and runs the function for each value it's sent. The stage
passes the results on to the rest of the pipeline, like any other
stage.

The rest of your program doesn't change. It still runs one line after
another. Only the workers work side by side.

This guide is a set of recipes. Each one solves a single problem, and
each one is complete: a program, and the module it uses. Save them
where the recipe says, run the program, and it prints what the guide
says it prints. Every recipe is tested that way, on Linux, macOS and
Windows.

## Is this the guide you need?

Ekorn::Pipeline has two distributions for doing many things at once.
Which one fits depends on what each value's work waits for:

- **Waiting on the network,** with a library that can wait without
  stopping the program, such as Mojo::UserAgent or IO::Async: use
  Ekorn::Pipeline::Futures, and its own guide,
  [Ekorn::Pipeline::Futures::Manual::HowTo](https://metacpan.org/pod/Ekorn::Pipeline::Futures::Manual::HowTo).
  One process waits on many requests at once, and your code needn't be
  in a module.
- **Waiting on something that stops the program while it waits,** such
  as a database query through the DBI, or a module with only an
  ordinary, blocking interface; or **keeping the CPU busy,** such as
  compressing files or crunching numbers: use this one. Each value's
  work runs in a worker of its own.
- **Neither,** because each value's work takes microseconds: use an
  ordinary stage. Starting workers takes milliseconds, so they only pay
  for work that takes longer.

## 1. First steps

These recipes show what the stages do, with `sleep` standing in for
slow work, so that every one runs anywhere, with nothing to set up. A
function that sleeps for a second behaves like a query that takes a
second.

- [Run three slow jobs at once](#run-three-slow-jobs-at-once)

### Run three slow jobs at once

**The problem**

You have a list of names. Looking each one up takes a second, and the
library that does it makes your program wait. One after another, three
names take three seconds. You'd like them to take one.

**You'll need**

Ekorn::Pipeline::Workers. Install it from CPAN:

```sh
cpanm Ekorn::Pipeline::Workers
```

**The program**

Make a folder for the recipe. In it, make a folder `lib`, and in that a
folder `My`. Save this module as `lib/My/Slow.pm`:

<!-- file: lib/My/Slow.pm -->
```perl
package My::Slow;
use v5.36;

# This stands in for a slow look-up, such as a database query.
# It waits for one second, then gives its answer.
sub look_up ($name) {
    sleep 1;
    return "found $name";
}

1;
```

Then save this program as `look-up.pl`, in the recipe's folder, beside
`lib`, and run it with `perl look-up.pl`:

```perl
use v5.36;
use FindBin;
use lib "$FindBin::Bin/lib";
use Time::HiRes qw(time);
use Ekorn::Pipeline;
use Ekorn::Pipeline::Workers qw(in_workers);

my $pipeline = Ekorn::Pipeline->new(
    in_workers(3, 'My::Slow::look_up'),
);

my $started = time;
say for $pipeline->(qw(Abba Blur Cream));
# found Abba
# found Blur
# found Cream
printf "took %.0f s\n", time - $started;    # took 1 s
```

**How it works**

`My::Slow` is an ordinary module, with one function, `look_up`, the
work for one name. It's in a module, not in the program, because each
worker is a new perl: it can load a module, but it can't see anything
inside your program.

`use FindBin` and `use lib "$FindBin::Bin/lib"` tell perl to look for
modules in the `lib` folder beside the program, wherever you run it
from. The workers look in the same places as the program, so they find
`My::Slow` too.

`use Ekorn::Pipeline::Workers qw(in_workers)` imports the stage. All
three stages are imported by default, so `qw(in_workers)` isn't
needed, but this guide names what each program uses, so you can see
where every name comes from.

`in_workers(3, 'My::Slow::look_up')` is the stage. The 3 says how many
workers to start. `'My::Slow::look_up'` names the function, with its
module, as a string. The program loads `My::Slow` as the stage is made,
to check the function is there.

When the first name reaches the stage, it starts three workers. It
sends each a name, and each runs `look_up` on its own, at the same time
as the others. So the three seconds of sleeping happen together, and
the run takes about one second, not three.

The results come out in the order the names went in, whichever worker
finished first. When the run is over, the workers leave.

Here `sleep` is fine. In a worker, waiting holds up only that worker,
never the others or the program.

**What can go wrong**

Leave out the `use lib` line, and perl can't find `My::Slow`. The stage
says so as it's made, with perl's own reason:

```perl
use v5.36;
use Ekorn::Pipeline::Workers qw(in_workers);

# A mistake: no use lib, so perl doesn't look in lib for My::Slow.
eval { in_workers(3, 'My::Slow::look_up') };
print $@;    # Expected the function's module, My::Slow, to load: Can't locate My/Slow.pm in @INC ...
```

The fix is the two lines at the top of the program, `use FindBin` and
`use lib "$FindBin::Bin/lib"`. If your module is installed, as one from
CPAN is, you don't need them.

**Where next**

Chapter 2 measures the time it saves.
