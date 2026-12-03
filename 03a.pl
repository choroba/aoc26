#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;

my @map;
while (<>) {
    chomp;
    push @map, [split //];
}

my $tally = 0;
for my $y (0 .. $#map) {
    for my $x (0 .. $#{ $map[0] }) {
        next unless '#' eq $map[$y][$x];

        for (my $size = 1;
             $y + $size <= $#map && $x + $size <= $#{ $map[0] };
             ++$size
         ) {
            next if $map[ $y + $size ][$x] ne '#'
                 || $map[$y][ $x + $size ] ne '#'
                 || $map[ $y + $size ][ $x + $size ] ne '#';

            ++$tally;
        }
    }
}

say $tally;

__DATA__
#####
#####
#####
#####
#####
