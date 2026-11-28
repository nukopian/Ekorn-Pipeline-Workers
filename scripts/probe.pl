use v5.36;

# The speed-up for work that waits, what the stage costs a value, and
# what starting new perls costs a run.

use FindBin qw($Bin);
use lib "$Bin/../t/lib";
use Time::HiRes qw(time);
use Ekorn::Pipeline;
use Ekorn::Pipeline::Workers qw(in_workers);

say '32 jobs of 100 ms, starting included:';
for my $n (1, 2, 4, 8, 16) {
    my $start = time;
    Ekorn::Pipeline->new(in_workers($n, 'Work::nap'))->(1 .. 32);
    printf "  %2d workers: %.2f s\n", $n, time - $start;
}

my $start = time;
Ekorn::Pipeline->new(in_workers(4, 'Work::same'))->(1);
my $one = time - $start;
printf "\na run of one value, starting and ending 4 workers: %.0f ms\n",
    1e3 * $one;
my @values = 1 .. 20_000;
$start = time;
Ekorn::Pipeline->new(in_workers(4, 'Work::same'))->(@values);
my $took = time - $start - $one;
printf
    "the stage, a block doing nothing, 4 workers: %.1f us a value, starting aside\n",
    1e6 * $took / @values;
