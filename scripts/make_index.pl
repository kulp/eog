#!/usr/bin/env perl
use strict;
use warnings;

use CGI qw(:standard); # just for HTML shortcuts
use HTML::Entities qw(encode_entities);
use List::MoreUtils qw(uniq);

sub get_key ($$)
{
    my ($stem, $key) = @_;
    open my $fh, "PDF/eogsized/$stem.$key" or return "";
    chomp(my $val = <$fh> || "");
    return $val;
}

# The directory names under a variant family, e.g. variants/PDF -> eogsized letter.
sub subdirs ($)
{
    my ($d) = @_;
    opendir my $dh, $d or return ();
    return sort grep { -d "$d/$_" && $_ !~ /^\.\.?$/ } readdir $dh;
}

my %cols = (
        PDF  => [ subdirs("variants/PDF") ],
        MP3  => [ subdirs("variants/MP3") ],
        TXT  => [ "default", "latinized" ],
        MIDI => [ (subdirs("variants/MIDI")), "vanilla" ],
    );

my @srcs     = glob "src/EOG???.ly";
my @lists    = glob "*.m3u";
my %exts     = map { uc, lc } keys %cols;
my @dirs     = sort keys %cols;
my @stems    = uniq sort map m#(\w+)\.ly#, @srcs;
my %vcount   = map { $_ => scalar @{ $cols{$_} } } keys %cols;

my $basic = 379;

sub safe ($)
{
    # We specifically name the characters we want to avoid, in order to avoid
    # mojibake from encoding multibyte UTF-8 sequences as individual entities:
    return encode_entities($_[0], q(<>&"'));
}

print
    start_html(-title  => "Echoes of Grace layout project",
        -style  => { -src => "scripts/main.css" },
        -head   => [ meta({ -http_equiv => "Content-Type",
                            -content => "text/html; charset=UTF-8" }), ],
        -script => [ { -src => "scripts/sorttable.js" },
                     { -src => "scripts/table.js"     }, ],
        -onLoad => "document.getElementById('searchbox').focus()",
    ),
    h1({ -style => "text-align: center" },
        "Hymns from the", i("Echoes of Grace")),
    p("This site hosts sheet-music PDFs, lyric text files, and computer-generated audio files",
        "for all the hymns in the",
        a({ -href => "http://bibletruthpublishers.com/echoes-of-grace-hymn-book-large-music-edition-plastic-coil-binding/pd2535" },
            "Echoes of Grace hymn book") . ".",
        "These hymns were engraved with",
        a({ -href => "http://www.lilypond.org/" }, "LilyPond") . ",",
        "and source files are",
        a({ -href => "https://github.com/kulp/eog" }, "available on GitHub") . "."),
    p("A", a({ -href => 'booklayout/ebook.pdf' }, "PDF optimized for use with e-readers"), "is available."),
    p("For information on obtaining these hymns in various print formats, see", a({ -href => 'order' }, "the order page.")),
    p("Playlists for all available MP3s:", map { a({ -href => "$_" }, $_), " " } @lists),
    table({ -class => "sortable", -id => "main" },
        thead(
            Tr(
                th({ -class => "corner" }, "Filter:"),
                th({ -class => "sortbox", -colspan => 4 }, # title poet composer tunename
                    start_form({ -onSubmit => "return false;", -action => "" }),
                        input({ -id      => "searchbox",
                                -name    => "filter",
                                -onkeyup => "filter2(this, 'main')",
                                -type    => "text",
                                -size    => 35 }),
                        button({ -onclick => "return do_reset();",
                                 -value   => "Reset" }, "Reset"),
                    end_form,
                ),

             (map th({ -class => "wide", -colspan => $vcount{$_} }, $_), @dirs),
            ),
            Tr({ -class => "realhead" },
                (map th($_), qw(No. Title Poet Composer Tune)),
                (map th({ -class => "nosort" }, $_), map { @{ $cols{$_} } } @dirs),
            ),
        ),
        tbody(
            (map {
                my $stem = $_;
                my $title    = get_key $stem => "title";
                my $poet     = get_key $stem => "poet";
                my $composer = get_key $stem => "composer";
                my $tunename = get_key $stem => "tunename";

                (my $safetitle = $title) =~ s/[^\s\w]//g;

                my ($addl, $int) = $stem =~ /EOG(a?)0*(\d+)$/;
                my $order = ($addl ? $basic : 0) + $int;

                # The lyric text files are built for the standard hymns only
                # (STD_LYS), so the additions get no text cells.
                my $has_txt = $stem !~ /^EOGa/;

                Tr(
                    th({ -class => "index", customkey => $order     } , "$addl$int"),
                    td({ -class => "title", customkey => $safetitle } , safe($title)),
                    td({ -class => "poet"                           } , safe($poet)),
                    td({ -class => "composer"                       } , safe($composer)),
                    td({ -class => "tunename"                       } , safe($tunename)),
                    (map { my $dir = $_; map {
                        my $where = "$dir/$_/$stem.$exts{$dir}";
                        td({ -class => "link" },
                           ($dir ne "TXT" || $has_txt)
                            ? a({ -href => $where }, $dir)
                            : ""),
                    } @{ $cols{$dir} } } @dirs),
                );
            } @stems),
        ),
    ),
    end_html;
