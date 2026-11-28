requires 'perl', '5.036';
requires 'Carp';
requires 'Exporter';
requires 'IO::Select';
requires 'IO::Socket::INET';
requires 'POSIX';
requires 'Storable';
requires 'Sub::Util';
requires 'Time::HiRes';

# kept_origin and gives, so each result says where it came from
# (Ekorn-Pipeline's 2026-0060). A v0.6.0 may change what stages rely on.
requires 'Ekorn::Pipeline', '>= v0.5.0, < v0.6.0';

on test => sub {
    requires 'Test2::V0';
    requires 'Test2::Plugin::NoWarnings';
    requires 'File::Temp';
    requires 'FindBin';
};

on develop => sub {
    requires 'Minilla';
    requires 'Perl::Critic';
    requires 'Perl::Tidy';
    requires 'Pod::Markdown::Github';
    requires 'Software::License';
};
