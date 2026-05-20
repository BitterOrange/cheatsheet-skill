#!/usr/bin/perl
# Measure how full a rendered page is, to judge cheatsheet free space without eyeballing.
#
# The last page of a balanced `multicols` document has all columns at equal height,
# so the lowest ink point == the common column height == a reliable "how full" proxy.
# This script finds the last bitmap row that contains any ink and reports it as a
# percentage of page height.
#
# Input is a 1-bit PBM (P4) - a raw packed bitmap that needs no image library to read,
# so this works even where ImageMagick / Ghostscript / Python+PIL are unavailable.
#
# Produce the PBM and run this (for a 2-page sheet, measure page 2):
#   pdftoppm -mono -r 50 -f 2 -l 2 cheatsheet.pdf _p     # -> _p-2.pbm
#   perl measure-fill.pl _p-2.pbm
#   rm -f _p-*.pbm
#
# Target a last-page fill of ~92-96%.

use strict;
use warnings;

my $file = $ARGV[0] // '_p-2.pbm';
open my $fh, '<:raw', $file or die "cannot open $file: $!\n";
local $/;
my $data = <$fh>;
close $fh;

# P4 header: "P4" <ws> width <ws> height <single ws> then packed binary, 1 bit/pixel,
# rows padded to whole bytes, bit set (1) = black.
$data =~ /\AP4\s+(\d+)\s+(\d+)\s/
    or die "not a binary PBM (P4): $file\n";
my ($w, $h) = ($1, $2);
my $bin      = substr($data, $+[0]);
my $rowbytes = int(($w + 7) / 8);

my $last = -1;
for my $r (0 .. $h - 1) {
    my $row = substr($bin, $r * $rowbytes, $rowbytes);
    $last = $r if defined $row && $row =~ /[^\x00]/;
}

my $fill = $h ? 100 * ($last + 1) / $h : 0;
printf "%s: %dx%d  last_ink_row=%d  fill=%.1f%%\n", $file, $w, $h, $last + 1, $fill;
