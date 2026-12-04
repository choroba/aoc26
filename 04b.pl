#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;

my $barcode = "";
while (my $line = <>) {
    chomp $line;
    $barcode .= $line;
}

LENGTH:
for my $length (1 .. length $barcode) {
    my @parts = $barcode =~ /.{1,$length}/g;
    my $pattern = '?' x length $parts[0];
    for my $part (@parts) {
        for my $pos (1 .. length $part) {
            my $char = substr $part, --$pos, 1;
            next if '?' eq $char;

            my $exp = substr $pattern, $pos, 1;
            next LENGTH if '?' ne $exp && $char ne $exp;

            substr $pattern, $pos, 1, $char if '?' eq $exp;
        }
    }
    say $length;
    last LENGTH
}

__DATA__
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
