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

    my $result;
    $result = "$display$1" =~ s/^0//r if $button =~ /^([0-9]+)$/;
    $result = $display * $1 if $button =~ /^\*([0-9]+)$/;
    $result = floor($display / $1) if $button =~ m{^/([0-9]+)$};
    $result = sprintf '%o', $display if 'oct' eq $button;
    $result = floor($display / 10) if 'bksp' eq $button;
    if ($button =~ m/^([0-9]+)->([0-9]+)$/) {
        my ($search, $replace) = ($1, $2);
        $result = $display =~ s/$search/$replace/gr;
    }

    return $display if $result > 9999;
    return $result
}

my @buttons = split ' ', <>;
my %agenda = (0 => undef);
my %seen = (0 => undef);
while (keys %agenda) {
    my %next;
    for my $display (keys %agenda) {
        for my $button (@buttons) {
            my $result = press($button, $display);
            undef $next{$result} unless exists $seen{$result};
        }
    }
    %agenda = %next;
    @seen{ keys %agenda } = ();
}

say sum(keys %seen);

__DATA__
[9] [*9] [/2] [1->9] [oct] [bksp]

