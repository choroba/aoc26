#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;

my %instruction;

while (<>) {
    if (/^([A-Z]+) is at (\d+),(\d+)/) {
        $instruction{$1}{AT} = [$2, $3];

    } elsif (/^([A-Z]+) is ([-+]\d+),([-+]\d+) from ([A-Z]+)/) {
        $instruction{$1}{RELATIVE} = [$4, $2, $3];

    } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
        $instruction{$1}{BETWEEN} = [$2, $3];
    }
}

until (exists $instruction{SHOVEL}{AT}) {
    for my $btwn (grep exists $instruction{$_}{BETWEEN}, keys %instruction) {
        my ($b1, $b2) = @{ $instruction{$btwn}{BETWEEN} };
        next if ! exists $instruction{$b1}{AT}
             || ! exists $instruction{$b2}{AT};

        $instruction{$btwn}{AT} = [
            ($instruction{$b1}{AT}[0] + $instruction{$b2}{AT}[0]) / 2,
            ($instruction{$b1}{AT}[1] + $instruction{$b2}{AT}[1]) / 2];
        delete $instruction{$btwn}{BETWEEN};
    }

    for my $rel (grep exists $instruction{$_}{RELATIVE}, keys %instruction) {
        my ($loc, $dx, $dy) = @{ $instruction{$rel}{RELATIVE} };
        next if ! exists $instruction{$loc}{AT};

        $instruction{$rel}{AT} = [
            $instruction{$loc}{AT}[0] + $dx,
            $instruction{$loc}{AT}[1] + $dy];
        delete $instruction{$rel}{BETWEEN};
    }
}

say join ',', @{ $instruction{SHOVEL}{AT} };

__DATA__
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
