#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use List::Util qw{ shuffle };

#srand 2;

my $SIZE = 47;

my $sx = int rand $SIZE - 29;
my $sy = int rand $SIZE - 27;

my @name;
$name[ 18 + $sy ][ $sx ] = 1;
$name[$sy][ 29 + $sx ] = 2;
$name[ $sy + 27 ][ $sx + 5 ] = 3;

my @ids = shuffle(4 .. $SIZE * $SIZE);
for my $y (0 .. $SIZE - 1) {
    for my $x (0 .. $SIZE -1) {
        $name[$y][$x] = shift @ids unless $name[$y][$x];
        warn "2026: ", $y + 29 - $sy, ',', $x + 30 - $sx, "\n"
            if $name[$y][$x] == 2026;
    }
}

for my $y (0 .. $SIZE - 1) {
    for my $x (0 .. $SIZE -1) {
        my @neighbours;
        push @neighbours, $name[ $y + 1 ][$x] if $y < $SIZE - 1;
        push @neighbours, $name[$y][ $x + 1 ] if $x < $SIZE - 1;
        say "$name[$y][$x]-", join ',', @neighbours if @neighbours;
    }
}


for my $y (0 .. $SIZE - 1) {
    for my $x (0 .. $SIZE -1) {
        print STDERR "\e[1;31m" if $name[$y][$x] =~ /^(?:[123]|2026)$/;
        printf STDERR "[%4d]\e[0m", $name[$y][$x];
    }
    print STDERR "\n";
}

warn "SY[$sy] SX[$sx]";
warn "C $name[ $SIZE / 2 ][ $SIZE / 2 ] ",
    int($SIZE / 2) + 29 - $sy, ',', int($SIZE / 2) + 30 - $sx;

