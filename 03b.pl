#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;
use List::Util qw{ max };

my @map;
while (<>) {
    chomp;
    push @map, [split //];
}

my %square;
for my $y (0 .. $#map) {
    for my $x (0 .. $#{ $map[0] }) {
        next unless '#' eq $map[$y][$x];

        my $y1 = $y;
        my $x1 = $x;
      SQUARE:
        while (1) {
            $x1 = 0, ++$y1 if ++$x1 > $#{ $map[0] };
            last SQUARE if $y1 > $#map;

            next unless '#' eq $map[$y1][$x1];

            my $s0 = $y1 - $y;
            my $s1 = $x1 - $x;

            my @points = ($s1 > 0)
                ? ([$y + $s1, $x - $s0], [$y + $s0 + $s1, $x - $s0 + $s1])
                : ([$y - $s1, $x + $s0], [$y + $s0 - $s1, $x + $s0 + $s1]);
            next if $s0 == $s1;  # Diamond already counted.

            for my $yx (@points) {
                next SQUARE if $yx->[0] < 0 || $yx->[1] < 0
                            || $yx->[0] > $#map || $yx->[1] > $#{ $map[0] }
                            || '#' ne $map[ $yx->[0] ][ $yx->[1] ];
            }
            undef $square{ join ':', sort map "@$_",
                           [$y, $x], [$y1, $x1], @points };
        }
    }
}

if ($ENV{SHOW}) {
    for my $sq (sort keys %square) {
        say "\n$sq";
        my %p;
        @p{split /:/, $sq} = ();
        for my $y (0 .. $#map) {
            for my $x (0 .. $#{ $map[0] }) {
                print exists $p{"$y $x"} ? "\e[31;1mO\e[m" : $map[$y][$x];
            }
            print "\n";
        }
    }
}

say scalar keys %square;

__DATA__
#######
#######
#######
#######
#######
#######
#######
