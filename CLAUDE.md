# Pod::Perldoc

The module behind the `perldoc` program. It is dual-life: developed here
and copied into the perl core from CPAN. This file isn't distributed.

`CONTRIBUTING` explains the scope: perldoc chooses a formatter and a
pager, but doesn't control what they do.

## Layout

* `perldoc` is a tiny program that calls `Pod::Perldoc->run`.
* `perldoc.pod` is its user documentation. `Makefile.PL` installs it at
  the top of the library directory.
* `lib/Pod/Perldoc.pm` has nearly everything: switches, searching,
  choosing the formatter and pager, and paging. The distribution's
  `$VERSION` is here.
* `lib/Pod/Perldoc/To*.pm` are the formatters. Most inherit from
  `BaseTo.pm`.
* `lib/Pod/Perldoc/GetOptsOO.pm` reads the switches. A switch `-x` calls
  `opt_x`, or `opt_x_with` if it takes a value.
* `util/perldoc-bug` collects information for bug reports. It isn't
  distributed.
* `corpus/`, `xt/` and `cpan_tester_reports/` (thousands of JSON files)
  aren't distributed either.

## Perl and platforms

* The minimum perl is v5.10, because Pod::Man needs it.
* It has to work on Windows, the BSDs, Solaris, VMS and others. Keep the
  `is_mswin32`, `is_vms` and similar branches.

## Tests

* `perl Makefile.PL`, `make`, `make test`. The tests that run the program
  use `blib/script/perldoc`, so `prove -l` isn't enough for them.
* There is no `t/test_manifest`. `TESTS` in `Makefile.PL` runs `t/*.t`
  and `t/*/*.t`. Add new test files to `MANIFEST`.
* `t/02_url_pod_output.t` uses the network.
* `t/pod.t` needs `RELEASE_TESTING=1`.
* Results can depend on `PAGER`, `MANPAGER`, `PERLDOC_PAGER`, `LESS`,
  `TERM`, the locale, and which of `groff`, `nroff` and `mandoc` are
  installed. Tests should set or clear what they depend on.
* `PERLDOCDEBUG=5 perldoc -D ...` shows what it decides, and can leave
  `podman.out.*.txt` files behind.

## Settled decisions

* Formatter choice is conservative on purpose: man if a roffer passes a
  UTF-8 probe, then term if the terminal and `less` are known to be safe,
  then text. See the comment in `init_formatter_class_list`.
* The roffer switches are in both `Pod::Perldoc` (the probe) and
  `Pod::Perldoc::ToMan`. Change them together.
* `t/01_about_verbose.t` is left out of `MANIFEST`.
* Files use different styles (see `CONTRIBUTING`). Follow the file.
