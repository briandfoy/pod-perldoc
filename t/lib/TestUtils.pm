package TestUtils;
use strict;
use warnings;

use Data::Dumper;
use Exporter qw(import);
use File::Spec::Functions qw(catfile);
use File::Temp;
use IPC::Open3;

our @EXPORT = qw(
	dumper
	perldoc_path
	run_perldoc
	);

use Data::Dumper;
sub dumper { Data::Dumper->new([@_])->Indent(1)->Sortkeys(1)->Terse(1)->Useqq(1)->Dump }

sub perldoc_path {
	catfile( qw(blib script perldoc) );
	}

sub run_perldoc {
	my( @args ) = @_;

	# Debugging messages would be mixed in with the output
	local $ENV{PERLDOCDEBUG} = 0;

	# With two pipes, we could wait for perldoc to finish one while it waits
	# for us to read the other. On Windows, a pipe can hold as little as 512
	# bytes, so give one of them a file.
	my $child_err = File::Temp->new;

	my( $stdout, $stderr );
	my( $child_in, $child_out );
	my $pid = eval{
		open3(
			$child_in, $child_out, '>&' . fileno($child_err),
			$^X, perldoc_path(), @args
			);
		};
	my $at = $@;
	my $success = length($at) == 0;

	return { success => !!0 } unless $pid;

	my $output = do { local $/; <$child_out> };
	waitpid $pid, 0;

	seek $child_err, 0, 0;
	my $error  = do { local $/; <$child_err> };

	my %hash = (
		output  => $output,
		error   => $error,
		exit    => $? >> 8,
		success => $success,
		pid     => $pid,
		args    => [ @args ],
		perldoc => perldoc_path(),
		perl    => $^X,
		at      => $at,
		);

	return \%hash;
	}

__PACKAGE__
