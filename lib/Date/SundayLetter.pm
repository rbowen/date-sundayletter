package Date::SundayLetter;
use strict;
use warnings;
use Carp;

require Exporter;
our @ISA       = qw(Exporter);
our @EXPORT    = qw( sundayletter letter );
our @EXPORT_OK = qw( parameter );
our $VERSION = '1.14';

# Documentation {{{

=head1 NAME

Date::SundayLetter - Calculates the Sunday Letters for a given year

=head1 SYNOPSIS

  use Date::SundayLetter;
  $letter = sundayletter( 1996 );

  - or just - 

  $letter = letter( 1996 );

=head1 DESCRIPTION

Sunday Letters are an important concept from calendrics. Stated very
simply, the sunday letter represents how many days after January 1 the
first Sunday of the year is. Knowing the makes it easy to calculate
the day of the week of a given day, when Easter falls, and a variety
of other things.

There is a full treatment of Sunday Latters in The Oxford Companion to
the Year (Blackburn, Holford-Strevens).

For example, the following table shows the Sunday Letters, given the
day of the week of January 1:

 1 January      First Sunday    Sunday Letter
 Sunday         1 January       A
 Monday         7 January       G
 Tuesday        6 January       F
 Wednesday      5 January       E
 Thursday       4 January       D
 Friday         3 January       C
 Saturday       2 January       B

In leap years, you have two Sunday Letters. After leap day, you have a
Sunday Letter calculated with the usual formulae. Before leap day, the
Sunday Letter is one place ahead of that (with A being considered one
letter after G).

Given the Sunday Letter and the Golden Number (see
Date::GoldenNumber), you can immediately look up the dates for Easter
(Gregorian or Julian) in a simple table. That is, if you happen to
have said table. I'll try to put this table on my web site, but I need
to ask the authors of The Oxford Companion first.

=head1 SUPPORT

For support, email me directly (drbacchus@drbacchus.com) or subscribe
to datetime@perl.org (see http://lists.perl.org/ for subscription
information) and ask there.

=head1 AUTHOR

	Rich Bowen
	CPAN ID: RBOW
	rbowen@rcbowen.com
	http://www.rcbowen.com

=head1 LICENSE

Copyright 2001-2026 Rich Bowen.

Licensed under the Apache License, Version 2.0 (the "License"); you may
not use this file except in compliance with the License. You may obtain a
copy of the License in the F<LICENSE> file, or at
L<https://www.apache.org/licenses/LICENSE-2.0>.

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

=head1 SEE ALSO

 perl(1).
 Date::ICal
 Reefknot (http://reefknot.org/)
 Date::Easter
 Date::Passover
 Date::Leapyear

=cut

# }}}

# sub sundayletter {{{

sub sundayletter { return _letters( _year( 'sundayletter', @_ ) ) }
sub letter       { return _letters( _year( 'letter',       @_ ) ) }

# The name the code used to have. sundayletter() is the documented name;
# this one stays so old code keeps working.
sub sundayletters { return _letters( _year( 'sundayletters', @_ ) ) }

sub _letters {
    my $year = shift;

    my @letters = qw(A G F E D C B);

    my $p = parameter($year);

    my $q = _floor_div( $year, 4 ); # divide by 4, discard remainder
    my $t = $year + $q + $p; # Add quotient to year, and add
                             # the parameter.
    my $d = $t % 7; # Remainder when divided by 7 gives the
                    # displacement from January 1 to the first Sunday
                    # of the year.

    my $letter;
    if ( _isleap($year) ) {
        $letter = $letters[$d-1] . $letters[$d] ;
    } else {
        $letter = $letters[$d];
    }

    return $letter;
} #}}}

# sub parameter {{{

sub parameter {
# The "parameter" is a magic number that tracks how far the Gregorian
# calendar is from the Julian calendar. It has roughly to do with the
# fact that the Gregorian calendar observes leap year on the 4-century
# mark, and the Julian calendar does not.
    my $year = _year( 'parameter', @_ );

    my $S = _floor_div( $year, 100 );
    my $P = ( _floor_div( $S, 4 ) - $S ) % 7;

    return $P;
} # }}}

# One whole-number year, or croak from the caller's line.
sub _year {
    my $name = shift;
    croak "$name() takes one year" if @_ > 1;
    my $year = shift;
    croak "Year must be an integer, not " . _show($year)
        unless defined $year && !ref $year && $year =~ /\A-?\d+\z/;
    return $year;
}

sub _show {
    my $value = shift;
    return 'undef'       unless defined $value;
    return 'a reference' if ref $value;
    return "'$value'";
}

# Gregorian leap year rule.
sub _isleap {
    my $y = shift;
    return ( $y % 4 == 0 && $y % 100 != 0 ) || $y % 400 == 0;
}

# Division that rounds down, so years before 1 AD work. Perl's int()
# rounds toward zero.
sub _floor_div {
    my ( $a, $b ) = @_;
    my $q = int( $a / $b );
    $q-- if $q * $b > $a;
    return $q;
}

1;


