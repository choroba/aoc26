#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;
use List::Util qw{ product };

my %freq;
while (<>) {
    chomp;
    ++$freq{$_};
}

say product((sort { $freq{$b} <=> $freq{$a} } keys %freq)[0, 1, 2]);

__DATA__
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
