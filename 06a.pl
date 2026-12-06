#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;

my %g;
while (<>) {
    chomp;
    my ($vertex, @vertices) = split /[-,]/;
    @{ $g{$vertex} }{@vertices} = ();
    undef $g{$_}{$vertex} for @vertices;
}

while (1 < keys %g) {
    my @corners = grep 2 == keys %{ $g{$_} }, keys %g;
    my @edge = grep 3 == keys %{ $g{$_} }, keys %g;
    for my $d (@edge, @corners) {
        my @n = keys %{ $g{$d} };
        delete $g{$_}{$d} for @n;
        delete $g{$d};
    }
}
say keys %g;

__DATA__
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
