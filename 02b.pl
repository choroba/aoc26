#!/usr/bin/perl
use warnings;
use strict;
use experimental qw( signatures );
use feature qw{ say };

use ARGV::OrDATA;

my $pattern = 'roygbv';

sub distance($char0, $char1) {
    my $pos0 = index $pattern, $char0;
    my $pos1 =  index $pattern, $char1, $pos0 + 1;
    if (-1 == $pos1) {
        $pos1 = index $pattern, $char1;
        $pos0 -= length $pattern;
    }
    return $pos1 - $pos0
}

while (my $prog = <>) {
    chomp $prog;
    my %f;
    ++$f{$_} for split //, $prog;
    my $p = join "", grep $f{$_}, split //, $pattern;
    my $distance = 0;
    my ($char0, $char1) = (0, 1);
    while ($char0 ne $char1) {
        $char1 = substr $p, -1, 1, "";
        $char0 = substr($p, 0, 1, $char1) || $char1;
        $distance += ($f{$char0} - 1) * length $pattern;
        $distance += distance($char0, $char1);
    }
    say $distance;
}

__DATA__
rybryb
vrvbvg
groovyyoyo
roygbvroygbvroygbv
