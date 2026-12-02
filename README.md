# oglyph

<img src="assets/logo.png" width="96" alt="oglyph's mascot: a pixel-art octopus waving, a quill in one arm">

Native Odin fonts and text shaping: `oglyph/font` reads TrueType and
OpenType fonts, `oglyph/shape` shapes text with them the way HarfBuzz does,
the reference it is tested against, and finds what a paragraph layout
needs from the text (scripts, bidi levels, line break opportunities), and
`oglyph/collection` keeps a set of faces to find by family and fall back
through. A paragraph layout (lines, wrapping, alignment) and drawing are
the caller's: ovg's are built on these three. Core
only (no C library), every read of the font bounds-checked. MIT licensed
([LICENSE](LICENSE)).

## Packages

- **`font`**: a face's tables, the character to glyph map (cmap formats 0,
  4, 6, 12 and 13, and variation sequences), metrics, glyph outlines
  (glyf with composites, CFF and CFF2 charstrings), names (`name_string`: family, subfamily, and fvar's axis
  and instance names) and glyph names, the characters a face maps, and
  variable fonts: fvar's axes and named instances, avar (versions 1 and 2),
  gvar, HVAR and CFF2 blends; `set_variations` / `set_coords` pick a face's
  instance, and outlines, advances and shaping follow it. For PDF's
  embedded fonts: Type 1 fonts (`load_type1`: PFB, PFA or PDF's FontFile,
  its charstrings with flex, hint replacement and seac), a bare CFF font
  program (`load_cff`), a TrueType subset
  with no Unicode cmap (`load`'s `need_cmap`), other cmap subtables
  (`cmap_subtable`: symbolic, Mac Roman), a CID-keyed CFF's CIDs
  (`glyph_cids`), each glyph's FontMatrix (`glyph_matrix`), the font's
  built-in Encoding (`builtin_encoding`: Type 1's or CFF's, Standard, Expert
  or its own), the advance widths in the charstrings (`h_metrics` without
  hmtx), CFF's seac accented glyphs, and the characters a glyph name
  stands for (`glyph_name_runes`: the Adobe Glyph List's rules).
- **`shape`**: OpenType shaping: Unicode properties, script runs, bidi
  levels, line break opportunities (UAX #14) and normalization from the
  Unicode 17.0.0 character database, HarfBuzz's
  shapers (default, Arabic, Hebrew, Thai, Hangul, Indic, Khmer, Myanmar,
  the Universal Shaping Engine) with its syllable machines, GSUB and GPOS
  lookups, the legacy `kern` table, fallback mark positioning, feature
  settings over all or part of the text, and variable fonts'
  FeatureVariations and device deltas.
- **`collection`**: font faces found by family, weight and style (CSS
  font matching, through an index by family), each a `Face_Id` that stays
  with its face, and each face in a row that never moves (`Rows`: chunks
  of doubling size behind a fixed table), so other threads may read faces
  they hold the ids of while faces are added, and many threads may find
  faces and fall back at once while none changes the collection;
  per-character fallback (`collection_fallback`: the first
  face with a glyph, emoji sequences kept in one colour face, combining
  marks with their base); and the files the faces are instances of
  (`Files`, shared between collections, on any thread: each file's
  shaping tables and plans made once, `file_plan`; a file is known by its
  bytes' address, so they must outlive the `Files`). A renderer that draws
  outlines only says so (`outlines_only`), and a glyph a face has only as
  a bitmap then counts as missing.

## Use

Clone oglyph next to your project and build with `-collection:deps=..`
(the parent of both), with Odin dev-2026-12 or later (`#no_alias` on
slices):

```odin
import ft "deps:oglyph/font"
import sh "deps:oglyph/shape"

face, err := ft.load(font_bytes)  // the bytes are borrowed
layout: sh.Layout                 // the face's tables, prepared once
sh.layout_init(&layout, &face)
plan: sh.Plan                     // per script, direction, language, features
sh.plan_init(&plan, &layout, &face, .Latin, .LTR)
shaper: sh.Shaper                 // the glyph buffer, kept warm
sh.shaper_init(&shaper)
glyphs: [dynamic]sh.Glyph
sh.shape(&shaper, &plan, &face, text_runes, nil, &glyphs)  // visual order
```

Three owners, three lifetimes: a `Layout` per face (read-only while
shaping), a `Plan` per script, direction, language and set of features,
and a `Shaper` per shaping call at a time (a warm shaper allocates
nothing). `sh.script_runs` gives each character's script for splitting
text into runs, `sh.bidi_levels` each one's bidi level and `sh.line_breaks`
where a line may or must end after it (below); laying the lines out is the
caller's. A plan is for the
face's instance as it is when made: after `ft.set_variations`, plan again,
unless `sh.plan_variations` (the FeatureVariations record each table
follows at the instance) is unchanged, so instances with the same records
can share a plan.

## Line breaks and bidi

`sh.line_breaks(text, out)` marks, after each character, whether a line
may end there, must (after a hard line break, and at the end), or can't:
UAX #14's default rules at Unicode 17.0.0, each code point's class
resolved as its rule LB1 does by default, so Thai, Lao, Khmer and Myanmar
words (class SA) don't break inside, there being no dictionary. It gives
every one of Unicode's 19,338 conformance cases (LineBreakTest.txt) as
listed, at about 8 ns a character (`-o:speed`, Ryzen 9 9900X3D). The
classes live in a two-stage table of their own (44.5 KB) beside the
shaping properties.

`sh.bidi_levels(classes, levels)` resolves the characters' classes
(`sh.char_bidi_class`, the database's Bidi_Class) into levels for a line
in a left-to-right paragraph: UAX #9's weak and neutral rules, without
explicit embeddings, isolates or bracket pairs, whose controls it ignores
(embeddings, as rule X9 does) or takes as neutrals (isolates).

## How it shapes

A face's `Layout` prepares its tables once: lookups and subtables, the
coverages and class definitions read for every glyph unpacked into flat
arrays (a bit or a class per glyph, at most as many bytes as the tables
hold), and its cmap as a two-level table built from its spans. Each `Plan`
holds, per table, which of its lookups can start at each glyph (a two-level
table over all glyph ids, built from the coverages' spans: edges counted,
sorted in two counting passes, blocks counted then filled). A shaping call
turns that into a bitset of positions per lookup: a stage visits only the
lookups some glyph can start at, a lookup only its positions; a
substitution in place moves its position's bits, a pass that moves rows
finds them again.

## Checked against HarfBuzz

`tools/shape_corpus` compares glyphs, clusters, advances and offsets with
the system libharfbuzz (14.6, its OpenType shaper). At v0.1.6: the same
glyphs, clusters and pen positions (0 differences) over its 1,043 curated
cases, 27,118 feature-set cases, 24,400 random strings and 384
variable-instance cases on the installed fonts it picks, and 48,600
random strings over the 40 fonts `tools/shape_corpus/fetch_fonts.sh`
downloads (Google Fonts' faces, SIL's among them, for Arabic, nine Indic
scripts, Sinhala, Myanmar, Khmer, Thai, Tibetan, Korean, Hebrew, Ethiopic
and Latin), where advances and offsets match too. Before the
fixes and speed work that went into v0.0.1, an independent verification
run of 1.45 million random strings over 38 scripts (158 script / face
pairs) agreed on every glyph and cluster (the differences it found in its
edge-case jobs are fixed in v0.0.1), and outlines at variable instances
agreed with an unrounded fontTools oracle within 0.001 units over 2.4
million glyph instances. Known differences: Arabic fonts
without GSUB are not shaped from presentation forms (HarfBuzz's fallback),
Mongolian variation selectors in text shaped as Arabic, and gvar advances
within about 0.0001 of a half unit, summed exactly where HarfBuzz rounds in
single precision.

Where HarfBuzz's own choice is worse for whoever reads the output, oglyph
departs from it on purpose, and the corpus compares what those choices
leave the same. A pair in the legacy `kern` table adds its whole value to
the left glyph's advance, as a GPOS pair adjustment does (HarfBuzz gives
the left glyph half, and the right one the other half as both advance
and offset), so a glyph is drawn at its pen and summing advances gives
pens for carets and truncation. Glyphs land at the same positions
(the corpus's pen positions: 0 differences); the raw advances and
offsets differ in 13 of the curated cases, 325 of the feature-set ones
and 49 of the random ones, all Bitstream Vera Sans's (the one font there
that kerns through `kern` without GPOS).

### Following HarfBuzz, to review

What oglyph takes from HarfBuzz's choices rather than from a spec, each a
candidate for a departure like the one above; the code marks them "to
review" where they are.

- Behaviour: a narrow space the font lacks takes half a space, where
  Unicode suggests about a fifth of an em (`adjust_spaces`, shape.odin);
  a default ignorable loses its advance and x offset but keeps its y
  offset and attachment (`position`); a kern table with a state machine
  subtable keeps marks' advances (`kern_has_state_machine`); a lookup
  naming a mark filtering set GDEF lacks loses the flag (layout.odin);
  features get HarfBuzz's mask bits and are dropped where it drops them
  (plan.odin); an Arabic stretch makes at most 256 glyphs (arabic.odin);
  a run whose script goes the other way is shaped in the script's
  direction (`native_direction`); an invisible SHY or ZWSP doesn't take a
  letter's marks for fallback positioning (fallback.odin).
- Arithmetic, for the same rounding: variation coordinates in 16.16 and
  2.14, rounded half away from zero (var.odin), gvar's interpolation of
  untouched points (gvar.odin), CFF positions in f64 (cff.odin).
- Designs fonts are made against, to change only with fonts' evidence:
  how lookups apply and track ligatures' marks (apply.odin),
  normalization (normalize.odin), fallback mark positioning
  (fallback.odin), Indic shaping's Uniscribe compatibility (indic.odin),
  the reordered combining classes (unicode.odin).

Time against HarfBuzz, both in one process taking turns
(`tools/shape_corpus -bench`, each a median of 15 alternating runs; at
v0.1.6, `-o:speed` with Odin dev-2026-12, one pinned core of a Ryzen 9
9900X3D, four runs): 0.94-0.95x its time over the 1,043 curated cases,
and over 200 random strings of 2 to 19 characters each (`-random:200
-script:Arabic` and so on) 0.50x on Noto Sans (Latin), 0.73x on Noto
Naskh Arabic and 0.79-0.80x on Noto Sans Devanagari. Sentences were last
timed before v0.0.1, with a harness not kept: Latin 1.00x, Arabic
1.06-1.10x, Devanagari 0.99-1.04x.

## Untrusted fonts

Every read checks its bounds: a corrupt or truncated font gives wrong
glyphs or a load error, never a read out of bounds. Work is bounded by the
font's own data (a variation table over another number of axes than fvar's
is ignored, as the spec requires; preparing a plan does work in proportion
to its tables) and shaping by HarfBuzz's limits on buffer growth and lookup
steps per character. The tests mutate the layout and variation tables of
real fonts and shape and draw them with bounds checks on.

## Test

```sh
odin test font -vet -strict-style
odin test shape -vet -strict-style
odin test collection -vet -strict-style
odin run tools/shape_corpus -o:speed -- -quiet       # against the system libharfbuzz
odin run tools/shape_corpus -o:speed -- -random:200 -quiet
tools/shape_corpus/fetch_fonts.sh                     # 40 pinned fonts, 18 MB
odin run tools/shape_corpus -o:speed -- -random:600 -quiet tools/shape_corpus/fonts/*.ttf
odin run tools/line_break_test -o:speed -- LineBreakTest.txt  # Unicode 17.0.0's (ucd/auxiliary)
perl tools/shape_unicode/gen.pl HARFBUZZ/src > shape/unicode_data.odin        # HarfBuzz 14.6.0's source
perl tools/shape_unicode/gen_syllables.pl HARFBUZZ/src > shape/syllable_data.odin
python3 -I tools/font_agl/gen.py > font/agl_data.odin                       # fontTools' Adobe Glyph List
```

Some shape tests read installed fonts (Adwaita Sans for variable fonts) and
skip without them. `assets/` holds the test fonts: Bitstream Vera Sans,
JetBrains Mono, Noto Sans Arabic Bold, TinyCFF, TinySeac and TinyType1 (a
few generated glyphs) and TinyCID (four glyphs of Noto Sans CJK JP, a CID-keyed
CFF, its FontMatrix moved into its font dicts).

The mascot, an octopus with a quill (ink, and arms that curl like a
script's strokes), is drawn by `tools/mascot` (`odin run tools/mascot --
assets`): `assets/logo.svg` keeps its eyes, mouths and a drop of ink at the
nib (forming, falling, splashed) as layers a script can switch by id, each
colour one traced path, plus a hidden `silhouette` (the whole octopus as
one outline).

## License

MIT, see [LICENSE](LICENSE). Third-party notices are in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
