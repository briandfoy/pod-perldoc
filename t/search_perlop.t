use strict;
use warnings;

use Test::More;

use File::Temp qw(tempfile);

use Pod::Perldoc;

# This has the parts of perlop's structure that matter to -f. It's
# indented so that Pod tools don't think it's documentation for this file.
# LEVEL is 2 up to v5.40 and 3 after that.
my $perlop = <<'PERLOP';
	=head1 NAME
	X<operator>

	perlop - Perl operators

	=head2 Shift Operators
	X<<< << >>> X<<< >> >>>

	Shift text

	=head2 Relational Operators

	Less than text
	X<< < >>

	=head2 Equality Operators
	X<equality>

	Equal text
	X<==>

	Spaceship text
	X<< <=> >>

	=head3 Smartmatch Operator

	Smartmatch text

	=head2 Bitwise And
	X<&>

	Bitwise text

	=head2 C Operators Missing From Perl
	X<&>

	=over 8

	=item unary &

	Address-of text

	=back

	=head2 Quote and Quote-like Operators
	X<q> X<m> X<s> X<tr>

	Table of quotes

	=headLEVEL Simple Quote-Like Operators

	=over 4

	=item C<q/I<STRING>/>
	X<q> X<'>

	=item C<'I<STRING>'>

	Single quote text

	=item C<qw/I<STRING>/>
	X<qw>

	Word list text

	=back

	=headLEVEL Regexp Quote-Like Operators
	X<operator, regexp>

	=over 8

	=item C<m/I<PATTERN>/>
	X<m>

	=item C</I<PATTERN>/>

	Match text

	=over

	=item 1

	Nested text

	=back

	After nested text

	=item The empty pattern C<//>

	Empty pattern text

	=item C<s/I<PATTERN>/I<REPLACEMENT>/>
	X<substitute>

	Substitute text

	=back

	=headLEVEL Transliteration Quote-Like Operators

	=over

	=item C<tr/I<SEARCHLIST>/I<REPLACEMENTLIST>/>
	X<tr> X<y>

	=item C<y/I<SEARCHLIST>/I<REPLACEMENTLIST>/>

	Transliterate text

	=back

	=head2 I/O Operators
	X<< <> >>

	Input text

	=cut
PERLOP
$perlop =~ s/^\t//gm;

# thing => the lines it should have, without the blank lines
my %expected = (
	'q' => [
		"=over 8", "=item C<q/I<STRING>/>", "X<q> X<'>", "=item C<'I<STRING>'>",
		"Single quote text", "=back",
		],
	'qw' => [
		"=over 8", "=item C<qw/I<STRING>/>", "X<qw>", "Word list text", "=back",
		],
	'm' => [
		"=over 8", "=item C<m/I<PATTERN>/>", "X<m>", "=item C</I<PATTERN>/>",
		"Match text", "=over", "=item 1", "Nested text", "=back",
		"After nested text", "=item The empty pattern C<//>",
		"Empty pattern text", "=back",
		],
	# before v5.26, only the section had X<s>
	's' => [
		"=over 8", "=item C<s/I<PATTERN>/I<REPLACEMENT>/>", "X<substitute>",
		"Substitute text", "=back",
		],
	'==' => [
		"=head2 Equality Operators", "X<equality>", "Equal text", "X<==>",
		"Spaceship text", "X<< <=> >>",
		],
	'<'  => [
		"=head2 Relational Operators", "Less than text", "X<< < >>",
		],
	'<<' => [
		"=head2 Shift Operators", "X<<< << >>> X<<< >> >>>", "Shift text",
		],
	'<>' => [
		"=head2 I/O Operators", "X<< <> >>", "Input text", "=cut",
		],
	'&' => [
		"=head2 Bitwise And", "X<&>", "Bitwise text",
		"=head2 C Operators Missing From Perl", "X<&>", "=over 8",
		"=item unary &", "Address-of text", "=back",
		],
	'nosuch' => [],
	);
$expected{'tr'} = $expected{'y'} = [
	"=over 8", "=item C<tr/I<SEARCHLIST>/I<REPLACEMENTLIST>/>", "X<tr> X<y>",
	"=item C<y/I<SEARCHLIST>/I<REPLACEMENTLIST>/>", "Transliterate text",
	"=back",
	];

foreach my $level ( 2, 3 ) {
	foreach my $ending ( [ 'LF', "\n" ], [ 'CRLF', "\r\n" ] ) {
		subtest "quote sections are =head$level, $ending->[0] line endings" => sub {
			( my $pod = $perlop ) =~ s/LEVEL/$level/g;
			$pod =~ s/\n/$ending->[1]/g;

			my( $fh, $file ) = tempfile( UNLINK => 1 );
			binmode $fh;
			print $fh $pod;
			close $fh or die "Could not write $file: $!";

			foreach my $thing ( sort keys %expected ) {
				my @found;
				Pod::Perldoc->new( opt_f => $thing )->search_perlop( [ $file ], \@found );
				my @lines = grep { length } split /\R/, join '', @found;
				is_deeply \@lines, $expected{$thing}, "finds the right part for $thing";
				}
			};
		}
	}

done_testing();
