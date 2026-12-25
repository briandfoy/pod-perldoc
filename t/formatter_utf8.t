use strict;
use warnings;

use Test::More;

use File::Temp qw(tempfile);

use Pod::Perldoc;
use Pod::Perldoc::ToMan;

# GitHub #53: text from these formatters should be UTF-8, no matter how
# the Pod represents the character.
my $expected = "Andreas K\xC3\xB6nig";

my %pod = (
	'E<ouml>, no encoding' => "=head1 NAME\n\nAndreas KE<ouml>nig\n\n=cut\n",
	'Latin-1'              => "=encoding iso-8859-1\n\n=head1 NAME\n\nAndreas K\xF6nig\n\n=cut\n",
	'UTF-8'                => "=encoding utf8\n\n=head1 NAME\n\nAndreas K\xC3\xB6nig\n\n=cut\n",
	);

foreach my $name ( qw(ToText ToTerm ToANSI) ) {
	my $class = "Pod::Perldoc::$name";
	subtest $name => sub {
		plan skip_all => "Could not load $class" unless eval "require $class; 1";
		test_formatter( sub { $class->new } );
		};
	}

subtest ToMan => sub {
	my $roffer = Pod::Perldoc->new->_find_nroffer;
	plan skip_all => 'No roffer that can output UTF-8' unless $roffer;
	diag( "Testing ToMan with $roffer" );

	test_formatter( sub {
		my $formatter = Pod::Perldoc::ToMan->new;
		$formatter->__nroffer( $roffer );
		$formatter;
		} );
	};

# The roffer has to be able to read UTF-8 if Pod::Man outputs it
subtest 'Pod::Man switches' => sub {
	{
	package Local::ToMan;
	our @ISA = qw(Pod::Perldoc::ToMan);
	our $groff_has_utf8;
	no warnings 'once';
	sub _have_groff_with_utf8 { $_[0]->_is_groff && $groff_has_utf8 }
	}

	my @tests = (
		# roffer    groff with UTF-8   pass utf8
		[ 'mandoc', 0,                 1 ],
		[ 'groff',  1,                 1 ],
		[ 'groff',  0,                 0 ],
		[ 'nroff',  0,                 0 ],
		);

	foreach my $test ( @tests ) {
		my( $roffer, $has_utf8, $pass_utf8 ) = @$test;
		local $Local::ToMan::groff_has_utf8 = $has_utf8;

		my $formatter = Local::ToMan->new;
		$formatter->__nroffer( $roffer );
		my %switches = $formatter->_get_podman_switches;
		is( $switches{utf8} ? 1 : 0, $pass_utf8,
			"utf8 is $pass_utf8 for $roffer (groff with UTF-8: $has_utf8)" );
		}
	};

done_testing();

sub test_formatter {
	my( $new ) = @_;

	foreach my $label ( sort keys %pod ) {
		my( $in_fh, $in_file ) = tempfile( UNLINK => 1 );
		binmode $in_fh;
		print { $in_fh } $pod{$label};
		close $in_fh;

		my( $out_fh, $out_file ) = tempfile( UNLINK => 1 );
		$new->()->parse_from_file( $in_file, $out_fh );
		close $out_fh;

		open my $fh, '<', $out_file or die "Could not open $out_file: $!";
		binmode $fh;
		my $output = do { local $/; <$fh> };
		close $fh;

		ok( index( $output, $expected ) >= 0, "$label is UTF-8" )
			or diag( 'Got ' . join ' ', map { sprintf '%02X', ord } split //, $output );
		}
	}
