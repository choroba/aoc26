#!/usr/bin/perl
use warnings;
use strict;
use experimental qw( signatures );
use feature qw{ say };

{   package Lights;
    use Clone qw{ clone };

    sub new($class, $io) {
        my %g;
        while (<$io>) {
            chomp;
            my ($vertex, @vertices) = split /[-,]/;
            @{ $g{$vertex} }{@vertices} = ();
            undef $g{$_}{$vertex} for @vertices;
        }
        bless {GRAPH => \%g}, $class
    }

    sub centre($self) {
        $self->{CENTRE} //= do {
            my $c = clone($self->{GRAPH});
            my $layer = 0;
            while (1 < keys %$c) {
                my @corners = grep 2 == keys %{ $c->{$_} }, keys %$c;
                my @edge = grep 3 == keys %{ $c->{$_} }, keys %$c;
                $self->{TYPE}{$_} = "c$layer" for @corners;
                $self->{TYPE}{$_} = "e$layer" for @edge;
                for my $d (@edge, @corners) {
                    my @n = keys %{ $c->{$d} };
                    delete $c->{$_}{$d} for @n;
                    delete $c->{$d};
                }
                ++$layer;
            }
            $self->{LAYER} = $layer;
            my $centre = (keys %$c)[0];
            $self->{TYPE}{$centre} = 'C';
            return $centre
        }
    }

    sub distance($self, @nodes) {
        @nodes = sort { $a <=> $b } @nodes;
        return $self->{DISTANCE}{ $nodes[0] }{ $nodes[1] }
            if exists $self->{DISTANCE}{ $nodes[0] }{ $nodes[1] };

        my %agenda = ($nodes[0] => 0);
        while (! exists $self->{DISTANCE}{ $nodes[0] }{ $nodes[1] }) {
            my %next;
            for my $n (keys %agenda) {
                my @s = sort { $a <=> $b } $nodes[0], $n;
                $self->{DISTANCE}{ $s[0] }{ $s[1] } = $agenda{$n};
                for my $neighbour (keys %{ $self->{GRAPH}{$n} }) {
                    if (exists $self->{DISTANCE}{ $nodes[0] }{$neighbour}) {
                        $next{$neighbour}
                            = $self->{DISTANCE}{ $nodes[0] }{$neighbour};
                        next
                    }
                    if (exists $self->{DISTANCE}{$neighbour}{ $nodes[0] }) {
                        $next{$neighbour}
                            = $self->{DISTANCE}{$neighbour}{ $nodes[0] };
                        next
                    }
                    $next{$neighbour} = 1 + $self->{DISTANCE}{ $s[0] }{ $s[1] };
                }
            }
            %agenda = %next;
        }
        return $self->{DISTANCE}{ $nodes[0] }{ $nodes[1] }
    }

    sub place($self, $new, $coord, $centre, @known) {
        my %candidate;

        my ($dt) = $self->{TYPE}{$new} =~ /(\d+)/;
        $dt = $self->{LAYER} - $dt;
        for my $n ($centre, @known) {
            my $d = $self->distance($n, $new);
            for my $s (0 .. $d) {
                for my $c (
                    [$coord->{$n}[0] + $s, $coord->{$n}[1] + $d - $s],
                    [$coord->{$n}[0] + $s, $coord->{$n}[1] - $d + $s],
                    [$coord->{$n}[0] - $s, $coord->{$n}[1] + $d - $s],
                    [$coord->{$n}[0] - $s, $coord->{$n}[1] - $d + $s]
                ) {
                    next if $n == $centre
                            && abs($c->[0] - $coord->{$centre}[0]) != $dt
                            && abs($c->[1] - $coord->{$centre}[1]) != $dt;

                    undef $candidate{join ',', @$c}{$n};
                }
            }
        }

        my @four = grep 1 + @known == keys %{ $candidate{$_} }, keys %candidate;
        return @four
    }
}

my $g = 'Lights'->new(*ARGV);
my $centre = $g->centre;

$g->distance($_, 2026) for 1, 2, 3, $centre;

my %coord;
$coord{1} = [47, 30];
$coord{2} = [29, 59];
$coord{3} = [56, 35];

my %candidate;
for my $n (1, 2, 3) {
    my $type = $g->{TYPE}{$n};
    my ($diff) = $type =~ /(\d+)/;
    $diff = $g->{LAYER} - $diff;
    my $d = $g->distance($n, $centre);
    for my $s (0 .. $d) {
        for my $coord ([$coord{$n}[0] + $s, $coord{$n}[1] + $d - $s],
                       [$coord{$n}[0] + $s, $coord{$n}[1] - $d + $s],
                       [$coord{$n}[0] - $s, $coord{$n}[1] + $d - $s],
                       [$coord{$n}[0] - $s, $coord{$n}[1] - $d + $s]

        ) {
            undef $candidate{join ',', @$coord}{$n}
                if $coord->[0] == $coord{$n}[0] + $diff
                || $coord->[0] == $coord{$n}[0] - $diff
                || $coord->[1] == $coord{$n}[1] + $diff
                || $coord->[1] == $coord{$n}[1] - $diff;
        }
    }
}

my @three = grep 3 == keys %{ $candidate{$_} }, keys %candidate;
die "@three" unless 1 == @three;
$coord{$centre} = [split /,/, $three[0]];

my @found = $g->place(2026, \%coord, $centre, 1, 2, 3);

if (1 != @found) {
    for my $n (sort keys %{ $g->{GRAPH} }) {
        my @f = $g->place($n, \%coord, $centre, 1, 2, 3);
        if (1 == @f) {
            $coord{$n} = [split /,/, $f[0]];
            @found = $g->place(2026, \%coord, $centre, 1, 2, 3, $n);
            last if 1 == @found;
        }
    }
}

say "@found";
