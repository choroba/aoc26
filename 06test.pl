#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

open my $out, '-|', 'bash -c "(06gen.pl | 06b.pl) 2>&1"' or die $!;
my $expected = <$out>;
chomp $expected;
$expected =~ s/^\d+: //;

my $last;
while (<$out>) {
    $last = $_;
}
chomp $last;
die "$last != $expected" unless $last eq $expected;
say 'ok';
