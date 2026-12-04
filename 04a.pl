#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use ARGV::OrDATA;
use List::Util qw{ uniq };
use POSIX qw{ ceil };

my $cost = 0;

BARCODE:
while (my $barcode = <>) {
    chomp $barcode;
    my $regex = $barcode =~ s/\?/./gr;
    my @colours = uniq($barcode =~ /\w/g);
    @colours = ('r') unless @colours;

    my $length = 1;
    my %agenda = ("" => undef);
    my %next;
    while (1) {
        my $char = substr $barcode, $length - 1, 1;
        for my $instructions (keys %agenda) {
            if ('?' eq $char) {
                for my $colour (@colours) {
                    my $instr = $instructions . $colour;
                    my $times = ceil(length($barcode) / length $instr);
                    my $printed = $instr x $times;
                    if ($printed =~ /^$regex/) {
                        $cost += $length;
                        next BARCODE
                    }
                    undef $next{$instr};
                }
            } else {
                $instructions .= $char;
                my $times = ceil(length($barcode) / length $instructions);
                my $printed = $instructions x $times;
                if ($printed =~ /^$regex/) {
                    $cost += $length;
                    next BARCODE
                }
                undef $next{$instructions};
            }
        }
    } continue {
        ++$length;
        %agenda = %next;
        %next = ();
    }
}

say $cost;

__DATA__
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
