#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };
use experimental qw( signatures );

use ARGV::OrDATA;
use List::Util qw{ sum };
use POSIX qw{ floor };

sub press($button, $display) {
    $button =~ s/^\[//;
    $button =~ s/\]$//;

    return "$display$1" =~ s/^0//r if $button =~ /^([0-9]+)$/;
    return $display * $1 if $button =~ /^\*([0-9]+)$/;
    return floor($display / $1) if $button =~ m{^/([0-9]+)$};
    return sprintf '%o', $display if 'oct' eq $button;
    return floor($display / 10) if 'bksp' eq $button;
    if ($button =~ m/^([0-9]+)->([0-9]+)$/) {
        my ($search, $replace) = ($1, $2);
        return $display =~ s/$search/$replace/gr;
    }
    die "Unknown button $button."
}

my @buttons = split ' ', <>;
my %agenda = (0 => undef);
for my $press (1 .. 3) {
    my %next;
    for my $display (keys %agenda) {
        for my $button (@buttons) {
            my $result = press($button, $display);
            undef $next{$result};
        }
    }
    %agenda = %next;
}

say sum(keys %agenda);

__DATA__
[9] [*9] [/2] [1->9] [oct] [bksp]

