use v5.36;

package Work;

# The functions the tests' workers run, by name, as a worker is a new
# perl, which loads this module.

use Time::HiRes qw(sleep);
use Ekorn::Pipeline;
use Ekorn::Pipeline::Context qw(result_number result_original);
use Ekorn::Pipeline::Stop;

our $VERSION = 'v0.0.1';


sub times_ten ($x) { return $x * 10 }

sub same ($x) { return $x }

sub nap ($x) { sleep 0.1; return $x }

sub odd_dropped_even_twice ($x) { return $x % 2 ? () : ($x, $x) }

sub jittery ($x) { sleep rand 0.03; return $x * 10 }

sub slow_first ($x) { sleep($x == 1 ? 0.5 : 0.02); return $x }

sub bad_at_five ($x) { die "bad $x\n" if $x == 5; return $x }

sub stop_at_four ($x) { return $x == 4 ? Stop('last') : $x }

sub exits_at_two ($x) { CORE::exit(3) if $x == 2; return $x }


sub gives_code ($x) {
    return sub { 1 }
}

sub whose ($x) { return "$x from $$" }

sub ending_q ($x) { return [$x, Ekorn::Pipeline::ending() ? 1 : 0] }

# Where its value stands in the run, as the block sees it.
sub where ($x) {
    return [$x, Ekorn::Pipeline::run_context(), result_original(), result_number()];
}


# Logs the value to $log.PID, then naps.
sub logged ($x, $log) {
    open my $fh, '>>', "$log.$$" or die $!;
    say { $fh } $x;
    close $fh;
    sleep 0.05;
    return $x;
}


sub log_init ($log, $greeting) {
    open my $fh, '>>', "$log.$$" or die $!;
    say { $fh } "init $$";
    close $fh;
    return ($greeting, $log);
}


sub greet ($x, $greeting, $log) { return "$greeting $x" }


sub log_done ($greeting, $log) {
    open my $fh, '>>', "$log.$$" or die $!;
    say { $fh } "done $$";
    close $fh;
    return;
}


sub no_database (@) { die "no database\n" }


# A key's lookup, for once_per: logs the key, naps, gives its "geo".
sub geo ($key, $log) {
    open my $fh, '>>', "$log.$$" or die $!;
    say { $fh } $key;
    close $fh;
    sleep 0.2;
    return "geo:$key";
}


sub log_path ($log) { return $log }


# A run of in_workers inside the block: the stage nested in itself.
sub nested ($x) {
    require Ekorn::Pipeline::Workers;
    return [
        Ekorn::Pipeline->new(Ekorn::Pipeline::Workers::in_workers(
            2, 'Work::times_ten',))->($x .. $x + 2)];
}

1;
