#!/usr/bin/perl
use warnings;
use strict;
use feature qw{ say };

use IPC::Open2;

my $input;
my %declared;
my @rel;
my @betw;
while (<>) {
    if (/^([A-Z]+) is at (\d+),(\d+)/) {
        my ($var, $x, $y) = ($1, $2, $3);
        $input .= join "\n", "(declare-const ${var}0 Real)",
                             "(declare-const ${var}1 Real)",
                             "(assert (= ${var}0 $x))",
                             "(assert (= ${var}1 $y))\n";
        undef $declared{$var};

    } elsif (/^([A-Z]+) is ([-+]\d+),([-+]\d+) from ([A-Z]+)/) {
        push @rel, [$1, $4, $2, $3];

    } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
        push @betw, [$1, $2, $3];
    }
}

for my $rel (@rel) {
    my ($n1, $n2, $x, $y) = @$rel;
    s/^[+]// for $x, $y;
    $input .= "(declare-const ${n1}0 Real)\n(declare-const ${n1}1 Real)\n"
        unless exists $declared{$n1};
    $input .= "(declare-const ${n2}0 Real)\n(declare-const ${n2}1 Real)\n"
        unless exists $declared{$n2};
    $input .= "(assert (= (+ ${n2}0 $x) ${n1}0))\n";
    $input .= "(assert (= (+ ${n2}1 $y) ${n1}1))\n";
    @declared{$n1, $n2} = ();
}

for my $betw (@betw) {
    my ($m, $b1, $b2) = @$betw;
    for ($m, $b1, $b2) {
        $input .= "(declare-const ${_}0 Real)\n(declare-const ${_}1 Real)\n"
            unless exists $declared{$_};
        undef $declared{$_};
    }
    $input .= "(assert (= (- ${m}0 ${b1}0) (- ${b2}0 ${m}0)))\n";
    $input .= "(assert (= (- ${m}1 ${b1}1) (- ${b2}1 ${m}1)))\n";
}

$input .= "(check-sat)\n(get-value (X0))\n(get-value (X1))\n";

my $z3 = open2(my $out, my $in, qw{ z3 -in -smt2 }) or die $!;
print {$in} $input;
close $in or die $!;
<$out> eq "sat\n" or die;
my ($x0) = <$out> =~ /(\d+)\./;
my ($x1) = <$out> =~ /(\d+)\./;
say "$x0,$x1";
waitpid($z3, 0);

