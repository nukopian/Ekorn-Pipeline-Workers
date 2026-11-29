use v5.36;
use Test2::V0;
use Test2::Plugin::NoWarnings;

# in_workers_any, in_workers_as_ready's old name, is the same sub, while
# DBIx-Squirrel's checks still call it; this test goes with it, before
# v0.1.0 (Ekorn-Pipeline's 2026-0065, D8).

use Ekorn::Pipeline::Workers qw(in_workers_any in_workers_as_ready);

is \&in_workers_any, \&in_workers_as_ready, 'the old name is the same sub';

done_testing;
