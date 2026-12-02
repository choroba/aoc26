#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;

my $pattern = 'roygbv';

while (my $prog = <>) {
    chomp $prog;
    my $distance = 0;
    my $pos_prev = 0;
    for my $char (split //, $prog) {
        my $pos = index $pattern, $char, $pos_prev + 1;
        if (-1 == $pos) {
            $pos = index $pattern, $char;
            $pos_prev -= length $pattern;
        }
        $distance += $pos - $pos_prev;
        $pos_prev = $pos;
    }
    say $distance;
}

__DATA__
obbvb
roygbv
vbgyor
vvvvvv
