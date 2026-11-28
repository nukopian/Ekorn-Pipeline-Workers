[![Actions Status](https://github.com/nukopian/Ekorn-Pipeline-Workers/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/nukopian/Ekorn-Pipeline-Workers/actions?workflow=test)
# Ekorn-Pipeline-Workers

Stages for [Ekorn::Pipeline](https://metacpan.org/pod/Ekorn%3A%3APipeline) that run each value in a worker process:
blocking work, beside the call, in parallel, on Unix and Windows alike.

A function that takes stages from its caller, as [Ekorn::Pipeline](https://metacpan.org/pod/Ekorn%3A%3APipeline)'s
do, runs each value it hands out through them, one at a time. When what
a caller wants done with each value blocks, a query through the DBI, a
call to a library that waits, or work for the CPU, one at a time is
slow. `in_workers` runs it in a pool of workers, with nothing of the
function changed:

```perl
# In My/Thumbs.pm, which each worker loads:
package My::Thumbs;
use v5.36;
sub make ($path) { ...; return "$path.thumb.png" }

# In the program:
use Ekorn::Pipeline;
use Ekorn::Pipeline::Workers qw(in_workers);

my @thumbs = Ekorn::Pipeline->new(in_workers(8, 'My::Thumbs::make'))->(@paths);
```

## What it does

- **Fresh perls, never clones.** Each worker is a new perl, on a
socket of its own, so it inherits nothing the program holds, a
database handle included, and works the same on Windows as on Unix.
- **Named functions.** As a worker is a new perl, what it runs is
named, `'Module::function'`, never a closure. `init` sets a worker
up once, given `init_args`, such as a DSN to connect from; `done`
tears it down.
- **In order, or as they're back.** `in_workers` passes results
on in the order the values came; `in_workers_any` as each is back;
`once_per` runs the function once a key, and joins each value with
its key's results.
- **Where each result came from.** The stages after it see each
result's own original, as Ekorn::Pipeline v0.5.0 lets a stage that
holds values back say.
- **Failures and stops in their turn.** A worker that dies is an
error naming the value it had; a stop after it ends the workers.

## What it isn't for

Starting a perl isn't free: tens of milliseconds a worker on Unix, and
more on Windows. So these stages pay for work of milliseconds a value
over many values, not for short runs. For I/O that a library can do
asynchronously, pages, REST calls and asynchronous drivers, see
Ekorn-Pipeline-Futures, which keeps many in flight in one process.

## Documentation

[Ekorn::Pipeline::Workers](https://metacpan.org/pod/Ekorn%3A%3APipeline%3A%3AWorkers) has the rest: the options, when workers
start and end, what happens on a failure or a stop, and the
diagnostics.

## Installing

```
cpanm Ekorn::Pipeline::Workers
```

It needs Perl 5.36 or later and [Ekorn::Pipeline](https://metacpan.org/pod/Ekorn%3A%3APipeline) v0.5.x, and nothing
else beyond Perl's own modules.

## Licence

Copyright (c) 2026 by Iain Campbell. This is free software; you can
redistribute it and/or modify it under the same terms as the Perl 5
programming language system itself.

## Acknowledgements

Designed and created by Iain Campbell, in collaboration with Claude,
Anthropic's AI model. Claude prototyped the stages on forks, MCE and
fresh perls, wrote the modules, their tests and their documentation,
and tried them on Windows.
DBIx-Squirrel's session checked its rows through the MCE and
fresh-perl prototypes, on
SQLite, PostgreSQL and MySQL, and its checks run in this distribution's
CI.
