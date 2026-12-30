# LuaCJK

A CJK typesetting package for the LuaTeX engine, built on node callbacks.
Everything ships from the single source `LuaCJK.dtx`: three LaTeX packages (`LuaCJK`, `LuaCJKfntef`, `LuaCJK-listings`),
the `ctex` engine file `ctex-engine-luacjk.def`, three Lua modules, the manual
`LuaCJK.pdf`, and `README.md`. `../ctex-kit` is read only, by
`scripts/ctex-subset.sh`, which compiles a subset of the `ctex` test suite
against the engine file.

## Shared rules

Repo etiquette, the git/PR workflow, LaTeX writing and source style,
tooling and upkeep are **machine-global**: see the `repo-rules` skill at
`~/.config/opencode/skills/repo-rules/SKILL.md`. Do not copy them here. The
only local exception is that the manual is bilingual,
so the "no code-like strings in the rendered text" rule is applied
to identifiers and file names only.

The typesetting architecture that the code cannot explain lives in
`.opencode/skills/SKILL.md`; read it before changing the node pipeline, the
punctuation model, the decoration mechanism, or the `ctex` adapter.

## Environment

TeX Live 2026 with LuaLaTeX; no conda. Every command runs from the
repository root, where `build.lua` lives. The maintenance scripts are bash;
Python 3 is available when a task needs it. The manual and the tests set their
CJK text in the Yinshui faces of the `yinshui` TeX Live package: Song as the
main font, with its bold face and WenKai as its italic, Hei with its bold face,
and WenKai and ZhuqueFang for the kai and fangsong families.  No system font is
downloaded for the manual, whose driver sets the same faces in
`\LuaCJKdocsetup`.  The Hangul test takes UnDotum from `unfonts-core`, which
holds the conjoining jamo, and the outline test takes ASANA.TTC from
`asana-math`, a two-face TrueType collection; no test depends on Fandol, which
is obsoleted on CTAN.
The monospaced family falls back to Yinshui Song for a character Yinshui
ZhuqueFang does not hold — the Hangul of the introduction demo is the one case —
which is why the driver passes `AutoFallBack = true` to LuaCJK: a `codemo`
sets its source panel by re-reading the file in the monospaced family, so the
panel needs the glyph as much as the result does.
The manual is itself a `ctex` document: its driver loads `ctex` with
`engine = luacjk`, `fontset = yinshui` and `linespread = 1`, so LuaCJK arrives
through the engine file and the prose takes `ctex`'s glue defaults, which is why
line breaking in the manual differs from a plain LuaCJK document.  The fontset
is explicit because `ctex` would otherwise pick the system's Chinese fonts and
stop on a `windows` runner, which has no SimSun, SimHei, KaiTi or FangSong;
`\LuaCJKdocsetup` replaces all five families afterwards.  Fandol was the same
kind of explicit choice until CTAN obsoleted it; the yinshui fontset comes from
`.github/tl_packages` like every other font the manual needs from TeX Live.
Entry points:

- `l3build` (unpack, check, save, doc, tag, changelog, ctan, upload) for the
  package itself;
- `scripts/ctex-subset.sh` for the `ctex` integration;
- plain `lualatex` only for throwaway probes — never for regression checking.

## Project layout

| path | what it is |
| --- | --- |
| `LuaCJK.dtx` | the single source: user documentation, the `\changes` history, implementation, and the code of every derived file |
| `LuaCJK.ins` | DocStrip map from the `dtx` blocks to the derived files |
| `build.lua` | `l3build` configuration: module `LuaCJK`, version `v0.2.2`, `packtdszip = false` with `tdslocations` kept for `l3build install`, `ctanpkg`, the `uploadconfig` table the CTAN form is read from (its announcement is built on first access from the newest `CHANGELOG.md` section and its note from `CTAN-NOTE.md`), the `update_tag` hack, `docinit_hook` (copies the generated README back to the root and trims its trailing whitespace), and `tex()`, which runs `latexmk -pdflua` on the `dtx` directly, sets `LUAINPUTS` so that the documentation can load the generated Lua modules, and registers the `glo`→`gls` custom dependency with `makeindex -s gglo.ist`, the only way the change history gets its `.gls`, plus a `changelog` target that regenerates `CHANGELOG.md` from the `\changes` entries with the extractor of the installed `docext` package (`docext-extract-changes.lua`, located through kpathsea), a `ctex-manual` target that typesets the ctex manual with the engine, and an `install-guide` target that does the same for the install-latex-guide-zh-cn manual (both are described in Validation) |
| `testfiles/NN.lvt` + `.tlg` | 94 regression tests and their baselines, one pair per feature |
| `testsupport/` | files the tests may `\input`: `luacjk-local.cfg` (for `LocalConfig`), and nothing else |
| `scripts/ctex-subset.sh` | compiles 21 `ctex` `.lvt` files with the shipped engine file, ignoring their `.tlg` (those are LuaTeX-ja baselines), and appends `engine = luacjk` to the `ctexopts.cfg` of the `ctex` test tree; the tree has named the yinshui fontset since ctex 2.6.8 |
| `scripts/check-charclass.lua` | compares the `CJK_RANGES` table of the `dtx` with `Scripts.txt`: it reports every code point whose script is Han, Hiragana, Katakana, Bopomofo, or Hangul that the table does not list, merging the code points into ranges.  The combining Bopomofo tone marks U+02EA and U+02EB are allowed to stay outside the table.  Exit 0 covered, 1 missing (the ranges are printed), 2 cannot run |
| `scripts/check-bilingual.lua` | compares the two `documentation` parts of the `dtx`: the ordered structure (environment nesting, the documented objects and their arguments, section levels, list items) and the multiset of interface references (`\cs`, `\keys`, `\pkg`, `\file`, `\env`, `\tn`, `\val`, `\texttt`, `\meta`, `\oarg`, `\marg`, `\parg` and the `|…|` spans), and refuses a part in the wrong order.  Prose and section titles are not compared.  Exit 0 agree, 1 differ (the differences are printed), 2 cannot run |
| `scripts/check-docs.sh` | compares the facts in the two guides with their sources: the layout table against `git ls-files` (both directions), version, test count, DocStrip blocks, installed file types, attribute and decoration counts, `\RequirePackage` against `DEPENDS.txt` (a package loaded from the listings guard must be `soft`), `DEPENDS.txt` against `.github/tl_packages`, the subset count, the changelog facts (the newest `\changes` version against `build.lua`'s, and its latest date no later than the release date; the first line of `CHANGELOG.md` against the released version), the `\GetIdInfo` version and date against `build.lua`, the ranges of the listings character table against `CJK_RANGES`, and the two languages of the user part through `scripts/check-bilingual.lua`.  A `\RequirePackage` name is resolved to its TeX Live package with `tlmgr search --global --file`, falling back to `expl3 -> l3kernel` and `l3draw -> l3experimental` when `tlmgr` is absent |
| `scripts/check-test-logs.sh` | reports every TeX error the last `l3build check` left in `build/check/*.log`, one `file:line:text` record per line; exit 0 when every log is clean, 1 when something is printed, 2 when there is no log to read.  The `.tlg` comparison cannot see an error: `nonstopmode` skips the undefined token and the run continues, so a test passes with `! Undefined control sequence` in its log.  Three headlines are expected and allowed, because a test provokes each on purpose: `! OK.` from `\showbox`, the unknown `luaul` key of `fntefopts01`, and the preamble paragraph of `verb02` and `boundary03` |
| `scripts/triage-issues.sh` | lists the open issues that carry no subsystem label.  The type of an issue is GitHub's native issue type (`Bug`, `Feature`, `Task`), which is not a label, so an issue is reported when none of its labels is one of the twenty-one subsystems.  Exit 0 none left, 1 some reported, 2 cannot ask GitHub (no `gh`, no `jq`, not authenticated, no remote, no network).  `--explain` prints the label an ordered keyword table suggests for every open issue, labelled or not, and exits 0; `--apply` adds the suggestion to each issue that has no subsystem label yet and exits 0, or 2 when GitHub refuses an edit; `--number <n>` restricts the run to one issue, which is what the workflow uses so that two runs cannot race.  The table reads the title only, and an issue that matches no rule is printed as `unclassified` and keeps no label |
| `scripts/session-check.sh` | the declared session check: it runs `triage-issues.sh` and prints one summary line when it needs attention, so the `upkeep` plugin reports it.  Exit 0 silent, 1 with the line, 2 when the check cannot run.  The changelog extractor's comparison against ctex-kit is docext's CI job now |
| `.github/workflows/test.yaml` | the CI workflow |
| `.github/workflows/ctan.yaml` | the manual re-upload path: `workflow_dispatch` only, since a release created with the workflow token cannot start a workflow; it checks out the given tag, refuses unless `build.lua`'s version is the tag's, downloads that release's `luacjk-ctan.zip` and runs `l3build upload` |
| `.github/workflows/release.yaml` | the release itself, on `push` of `LuaCJK-v*`: guards the version against the tag, installs TeX Live, runs `l3build ctan`, judges the manual and the archive, uploads to CTAN, and publishes the GitHub release with the same `luacjk-ctan.zip` and `build/doc/LuaCJK.pdf`; a manual run only builds and prints |
| `.github/workflows/triage.yaml` | labels and types a new issue: on `issues: opened` and `reopened` it runs `scripts/triage-issues.sh --apply --number <n>`, and once a day (`schedule`) it runs `--apply` over every open issue, filling only what is missing; it needs the default token, `issues: write`; an issue the label table cannot place keeps no label, and the session check reports it |
| `.github/tl_packages` | the package list CI installs; a dependency must be added **or removed** here or the Ubuntu job fails first; the tagged manual and `tagging01` need `latex-lab` and `tagpdf`, `emoji01` renders `NotoColorEmoji.ttf`, which is `noto-emoji`, and `hangul01` sets its text in `UnDotum.ttf`, which is `unfonts-core` |
| `CHANGELOG.md` | user-visible changes, newest first, generated from the `\changes` entries by `l3build changelog` with the extractor of the installed `docext` |
| `CTAN-NOTE.md` | the internal note of the next CTAN upload, read by `l3build upload` and sent verbatim; empty it once that upload is through |
| `LICENSE` | the LPPL text the meta-comment refers to |
| `.gitattributes` | `* text=auto`; a Windows checkout is CRLF, so a script that reads a source file normalizes `\r\n` before matching a `\n` |
| `DEPENDS.txt` | the TeX Live packages the package needs at run time, one per line as `hard <bundle>` and `soft <bundle>`; `soft` marks a dependency that only an optional output or the default font set needs |

Generated, never edited by hand: `*.sty`, `*.lua`, `*.def` in the root,
`README.md` (from the `<readme>` block), `CHANGELOG.md` (from the `\changes`
entries), `LuaCJK.pdf`, `*.zip`, `*.curlopt`, `*.glo`, `*.gls`, `*.glg`,
`.codemo.vrb`, `build/`.

DocStrip blocks inside `LuaCJK.dtx`, in file order: `internal`, `readme`,
`driver`, `example` (one guard per demo, so demos can be extracted and run
standalone), `package`, `lua`, `lua-core`, `lua-fntef`, `fntef`, `listings`,
`ctex`.

## Conventions and pitfalls

- **One source.** Edit `LuaCJK.dtx` only; `l3build unpack` regenerates
  everything else. A change to a derived file that is not in the `dtx` is lost
  at the next unpack.
- **`LuaCJK` is the module and the package; `pkg` is the CTAN id.**
  `module` is the spelling of everything the package owns: `LuaCJK.dtx`, the
  file names in `tdslocations`, the repository URL, the changelog heading and
  the release tag.
  `build.lua` derives the CTAN side from it with `local pkg =
  string.lower(module)`, and that one feeds `ctanpkg` (the archive's top
  directory and the name of the tds archive), the `tex/` trees in
  `tdslocations`, `uploadconfig.pkg` and `ctanPath`, because CTAN accepts a
  package id in lower case only and rejects an archive whose top directory is
  not exactly that id.
  `l3build` builds `moduledir` from `module` alone — `l3build-variables.lua`
  assigns it unconditionally, after `build.lua` — so the tds tree's `doc/` and
  `source/` directories are `doc/latex/LuaCJK/` and `source/latex/LuaCJK/`,
  while the `tex/` trees follow `tdslocations` and stay lower case.
  All installed files live under `tex/lualatex/luacjk/`: LuaLaTeX searches
  `tex/lualatex/` in every tree before `tex/latex/`, so a local install under
  `tex/latex/` is shadowed by the TeX Live copy of the package.
  That tree is built on every `l3build ctan` and left in `build/tds/`, since
  `packtdszip = false` stops it from being published.
  For the same reason a file that is installed but missing from
  `tdslocations` lands in `tex/latex/LuaCJK/` beside the others instead of
  being left out, where LuaLaTeX will not find it ahead of the TeX Live copy,
  and the extension check in `scripts/check-docs.sh` cannot
  see it: name every installed file in `tdslocations`.  A case change in the
  package name breaks `\usepackage`; one in the tree breaks `l3build zap` or
  the install path, silently.
- **The user part exists in two languages.**  The `documentation`
  environment is written twice, Simplified Chinese first and English second;
  only the prose and the section titles are translated, so every edit to one
  part is an edit to the other in the same task, and
  `scripts/check-bilingual.lua` (run by `scripts/check-docs.sh`) fails when
  they drift.  The Chinese part uses full-width punctuation in running
  prose, with no space before or after a mark and one space around a Latin
  word or code span; a `keyval` item keeps the English shape,
  `\item[\keys{…}]\val{…}:` on one line, and its separator is the ASCII `:`,
  because it belongs to the markup and not to the sentence.  The markup
  commands, their arguments
  (including the `\meta`/`\oarg`/`\marg` parameter names), the environment
  nesting, and the demo code are identical in the two parts.  The Chinese
  part ends with `\setcounter{section}{0}`, and `docext` also restarts the
  counter before every `documentation` environment, so both parts number from
  one; the `\LuaCJKdoclang{zh|en}` call before each
  part sets a tag that becomes a component of `\theHpart` and, through a
  patch of l3doc's `\__codedoc_get_hyper_target:nN` in the driver, of the
  `doc/function/…` labels, because the repeated numbers would otherwise be
  duplicate labels and PDF destinations.  The Implementation part stays
  English.
- **The bilingual front matter is Chinese-first.**  `\contentsname` prints
  `目录\quad Contents` and `\abstractname` prints `摘要 | Abstract`, written
  `摘要 \texttt\textbar\ Abstract`.  The Chinese and English abstract texts
  sit in one `abstract` environment: the Chinese paragraph, then
  `\setlength \parindent {1.5em}\par`, then the English paragraph.  The title
  puts the Chinese line above the English with a bare `\\`, and the `\thanks`
  body is indented one level so the `\url` lines belong to it.  The
  table-of-contents heading also enters the PDF bookmark, which cannot carry
  a skip, so its two forms are given through `\texorpdfstring`: a bare
  `\quad` there brings back the hyperref warning `Token not allowed in a PDF
  string`.
- **A new installed file type needs three edits.**  A file that the package
  installs must appear in `installfiles` (CI installs from it, and `l3build
  check` copies each entry into the test directory), in `tdslocations` (the
  TDS zip and `l3build install`), and in the generated-file list above. A
  file that is generated but missing from `installfiles` reaches no test.
- **A new derived file declares itself in the shared preamble.**
  `\NeedsTeXFormat`, `\RequirePackage { expl3 }`, the single `\GetIdInfo` and
  the `\Provides…` lines live in one block guarded
  `%<*package|fntef|listings|ctex>`.  A new file adds its guard there and one
  description line, followed by its own `\ProvidesExplPackage` or
  `\ProvidesExplFile`; `LuaCJK-listings` keeps the LaTeX2e
  `\ProvidesPackage` and repeats the date, version and description in its
  optional argument.  `l3build tag` rewrites the one `$Id$`, so a second copy
  of the information would silently go stale.
- **The engine file name is fixed.**  It is `ctex-engine-luacjk.def`, never
  `ctex-engine-luatex.def`: `ctex` inputs `ctex-engine-<name>.def` and takes
  `<name>` from its `engine` option, so `engine = luacjk` is what selects
  LuaCJK. `ctex` installs a file named `ctex-engine-luatex.def`, CTAN rejects
  a duplicate, and that file is the one every `ctex` document loads when the
  option is absent, so a same-named copy in `tex/lualatex/LuaCJK/` either
  collides or silently describes the wrong backend.
- **The engine file refuses `CJKfntef`.**  `ctex`'s own
  `ctex-engine-luatex.def` bans it, because it loads the legacy `CJK` package
  over the family interface the backend owns. With `engine = luacjk` that code
  never runs, so `ctex-engine-luacjk.def` bans it in two orders — already
  loaded (`\cs_if_exist:cT { ver@CJKfntef.sty }`) and requested later (the
  `package/CJKfntef/before` hook) — and the message points at `LuaCJKfntef`.
  `ctex02` traps the critical message by overriding `\msg_critical:nn` and
  ending the run, the technique `../ctex-kit` uses in `engine-option02`.
- **Internal names use `@@`.**  The `dtx` sets `%<@@=LuaCJK>` once, before the
  first implementation line, and every private name is written as
  `\l_@@_…`, `\g_@@_…`, `\c_@@_…`, or `\@@_…`; DocStrip expands the leading
  `@@` to `__LuaCJK`. Documenting them as `\@@_…` lets `l3doc` print the same
  expansion. Never write `@@` inside a Lua block or a Lua string: DocStrip
  rewrites it there too, and the Lua side would no longer match the TeX
  register it looks up. Names that Lua must see are passed in with
  `\cs_to_str:N` (see `LuaCJK.name_ccglue` in the initialization block).
- **A new Unicode version adds ranges, not code.**  `is_cjk` reads one table,
  `CJK_RANGES`; when TeX Live moves to a new Unicode release, run `texlua
  scripts/check-charclass.lua`, paste the ranges it prints into the table with
  their block names, and let `cjkrange01` fix the result.  The table is a
  policy (shared punctuation is CJK, the two Bopomofo tone marks are not),
  so the script reports only what a script-based classification would add.
  A tone mark is no CJK character but a mark that belongs to the letter in
  front of it, so `is_tone_mark` gives it the font of that letter and the
  nonstarter rule below gives it no glue and no break in front of it.
  A block whose script is Common is a policy addition of its own: the Small
  Form Variants U+FE50–U+FE6B hold the small forms of the CJK punctuation
  (U+FE50 is the small comma), so `check-charclass.lua` cannot report them and
  the block is listed as one range.
  A code point can become CJK without the table: `\LuaCJKDeclareCharClass`
  names one, and a declared sub-block adds its ranges to the class, so
  `\LuaCJKDeclareSubCJKBlock` over a range the table does not list (U+2460 to
  U+2473, the circled numbers) reaches the font its family gives it.
  Cancelling a block keeps the class and drops only that font.
- **A font that joins two em dashes hands the package U+2E3A.**  `CJK_RANGES`
  lists the two- and three-em dashes U+2E3A and U+2E3B as shared CJK
  punctuation, `PUNCT_CLASS` gives them the `dash` group, and the listings
  table repeats the two code points with the rest of the table; a joined pair
  therefore keeps the prohibition of `NoBreakLongPunct` and takes no glue
  inside the run, where an unclassified glyph would take the CJK/Latin glue
  on both sides.  Noto Serif CJK joins `——`, and none of the Yinshui faces the
  suite uses does, so `longpunct01` pins the two-mark rule with a pair of em
  dashes and the joined glyph with a literal U+2E3A.
- **A code point below U+0100 in a legacy font is a slot, not a character.**
  `LuaCJK.is_cjk` and `punct_class` take the glyph's font as a third argument
  and ask `is_slot`, which caches one answer per font id: `encodingbytes == 2`
  means `luaotfload` loaded a Unicode font, anything else is an encoding, where
  the number that reaches the node is a position in it.  `pifont`'s
  `\ding{183}` is slot 0xB7 of the dingbat font, which would otherwise be read
  as the middle dot and set in the CJK font (or dropped), and slot 0xB7 of a
  T1 text font is `\r{u}`.  A code point above U+00FF cannot be a slot, so a
  CJK character typed in a legacy encoding still takes the CJK font, and a
  Unicode font is read as characters throughout.  Every caller that has a
  glyph passes `.font`; the two math passes and `LuaCJK.punct_class` leave it
  out, because a math noad carries no font.
- **The listings character table is `CJK_RANGES`.**
  `\LuaCJK@listings@ranges` repeats the ranges a second time, supplementary
  planes included, and `scripts/check-docs.sh` compares the two, so a new
  Unicode release edits both.  A definition costs an entry of the string pool:
  the table takes a listing from 46 367 strings and 69 459 control sequences to
  177 791 and 200 888, and the first listing spends about half a second on the
  definitions.  That cost is paid because a character outside the table comes
  back to `listings`' own character handling, which typesets it the moment it
  reads it: it lands next to the wrong text and counts as one column, which is
  what an ideograph of Extension B did.  Both loops are inclusive, because a
  mark that opens a range — U+FF01, a curly quote — would otherwise come back
  to the same handling.
- **A run of CJK characters is one token of `listings`.**  The active
  character appends to `\lst@token` and the run is output only where
  `listings` ends a letter run, so `emph` and `keywords` match a CJK word;
  `\lst@AppendLetter` and `\lst@AppendOther` are wrapped to end it there, and
  the macro each wrapper ends with must be its last token, because
  `\lst@Append` takes the character that follows the active character as its
  argument.  A CJK mark gets a token of its own through
  `\LuaCJK@listings@processpunct`; the marks come from `LuaCJK.punct_codes`,
  which filters the punctuation groups to the table above, so the policy is
  not repeated.  The list reaches TeX through `tex.sprint(-2, …)`, the catcode
  table of other characters: `listings` has made printable ASCII active by
  then, so a digit printed with the current table would not be a number.
  `listings02` pins the colour of every character in each of those cases.
- **`breaklines` needs a chunk per character.**  `listings` puts its
  discretionary behind each chunk it outputs, so a run set whole has no break
  inside it.  With `breaklines` on the run is therefore output one character at
  a time through `\lst@OutputToken`, which is why `\lst@Output` itself is
  wrapped: the end of a line flushes the token through `\lst@PrintToken` and
  never reaches the append wrappers.  The style is resolved on the whole token
  first, and the pieces are set under it with `\lst@ifkeywords` off and
  `\lst@currstyle` pinned, so `emph` and `keywords` still match the word; the
  token is a local assignment, so `\lst@ResetToken` runs again after the group.
  `breakatwhitespace` keeps the run whole, since its break would be suppressed
  inside it (`listings01`, `listings02`).
- **The ASCII brackets and the Latin closing marks are marks, not Latin
  punctuation.**  `(`, `[`, and `{` are `half-open` and `)`, `]`, and `}` are
  `half-close`: they keep their advance (a compression style leaves them alone),
  never hang, and take the CJK–Latin glue on the outside of a pair — in front of
  an opening one, and behind a closing one when a CJK character follows — so a
  pair hugs the text between it and offers no break inside.  A closing bracket
  gives a Latin letter no glue, and a mark behind it keeps the zero-width
  boundary glue of a mark, which is what `xeCJK` does on both sides of the pair.
  `!`, `"`, `%`,
  `'`, `,`, `.`, `:`, `;`, and `?` are `latin-close`: a mark that ends an
  English phrase even inside CJK text, so it takes the zero-width boundary glue
  of a mark and may not start a line beside CJK text, while its advance stays
  the Latin font's, which no compression, no hang, and no `PunctWidth` touches.
  The prohibition of either group applies only where the character on the other
  side of the break is CJK, so a paragraph of Latin text keeps TeX's own line
  breaking and `echo "Hello"` breaks as it does without the package
  (`kinsoku01`).  Both groups are
  entries of `PUNCT_CLASS` outside `CJK_RANGES`; `HalfLeft` and `HalfRight` of
  `\LuaCJKDeclareCharClass` declare the brackets and `\LuaCJKDeclarePunctClass`
  declares either group, so `{none}` gives a mark its word spacing back.
  The local `inert_mark` predicate keeps a mark of either group out of
  `pair_kern` and `fixed_width`.
  A formula that sets one opening or closing delimiter alone is that bracket
  too: the math pass marks its single character (`mark_math_brackets`, the
  `math_bracket` attribute), the boundary reads the mark through the two math
  nodes the conversion puts beside the glyph, and the pair hugs its text with
  the glue outside (`boundary01`).
- **An outline box is read at the curve's extremum, not at its handles.**  The
  blank a mark hangs is measured from the font, and a Bézier handle lies
  outside the ink its curve paints, so `cff_box` solves each curve for its
  extreme abscissa; the alternating curve operators take the third point's
  abscissa from the fourth or fifth operand, and the flex family draws two
  curves of its own.  Reading the handles instead over-measured the ink by up
  to a tenth of an em, which moved （ and “ in the margin and would have made
  a fixed width cut into a glyph.  `fontloader` would be exact as well, but
  `to_table` costs a second and a hundred megabytes on a CJK collection, so
  the reader stays; validate a change against `fontTools`' pen, which is the
  reference the numbers were checked with.  The reader accepts a TrueType
  collection and enters it at the table directory of the face `font.subfont`
  names; ASANA.TTC pins both faces in `punctgeom01`.
- **The gap between two adjacent marks is the blank between their ink.**  A
  length given to `\LuaCJKsetkern` is that visible blank, so `0pt` makes the
  two inks meet rather than widening the gap, and the style's ratio takes at
  most the blank on the right of the compressed mark, so a mark whose ink
  fills its advance (an em dash, a fullwidth percent sign) keeps its ink.  The
  kern stands in front of the boundary glue, which stays the break
  opportunity the kinsoku penalty forbids.  A source space between two marks is
  retimed to that glue and the blank rides in its width — never in a kern of
  its own — so a newline in the source cannot space two marks apart, and a
  break at the boundary discards the compression with the glue (`punct01`).
  A run of long punctuation is the exception: its marks take no glue at all, so
  a source space between two of them keeps only a blank `\LuaCJKsetkern` sets
  and no stretch, while the node stays the break opportunity that
  `NoBreakLongPunct` forbids, so justification cannot pull an em dash pair
  apart (`longpunct01`).
- **A fixed-width style takes the blank, never the ink.**  A ratio style reads
  the advance and the place of the ink from the outline: the smaller of the two
  blanks stays on both sides and the rest of the outer blank is taken, so a
  closing mark keeps its ink, an opening mark moves left by what it loses, a
  middle mark is centred, and a mark whose ink nearly fills its advance (％,
  ＄, ￥) keeps the full width rather than overlapping its neighbour.  The
  advance the hang is measured inside is the same computation, so a widened
  mark hangs by the blank it has.  A width the document sets with
  `\LuaCJKsetwidth` or `PunctWidth` is used as it stands — that is what makes
  `0pt` an advance — with the class moving the ink (`punctgeom01`).
- **A break-prohibited span is identified, not flagged.**  The `nobreak`
  attribute holds the identifier of the outermost `\LuaCJKnobreak` that marks a
  node, and a break is forbidden only where the two values agree, so two
  arguments beside each other keep the break between them while an argument
  written inside another one belongs to the span around it (`nobreak03`).  A
  span takes its identifier only where none is in force, which is what makes a
  nested call join the outer one; the value `1` belongs to the span of
  `\LuaCJKVerbAddon`, so the first argument of a document carries `2`.  A glue
  the document writes inside an argument is forbidden by carrying any mark, not
  by agreeing with the other side, and so is a penalty: \TeX\ prices a break
  after a binary operator or a relation in a formula with a penalty node and
  not with a glue, so the argument also raises every penalty there to `10000`
  (`nobreak05`).
- **A prohibition belongs to the character it protects.**  `CJLineBreak` in
  `strict` stops a small kana from starting a line, so the decision reads the
  settings snapshot of the character that would start the line and not the one
  in front of the break: a group that selects `strict` covers the small kana set
  inside it and no character outside, which is what xeCJK does
  (`cjlinebreak01`).  `PunctKinsoku` and `AllowBreakBetweenPuncts` still read
  the character in front, which is the side the package has always read.
- **A nonstarter takes no glue in front of it.**  The Unicode
  `Line_Break = NS` set holds the sound marks, the iteration marks and the
  like, and an `NS` character belongs to the character in front of it, so
  `boundary_spec` inserts no glue there at all: a break would split the pair
  and the stretch would pull the mark away from its kana.  A source space in
  front of it keeps no advance and no stretch, its node stays the break
  opportunity, and `apply_kinsoku` forbids that break whatever `CJLineBreak`
  and `PunctKinsoku` say (`kinsoku02`).  Both line-break sets are read from
  `LineBreak.txt` when the package is loaded, which is why `unicode-data` is a
  hard dependency even though only `CJLineBreak = strict` asks for `CJ`.
  The two Bopomofo tone marks join the rule by a policy of the package, though
  the file classes them `AL`: `nonstarter_char` reads them beside the set, so
  `M.ns` itself stays the file's `NS` property (`bopomofo01`).
- **The letters of one Hangul syllable stay together.**  UAX #14 rule LB26
  forbids the break between the leading consonant, the vowel and the trailing
  consonant of one syllable, so `boundary_spec` inserts no glue between them and
  `handle_source_space` zeroes a source space there; the node stays the break
  opportunity and `apply_kinsoku` forbids it through `hangul_pair`, which reads
  `LuaCJK.hangul_joined`.  The classes are `JL`, `JV`, `JT`, `H2` and `H3` of
  `LineBreak.txt`, read with the `NS` set, so a decomposed syllable is set like
  the precomposed one even in a font that draws the jamo as three glyphs, while
  the break between two syllables stays (`hangul01`; the test font is UnDotum
  from `unfonts-core`, the one face the suite does not take from
  `yinshui`).  `HangulBreak = word` forbids that between-syllable break as
  well, so a Korean word stays on one line: `apply_kinsoku` adds the penalty
  when both sides are precomposed syllables, and it skips a glue whose subtype
  is still `SPACESKIP`, because a source space is retimed to the CJK glue but
  keeps its subtype, so a word boundary stays a break.  The key is in the
  settings snapshot and `ko` selects it; `hangul02` pins the word mode beside
  `hangul01`'s inside-syllable rule.
- **A CJK language is a font feature chosen when a family is declared.**
  `CJKLanguage` takes a BCP 47 tag (`zh[-Hans|-Hant][-CN|-SG|-TW|-HK|-MO]`,
  `ja`, `ko`), lowercases and splits it, and maps it to an OpenType language:
  ZHS, ZHT, ZHH, JAN, or KOR.  The script decides Hans/Hant; a tag without one
  takes it from the region (TW/HK/MO traditional, everything else simplified),
  and a traditional HK/MO tag takes ZHH because no font separates Macao.  The
  language never enters the recorded feature list
  (`g_@@_font_feature_prop`): `@@_language_features:` appends
  `Language = <name>` at every `\fontspec_gset_family`, so a family declared
  after the key takes it, a family's own `Language` or a
  `\defaultCJKfontfeatures` one wins, and `@@_relanguage_family:n` can
  register the current family again with the language now in force — locally,
  so a group changes the glyphs for its own text only.  The fontspec names with
  spaces are written with `~` in the expl3 source; a real space is ignored and
  produces `ChineseTraditional`, which fontspec rejects.  The key also fills
  only the break keys the document left alone (`ja` sets `CJLineBreak =
  strict`, `ko` sets `HangulBreak = word`, a Chinese tag resets both), so a
  "given" flag beside each key is part of the contract.  `cjklanguage01` pins
  the five mappings, the explicit wins, the group and the clearing;
  `cjklanguage02` pins the defaults and their precedence.
- **Every behavior change needs a test.**  Add or extend a `.lvt`, run
  `l3build save <name>`, then read the `.tlg` diff and confirm the numbers are
  the values you designed, not merely "whatever came out". `save` takes bare
  test names without the extension.  A test allocates its boxes with `\newbox`
  instead of numbering them: box 10 is `\voidb@x`, so `\setbox10` is a box the
  next `\leavevmode` unpacks, and `~` expands to `\leavevmode` through
  `\nobreakspace` (`boundary03`).
- **Every behavior change also needs a `\changes` entry.**  Put it next to the
  object it changes, inside that object's `macro`, `environment`, or
  `variable`, so `\PrintChanges` files it under the object and prints the page
  it points at; work on the manual, the tests, or the repository gets no entry,
  and the block after `% \fi` holds a package-level feature that has no single
  documented object.  A feature states what it does in the present tense in the
  release that ships it; only a later release says that it now behaves
  differently.  The version and the date
  stay on the first line and only the text wraps.  The date is when the change
  was made — the pull request's date, or the commit's author date when there is
  none (`git log -1 --format=%ad --date=short`) — never the release date, so the
  entries of one version differ and each records when it happened.  `date` in
  `build.lua` is the release date, chosen at release time; it may not be earlier
  than the latest entry of the newest version, which is what
  `scripts/check-docs.sh` enforces.  A release therefore edits `build.lua`'s
  `date` and nothing else in the sources: re-dating the entries to the release
  day erases when each change was made.
  Commands are `\cs{…}`, keys
  `\keys{…}`, packages `\pkg{…}`, files `\file{…}`, environments `\env{…}`,
  other literals `\texttt{…}`, and the two argument forms `\oarg{…}` and
  `\marg{…}`; a bracketed option list is written `\cs{cmd}|[key = …]|` so
  that it stays one code span.  Those are the rules of the extractor maintained
  in `myhsia/docext`, which ships as `docext-extract-changes.lua` in the
  `docext` package; it understands `\keys`, `\oarg` and `\marg`, which
  ctex-kit's original does not.  The line is documentation:
  written inside `macrocode`, DocStrip copies it into the derived file.
- **New options must reach the settings snapshot.**  A key that describes how
  text is set needs an entry in `DEFAULT_SETTINGS`, a parameter of
  `LuaCJK.new_settings`, a field in the signature string, an argument in
  `\@@_settings_push:`, and a read through `settings_of(node)` in Lua.
  Skipping any of the five makes the option global, which contradicts the
  documented grouping.
- **A boundary takes the snapshot of the CJK character it touches.**  The
  glue the boundary inserts is the CJK text's, so `boundary_settings` reads the
  CJK side rather than the previous node: a Latin run set smaller or larger
  keeps the `CJKecglue` of the surrounding text on both of its sides, and only
  the CJK side's own size may change it (`settingsscope01`).  Taking the
  previous node's snapshot instead gave the run's own size on the side it
  stood on.
- **A zero length is a length.**  An option whose documented type is
  `length, false` keeps its off state outside the length, in a `_given_`
  boolean beside the `\dim`, because the settings snapshot carries a number
  and `0` would otherwise be indistinguishable from `false`; the Lua side
  then tests the pushed value for truth instead of comparing it.  `PunctWidth`
  and `PunctBoundWidth` are the two that carry one, and `\LuaCJKsetwidth`
  already accepts `0pt` for a single mark.
- **An explicit space is marked at the TeX level.**  A space the document
  writes with `\ ` or `~` and a space from the source reach the spacing pass as
  the same `spaceskip` glue with the same dimensions, so no node comparison can
  tell them apart; `\ ` and `\nobreakspace` therefore set the
  `explicit_space` attribute around the control space, and `handle_source_space`
  leaves a marked glue as it stands.  The space is not written as a space
  token, which TeX ignores in vertical and math mode; the control space is a
  spacer, so `\ ` also begins a paragraph and keeps its space in a formula
  (`tex_space:D`).  Both are protected, which is what keeps
  an `\edef` or a `\write` carrying one token, and `\space` is deliberately not
  marked, because it is the form messages use and it has to expand.  The
  aliasing restores the catcode of the space inside a group, since `expl3`
  ignores a space and a control space cannot be written in its syntax.
  `\textbf` and the other text font commands move the glue across the italic
  correction: LaTeX's `\maybe@ic` calls `\sw@slant`, which saves `\lastskip`,
  unskips it, and re-adds it with `\hskip`, so the new node loses the mark.
  `\@@_sw_slant:` replaces that macro and asks Lua whether the removed glue
  carried the attribute, then puts the new glue inside the attribute group only
  when it did; an explicit space therefore keeps its advance in front of `\textbf`
  while a source space still becomes the inter-character glue (`boundary03`).
  A whatsit, a mark, an insertion, or an adjustment between the space and the
  next character is passed over, so the color change `\textcolor` inserts does
  not hide the space: it stays the boundary, and no second glue joins it
  (`boundary03`).  A penalty that prohibits the break is passed over as well,
  so a source space behind a run of text-free nodes and that penalty is still
  the boundary: the space becomes the glue and the penalty moves in front of
  it, where it still forbids the break the glue offers, so the inline anchor
  `hyperref` writes for `\hypertarget` no longer doubles the `CJKecglue` in
  front of it (`boundary03`).  A smaller penalty prices the break and a
  discretionary is opaque, so each of the two ends the search.
- **A node of no advance does not end a run, so a space beside it is the
  boundary's space.**  `skippable` is `transparent_node` plus a box that
  `box_visible` rejects; `handle_boundary` walks back over it to the glue in
  front, retimes that glue, and splices nothing behind the box, and
  `collapse_earlier_spaces` zeroes the advance of a source space that another
  one stands in front of, so two spaces around such a box are one space — an
  explicit `\ ` or `~` keeps its own.  `中 \mbox{} 文` is therefore spaced as
  `中文`, and an empty box adds no `CJKglue` of its own (`boundary03`).  A
  penalty that prohibits the break is passed over by the same walk, so
  `中 \hypertarget{a}{} 文` and `中 \phantomsection{} 文` keep one boundary
  rather than leaving a second space; a priced penalty ends the walk
  (`boundary01`).
- **A width-only rule is a Latin atom, and an inline listing is one beside a
  box of no advance.**  `listings` sets `\lstinline` as a zero-width box with a
  rule that carries the width of the code (`height` and `depth` zero), so
  `class_of_node` reading such a rule as Latin spaces the listing from the CJK
  text around it as the same code in `\texttt` is spaced; without that class
  the boundary pass looks through to the surrounding CJK glyphs, and the right
  source space becomes a zero-width `CJKglue` (`listings01`).  A frame rule
  has height or depth and stays part of its box, so `\fbox{甲}` keeps its width
  (`boundary04`).
- **A skip of an em or more at a box edge leaves the edge empty, and a filling
  glue does so only when the box actually stretches it.**  The edge class reads
  through a kern, a spacing glue narrower than an em, or a rule; a stretched
  filling glue and a skip of an em or more end the text there, so the `\quad`
  inside the section-number box of `\@hangfrom` takes no `CJKecglue` beside
  the title, and `\hbox to 20pt{1\hfil}` leaves its edge without a class, while
  `\mbox{A\hskip4pt}中` still takes it (`boundary01`).  An idle fill with no
  stretch and a fill the box shrinks to zero width, such as the `\hss` of a
  `\scalebox` wrapper, leave no gap and keep the edge class, so `\scalebox`
  takes the glue on both sides like `\mbox` (`boundary01`).
- **Options and `\LuaCJKsetup` share one key path.**  Every key is defined in
  `LuaCJK / options` and read by `\ProcessKeyOptions`, so a new key is a
  package option for free. Do not add a second path or a separate option
  list.  The keys are defined early but the options are read at the end of the
  package, after every helper a key code calls and after the Lua module is
  loaded, because `CJLineBreak` needs the module and the other three — 
  `AutoFallBack`, `CJKmath`, and `PunctFamily` — call helpers of the font
  section; reading them where the key table stands left an undefined control
  sequence in the log and a skipped assignment, so the option acted through
  `\LuaCJKsetup` alone.
- **A CJK math family is built at the text size, not at `\f@size`.**  The
  three style fonts come from `\glb@currsize`, the size LaTeX has installed
  the math fonts for, because `\text` in a formula sets `\f@size` to the
  script size for the `\mathchoice` branches it discards; built there, the
  family would keep that size for the rest of the document.  A fallback font
  used in math is registered as a math family of its own and shares the
  240--255 range with the CJK families, so a document with many of each is
  closer to the sixteen-number limit than its CJK families alone suggest.
- **In math mode the marks shared with Latin are not CJK.**  `is_cjk_math`
  asks `is_cjk` and then refuses the `LATIN_PUNCT` set, so `\ldots` (U+2026),
  `\cdots` (U+22EF), the middle dot, and the quotation marks keep the math
  font in a formula whatever `LatinPunct` says, and a Latin formula raises no
  warning.  A noad the pass leaves alone then has its text font attribute
  dropped, which is the part that is easy to miss: the glyph `mlist_to_hlist`
  builds inherits the attribute, and the text pass (`pre_shaping`) would take
  the mark for CJK text and set it in the CJK text font.  The walk therefore
  runs with `CJKmath` off as well, and an explicit
  `\LuaCJKDeclareCharClass{CJK}` still wins (`cjkmath01`).
- **Boundary detection never wraps the text font commands.**  The boundary is
  read from nodes, not by redefining `\textit` and its siblings, so an
  ungrouped text font command in a math subscript still expands to the group
  the script scanner expects: `$\operatorname{opt}_\textit{mid}(r)$` and every
  `\text…` command compile and measure as their braced form (`mathdefault01`).
  Do not add the command wrapper `xeCJK` uses for its boundary capture.
  For the same reason a nested box or a footnote inside a link reads the same
  as its direct form, since the boundary pass sees the node list after
  `hyperref` inserts the content (`boundary01`).
- **A `\mathchoice` is a `choice` node, and its four branches are math
  lists.**  It is not a noad: `display`, `text`, `script`, and `scriptscript`
  each hold the head of a math list rather than a `sub_mlist` noad, so a walk
  that reads only a nucleus and the four script fields passes it by and the
  branch `\TeX` selects keeps the math font.  Both the rewrite and the
  search for the disabled warning therefore descend into the four branches,
  which is what gives a character in the chosen branch its CJK family and its
  style size (`cjkmath05`).
- **`LoadYinshui` is the base font set, not a per-family default.**  It is on by
  default and acts at `\begin{document}` only when the document declared no CJK
  family at all, so a document that set a font of its own never gets a Yinshui
  face it did not ask for; that is xeCJK's rule, and the baselines of the four
  tests that expect `Unknown CJK family 'zhfs'` depend on it.  What a partial
  declaration needs is a diagnosis, not a merge: a document that declared some
  families but not `\CJKfamilydefault` would set its main text in no CJK font
  at all, so `\@@_ensure_family_default:` warns and uses `\CJKrmdefault` or the
  first declared family, and a document that declared nothing with the option
  off is warned about as well.  Its roman family carries
  `YinshuiSong-Bold.ttf` as its bold face and `YinshuiWenKai-Regular.ttf` as
  its italic face, which is what gives `\emph` and `\itshape` an effect on CJK
  text, and the family is declared twice — as the main family and as `zhsong`
  — so both declarations carry the option.  Each declaration names
  `Extension = .ttf` and the face without one, so the `Extension` of a
  document's global font features (set for its Western fonts) does not change
  the file the Yinshui faces are looked up with; `loadyinshui01` pins a Western
  `\defaultfontfeatures{Extension = .otf}` and `loadyinshui02` a global CJK
  default.  Yinshui Song and Yinshui Hei have
  bold faces of their own, so no fake bold is needed, and WenKai and
  ZhuqueFang have neither bold nor italic.  Yinshui is the base set because
  Fandol was obsoleted on CTAN; the six faces arrive with TeX Live's `yinshui`
  package, the same package the manual already used.
- **The default family is selected when the document starts.**  The hook at
  `\begin{document}` settles `\CJKfamilydefault`: an untouched default follows
  `\familydefault` — `\CJKrmdefault`, `\CJKsfdefault`, or `\CJKttdefault` for
  the matching main family, and `\CJKrmdefault` otherwise — `LoadYinshui`
  declares the Yinshui faces when the preamble declared nothing, a default that
  no family carries is replaced, and `\@@_reset_family:` then selects the
  surviving family.  Without that last step the main text kept whichever family
  the last `\setCJKfamilyfont` had switched to, while `\normalfont` already
  honoured a redefinition; a preamble that writes
  `\renewcommand{\CJKfamilydefault}{\CJKsfdefault}` therefore set the first
  line in Song and every later `\normalfont` in Hei.  The mapping stores a
  token (`\exp_not:N`), so the default follows a later redefinition of
  `\CJKsfdefault` as well.  `familydefault01` pins the chosen default,
  `familydefault02` the redefined `\familydefault`.
- **An entry point that takes a family name expands it.**  `\CJKfamily`,
  `\setCJKfamilyfont`, `\setCJKfallbackfamilyfont`, and the `PunctFamily` key
  pass the name through `\tl_set:Ne`, so a family is named by `\CJKrmdefault`
  and friends; the property key is the expanded name.  An entry point that
  skips the expansion looks the macro up where the name belongs, which no
  family carries: `\CJKfamily` then warns about the macro and keeps the
  previous family, while a `PunctFamily` miss leaves the punctuation in the
  text font and warns once per name from the end of `\begin{document}` on,
  because the preamble may precede the `LoadYinshui` faces.
- **`\CJKfontspec` takes its options before the font name.**  A third optional
  argument would read the bracket the text begins with as its option list and
  swallow it, and the command is used inside the text; the preamble commands
  (`\setCJKmainfont` and its siblings, `\newCJKfontfamily`,
  `\setCJKfallbackfamilyfont`) keep the trailing form, because the text does
  not follow them.  `smoke01` pins the bracket.
- **A value that must survive `\selectfont` lives in a variable of its own.**
  `\@@_update_font:` runs on every `\selectfont`, so it also runs in the middle
  of a font registration, and it spends the scratch variables (`\l_@@_tmpa_tl`
  among them) on the family `PunctFamily` names, on the math family, and on the
  fallback list.  `\CJKfontspec` therefore keeps the name of the family it is
  creating in `\l_@@_new_family_tl`: read back from `\l_@@_tmpa_tl`, that name
  was the punctuation family's internal one, the switch failed with an unknown
  family, and the text kept the face it had (`punctfamily01`).
- **A font selected for the package's own use must not leave `\font@name` at it.**
  `\selectfont` writes `\font@name` with `\xdef`, so the assignment is global:
  a resolution that selects a CJK family inside a group restores the family and
  the size but not that macro, which keeps naming the CJK face.  A package that
  reads `\font@name` afterwards captures the wrong font: `unicode-math` asks it
  which face its `\setmathfont` selected, tests that face for the italic Latin
  slots, does not find them in the CJK font, and leaves the variables at the
  mathcode the format gave them, which is CMMI10.  `\@@_update_font:`,
  `\@@_refresh_fallbacks:`, and the monospaced-font branch of
  `\@@_verb_addon_compute:` therefore save it with `\@@_font_name_save:` and
  put it back globally with `\@@_font_name_restore:`; `mathdefault01` pins both
  the wrong math font and the restored macro.
- **Every font a family builds takes the default features.**  The list is
  built by `\@@_build_features:n`, and the main font, the font of a sub-block
  (`\@@_register_block_fonts:n`) and a fallback font (`\@@_add_fallback:nn`)
  all go through it; a new place that calls `\fontspec_gset_family` has to
  build the list the same way, or `\defaultCJKfontfeatures` silently misses
  that font.  `fontfeatures01` covers the three.
- **A `Baseline` travels on the node, and its key is the declaration.**  The
  value is keyed by the declaring family and the `fontspec` family
  (`\g_@@_font_shift_prop`), never by the font identifier alone, because every
  declaration that supplies the font shares the identifier.
  `\@@_shift_value:nn` evaluates it at the size in force, and
  `\@@_update_font:` writes the scaled points into the `shift` attribute, or
  into `punct_shift` for the family `PunctFamily` names.  The value is computed
  inside the group that selects the font, so `em` follows the family's quad,
  and assigned after it, because a group takes an attribute assignment back:
  that is why it crosses the boundary in `\g_@@_shift_value_tl`.  Carrying it
  on the node is what makes a family selected inside a group move only that
  group's characters, and two declarations of one font keep their own offsets
  in one paragraph (`baselineshift01`).  Lua adds the offset with
  `apply_shift`, which records the addition in the `shifted` attribute: a glyph
  node can be seen by a pass a second time — `\unhbox` of a packed box puts it
  in a list that is packed again — and the record is what stops the offset from
  being added twice (`baselineshift01`).  A fallback font is the exception: it
  is chosen when the text is shaped, so its offset stays in the table
  `M.yoffset`, keyed by identifier and filled by `\@@_push_shift:nnn`;
  `\g_@@_shift_pushed_prop` holds the value Lua has per identifier and the push
  happens only when it changed — a change also clears
  `\g_@@_fallback_pushed_prop`, so a list that shares the instance is resolved
  again.
- **A CJK family is selected in the Unicode encoding.**  `\@@_family_font:n`
  sets `\fontencoding{TU}` before `\fontfamily`, and every place that resolves a
  family's font identifier goes through it: `\@@_update_font:` and its
  punctuation family, the fallback chain, the block fonts, the CJK math family,
  and the width the verbatim addon measures.  `fontspec` declares its families
  under `TU`, so a selection made in whatever encoding the document chose finds
  no such shape, warns `Font shape T1/… undefined`, and falls back to the Latin
  text font: `\usepackage[T1]{fontenc}` then sets every CJK character in the T1
  font and reports it missing, and `pifont`'s `U` encoding does the same inside
  its own group.  Resolve a family in `TU`, never in `\f@encoding`.
  Before `\selectfont` it also checks that the current series and shape have a
  definition in that family: an undefined combination (an icon font's `solid`
  series, or an italic shape the CJK family does not declare) is replaced by
  the same series with `\shapedefault`, then by `\mddefault` with the current
  shape, then by `\mddefault` and `\shapedefault`.  Doing so keeps the NFSS
  resolution on a defined face, so an unrelated `\selectfont` does not make
  LaTeX warn about a CJK family the document is not setting in that style.
- **The CJK font is applied before the text is shaped.**  `M.pre_shaping` is
  installed on luaotfload's `pre_shaping_filter`, so the font is set on the
  glyph in place and the font's own features apply: a combining mark attaches
  to its base (`shaping01`), a variation sequence selects its glyph, and a
  font that joins two em dashes does so on its own, which is why the manual no
  longer lists `PoZheHaoLigature` as absent.  A glyph that is already in the
  font of its family keeps that font, and it takes the `Baseline` offset all
  the same: a document that selects that font itself with `\fontspec` and the
  features that declare it (`Script = CJK`) puts the CJK characters in the
  family's own instance before the pass runs, so the font-change test cannot be
  what decides the shift.  The addition is recorded in the `shifted`
  attribute: luaotfload shapes a line only once, but a glyph node can reach a
  new list through `\unhbox` and be seen again, and the record is what keeps
  its offset from being added twice.
  A Bopomofo tone mark is no CJK character, so `is_tone_mark` sets it in the
  font of the glyph in front of it and copies that glyph's offset, or in the
  family's font when nothing precedes it (`bopomofo01`).
  The character itself goes into the `char` attribute in the same branch, and
  every mark records it as well, whatever font it ends up in: a font lookup may
  replace a glyph with one that has no code point of its own, and the Latin
  font's own lookup turns the ASCII quotes into U+2018–U+201D and the
  apostrophe into U+2019.  `char_of` takes the recorded character back for a
  private-use glyph, so a substitution cannot hide the text from the classes,
  the punctuation tables, or the prohibitions; `typed_char` reads the character
  the shaping pass received, and `mark_of` and `is_cjk_node` take a mark's group
  and its class from it, so an ASCII mark is the mark the document typed
  however the font substituted it, while a CJK mark the document typed keeps
  its group and its class.  A glyph the shaping pass gave a character of its own
  is read as that character everywhere else, so the joined two-em dash and the
  composed kana are what they are (`charclass01`, `latinpunct03`).
  What shaping leaves of a joiner, a variation selector, or a CJK character
  the font does not have is removed by `drop_orphans` before the spacing pass;
  it consults `missing_chars`, filled by `pre_shaping`, so the box a document
  with no CJK font shows stays (`loadyinshui03`).  A luaotfload without the
  callback keeps the previous path in full — `rewrite_fonts` through
  `copy_glyph` after shaping, with the same `apply_shift` in front of the
  copy, and every zero-width character removed at the
  input — and no test reaches it, because a callback type cannot be taken out
  of a live callback list; check that path by hand with a probe against an
  unpacked copy whose `M.shaping` is forced to `false`.
- **A drawn pattern is colored inside its own drawing.**  The ink of the wave
  and the slash is stroked by `l3draw`, which uses the color `l3color` holds,
  so `luacolor`'s attribute never reaches it; an attribute on a leader box whose
  content is a drawing only leaks, because `luacolor` writes the color in front
  of the repeated box and finds no node after it that carries an attribute to
  restore the previous one.  The type is built without `\luaul_apply_color:`,
  and the drawing writes the operations it reads from `\current@color` — the
  resolved `format`, or the color of the text — right after `\draw_begin:`,
  expanded when the box is built, because a literal expands its payload at
  shipout, when the variable belongs to another call.  `fntefcolor01` pins the
  literal in the box and the attribute of the leaders glue.
- **An inserted node carries the attributes both neighbours carry.**  Glue and
  kern nodes the spacing pass inserts are created after TeX attached the
  attributes, and a package that marks a span with one (`lua-ul`) ends the span
  at a node without it.  The node therefore takes only what the two characters
  share, which is `inherit_common_attributes(...)`: inside a decoration both
  sides carry it and the span stays whole, at its edge only one does and the
  decoration stops at the last character it covers.  Inheriting from the
  character in front alone took `\CJKunderline`'s rule over the `CJKecglue`
  behind its argument, which covered the inter-script space of
  `中\CJKunderline{ABC}文` (`decoration01`).  The comparison runs over the
  numbers registered in `luatexbase.attributes`, because a node's attribute list
  cannot be enumerated through the interface; this package's own attributes keep
  following the character in front, since they describe how the text is set.
- **A pass runs again on every box that holds the list.**  `hpack_filter` walks
  a list each time a box is packed from it, so a pass that inserts nodes must
  recognise its own work and leave it alone; the `inserted` attribute is that
  record, and `apply_kinsoku`, `apply_check_single`, and `apply_fixed_widths`
  each read it.  Without the check a fixed-width style gives a mark a second
  compensating kern in a table cell or a parbox, which squeezes the text.
- **The letterspacing callback is installed late, so a second pass orders its
  kern.**  \keys{LetterSpace} and \texttt{KernFactor} are \pkg{luaotfload} font
  features, and \pkg{luaotfload} installs its \texttt{pre\_linebreak\_filter}
  callback when the first letterspaced font is *defined*, which is after
  \pkg{LuaCJK} installed its own pass; its kern node therefore stands behind the
  \keys{CJKglue}.  \TeX\ keeps a kern that follows the glue of a break, so the
  next line began with the letterspacing and was indented, while \pkg{xeCJK}
  sets no such node.  `letterspace_order` moves a kern of a letterspaced font in
  front of the glue it follows, and `place_letterspace` re-appends that pass at
  |\begin{document}| and at the end of every font declaration, so it runs after
  \pkg{luaotfload}'s callback; a \cs{CJKfontspec} in the middle of the document
  reaches the same hook (`letterspace01`).
- **A hang is bracketed at a glue break, and the boundaries without a glue are
  bracketed by hand.**  `hang_bounds` adds the hang to the glue a line breaks
  at, which covers every wrapped line; the first line of a paragraph and a line
  that `\\` forces begin with no glue, so the rule that shifts the line goes in
  front of the opening mark itself, or after the `-10000` penalty of the forced
  break.  The rule stands directly in front of the mark and behind everything
  the break discards, never at the break itself: `next_visible` returns the node
  in front of the one it finds, because `\TeX` drops a line's head only while it
  is glue, kern or penalty, so a rule written in front of a leading `\hspace`
  keeps that space and the line starts its width further in (`hang01`).
  The indentation in front of a paragraph is an empty box of the width
  of `\parindent`, not a glue, and the first line of a list item begins with the
  label box, which the list follows with a penalty of zero, so `head_lead` walks
  over both with the whatsit and local-paragraph nodes and over a penalty that
  does not force a break.  The walk stops at the first box that carries text of
  the paragraph, and that box is the head: the mark at its edge is read the way
  a break reads it, so `\mbox` around the opening mark of a paragraph leaves the
  blank in the indentation instead of carrying it inside the line.  A mark
  inside a box hangs only when nothing inked stands between it and the edge of
  that box: `last_punct` and `first_punct` report that with the mark they find,
  and a frame rule or another character there ends the line at the box's own
  edge, so `\fbox` and `\framebox` keep their frame on the alignment edge while
  an `\mbox` that ends at the mark still hangs its blank as plain text does
  (`hang01`).  A mark whose path crosses a vertical box is not hung on the
  outer line: the block has lines of its own and its inner line hangs the mark
  there, so `\fbox` built by `xcolor` (content box then an overlaid frame
  sibling) keeps its frame on the measure even though `first_punct` never sees
  the later frame rule, and nested `\parbox` boxes no longer compound the hang
  of their first line at each outer level (`hang02`).  A closing mark hangs
  before a line the document forces a break at as well, where the glue of an
  ordinary break is absent: the rule goes between the mark's last node and the
  `-10000` penalty, while the opening mark after the penalty still hangs only
  when `\leftskip` is finite.  Those opening rules are skipped when `\leftskip`
  carries a fill: a centered or flush-right paragraph starts its lines at the
  centering position rather than at the edge of the measure, so the rule would
  move the whole line instead of leaving the blank in a margin that is not
  there.  The hang at a break stays in every case, because the line breaker
  has already counted it when it decides that the mark fits, and it is what
  keeps the ink of a line end on the right edge there.  The last line is the
  fourth boundary: no glue ends it, so the bare rule goes behind the last mark
  when either `\leftskip` or `\rightskip` carries a fill.  A centered or
  flush-right paragraph then keeps its last ink on the alignment edge, and a
  ragged-right paragraph counts the hang in its last line's width so a closing
  mark fits there as it does at an ordinary break; a justified paragraph is
  left alone, where the trailing fill would absorb the rule (`hang01`).
- **A Type 2 charstring number belongs to the charstring that holds it.**
  `cff_box` hands the charstring being interpreted to the number reader,
  because a subroutine carries its own operands; read from the outer
  charstring, a glyph that calls a global subroutine runs off the end of the
  wrong string (Latin Modern's quotation marks did, and stopped the run).  The
  deprecated `255` form carries four bytes and is read in full.
- **A Type 2 curve takes four operands.**  `cff_box` reads `hhcurveto`,
  `vvcurveto`, `hvcurveto`, and `vhcurveto` the way the specification defines
  them: four operands per curve, the alternating pair starting on the axis the
  operator's name gives, and the single operand of a four-plus-one run closing
  the last curve on the other axis.  Read three operands per curve, a mark
  whose charstring is drawn that way measured its neighbour's blank: the
  opening double quotation mark of FandolSong stood 1.8pt in the margin
  while its font had 0.6em of blank.  The suite no longer sets its text in
  Fandol, but the reader still serves the CFF fonts a document may name, and
  the TrueType `glyf` branch beside it reads the ten-byte header's bbox.
- **Suspension is the verbatim hook.**  `\LuaCJKdisable` and `\LuaCJKenable`
  set the `disabled` attribute, which every pass that adjusts checks per node;
  `\verb`, `verbatim`, `fancyvrb`, and `lstlisting` are already wired to it.
  A new verbatim-like environment joins that list, or its content is adjusted.
  The font is not an adjustment: `pre_shaping` and the math pass read the
  character whatever the attribute holds, so a suspended run still takes the
  CJK font, in a formula as in the text.  That is what keeps the subscript of a
  `mathescape` formula set, since `LuaCJK-listings` suspends the whole of a
  listing from its `OutputBox` hook (`listings04`, `disable01`).
  Suspension leaves the material's interior alone, not its edge: the boundary
  beside a suspended run takes the glue its two classes give, so `\verb|…|`
  beside a CJK character is spaced exactly as `\texttt` is and `Verb = false`
  changes only what is inside (`verb02`).  `boundary_spec` is the single
  decision the ordinary boundary and that edge share.  A source space beside
  the run is the boundary itself: `handle_boundary` walks back over the box of
  no advance in front of it and converts that glue once, so `\verb` behind a
  space takes one space, not a second `CJKecglue` beside it, and `xCJKecglue`
  retimes both edges (`verb02`).  A mark that may not
  begin or end a line gets the zero-width glue of a mark or none at all,
  because the kinsoku pass skips a break that involves suspended material, so
  the prohibition is applied when the glue is inserted.
  `\LuaCJKVerbAddon` is the one command that clears the attribute inside its own
  group, because the gap it computes is inserted by the spacing pass and a
  suspended node is skipped; it reads the value it found into
  `\l_@@_verb_saved_disabled_int` first, and `\LuaCJKOffVerbAddon` restores it.
  Without that, the addon does nothing in the default verbatim mode, where the
  environment hook has already suspended the material (`verbaddon02`).
  fancyvrb selects `\verbatim@font` nowhere, so its commands were reached by
  neither hook until `\@@_fv_prep_hook:` was prepended to its shared
  `\FV@FormattingPrep`: the inline `\Verb` and `\UseVerb` follow `\verb`'s rule
  and the blocks the environments' rule, told apart by
  `\l_@@_verbatim_block_bool`, which the environment hooks and
  `\FV@UseVerbatim` set.  Neither inline command can be wrapped to mark itself:
  a token after `\Verb` is scanned into its text, and `\FVC@Verb` ends its group
  from inside the box it sets (`fancyvrb01`, `fancyvrb02`).
- **An attribute assignment ends where the scanner stops, not where the command
  ends.**  `\g_@@_disabled_attr = 1` is followed by whatever the document writes
  next, so a digit there continues the value: `A{\LuaCJKdisable 12}B` assigned
  `112` and set `AB`, and `listings` with `columns = fullflexible` lost the first
  number of a line because its `OutputBox` hook puts the word block straight
  behind the command (issue #219).  `\scan_stop:` is what ends the value, as it
  already did for `\g_@@_explicit_space_attr`, and every command that sets an
  attribute and can be followed by text needs it: `\LuaCJKdisable`,
  `\LuaCJKenable`, and the span identifier of `\LuaCJKnobreak`, whose argument
  follows the assignment at once (`disable01`, `nobreak01`, `listings01`).
- **A rule decoration adjusts `lua-ul`, it does not draw.**  `lua-ul` emits a
  leaders glue of width *w*, stretch *st*, and shrink *sh*, followed by a glue
  of width *-w*, stretch *-st*, and shrink *-sh*; the adjustment replaces the
  leaders with kerns and shorter leaders whose widths, stretches, and shrinks
  still add up to *w*, *st*, and *sh*.  Dropping the stretch leaves the line
  with the negative half of the pair, which moves every other word in it, so a
  rule-based decoration must keep the whole invariant.  A piece whose leader
  box holds nothing but one rule gets a rule of zero width, which `\leaders`
  fills to the width of the glue.
- **A piece of a rule takes the stretch and the shrink of the text it
  covers.**  `lua-ul` books the whole span's dimensions on the leaders glue,
  and a share by width (`stretch * piece_width / w`) is right only where every
  glue of the span stretches alike: a `\hfill` holds all of the stretch at the
  fill order, so the share put half of it into a piece of ordinary text and
  drew that piece's rule into the blank while the text beside it stayed bare
  (`decoration01`, the `\hfill` test).  `piece_dims` sums the dimensions of
  the nodes of one interval per order, and a piece carries the order its own
  text asks for, so \TeX\ sets it with the ratio that text gets.  A glue of no
  width is the boundary in front of a character and is counted once, by the
  interval that ends where it stands, unless it stands at the end of the span,
  where it belongs to the text after the span.  The last piece of the pair's
  order takes the rounding residue.
- **`skip` reads a character with the font of its glyph.**  A code point below
  U+0100 in a legacy font is a slot, not a character: the arrow of a formula
  is slot 0x21 of `cmsy10`, and a classification by the code point alone reads
  it as an exclamation mark and cuts it out of the rule (`decoration01`, the
  math test).  `kind` passes the font on to `LuaCJK.punct_class`, which asks
  `is_slot`; every caller that has a glyph has to do the same.
- **A decoration's underline type keeps the color, the font size, and the
  settings entry it was built with.**  `luacolor` colors a rule by attribute,
  and `lua-ul` puts the attributes of the built box on every leader it inserts,
  so a type cached by geometry alone keeps the color of the first call.
  The cache key therefore carries the color — the operations that
  `\luaul_context_color:` holds after `\luaul_set_color:n`, which is what
  `lua-ul` puts in the context of its own type, when `format` is set, otherwise
  the value of `luacolor`'s attribute, which is the color of the surrounding
  text — the font size, because `lua-ul` scans the pattern box once per type, so
  a pattern written in `em` units would otherwise keep the size of the first
  call, and the settings key.  The key holds the
  resolved operations and not the name the document wrote, because a name can
  be redefined: `\colorlet{mark}{blue}` after `red` must build a second type.
  The settings key is what identifies the call: the pass reads a pair's entry
  from the attribute list of its own leaders glue, since the text under the pair
  carries the innermost decoration's entry, so two calls with different
  `subtract`, `skip`, `hidden`, or dots must not share a type.  Two calls that
  set a decoration the same way share both the entry and the type.
  The `lua-ul` context is the constant `LuaCJKfntef`: the type name already
  carries a counter, while a context that expands again at use time rebuilds
  the type with whatever color is current then.
- **Color placed inside a decoration covers every character.**  `lua-ul`
  keeps the text of a decoration inline under `luacolor`'s attribute, unlike
  `ulem`'s segment boxes, so `\CJKunderwave{\textcolor{red}{红字}}` and
  `\CJKunderline{\textcolor{red}{红字}}` color both characters while the rule
  or wave stays black; `format` colors the ink and `textformat` colors the
  text (`fntefcolor01`).
- **A span is measured with a nested decoration stepped over.**  `lua-ul`
  inserts the pair of an inner decoration inside the span of the outer one, and
  the leaders glue and the glue that gives its width back cancel, so the walks
  that measure a span (`segments`, `insert_dots`, `hide_text`) step over the two
  nodes at once.  Counting the leaders glue alone ended the walk at the first
  nested decoration, so an outer `\CJKunderdot` found no character to dot and a
  `\CJKunderline[hidden]` hid nothing; `hide_text` drops a nested pair whole when
  it belongs to another call, whose ink the hidden span covers, and keeps one
  that carries the same settings entry — the second line of a double rule — so
  `\CJKunderdblline[hidden]` keeps both of its lines.
  A hidden span also covers the nodes of no advance at its end, which the width
  of the pair cannot count: past that width the walk goes on over a node that
  carries the call's settings entry or continues the `lua-ul` span of the last
  character, so the ink of an `\llap`, an `\rlap`, or a `\clap` inside the
  argument is hidden like the text around it, while an overlay after the
  argument keeps its ink.
- **A discretionary is measured by its no-break branch and hidden in every
  branch.**  A `disc` node has no `width` field; its advance is the sum of the
  `replace` list it puts on the page when no break occurs, so `node_width` reads
  that list (`pre` is the end of the line, `post` the start of the next) and the
  walks that measure a span count the ligature or hyphenated text it holds.
  `hidden` empties all three branches through `hide_list`, and the greatest
  height and depth of their glyphs joins the rule that keeps the span's
  dimensions.  Without the width a hidden Latin word such as `office`, whose
  hyphenation discretionary carries the ffi ligature in `replace`, kept that
  glyph and ran past the end of its span into the text after it
  (`decoration01`).
- **A drawn decoration stays out of the line metrics.**  The wave and the
  xout slash are built at use time in
  `\l_@@_fntef_pattern_box`, which is then set to zero height and depth.
  `l3draw` sizes a box by the stroked bounding box, one stroke width wider than
  the path, and places it by its bottom edge, so the period is forced with
  `\hbox to .5em` plus `\hss` and a path below the baseline is lowered again
  with `\raise`. Without the zeroed box a decoration opens up every decorated
  line.
- **A decoration places its ink, and a group of them shares one band.**
  The ink of a rule, a double line, a strike-out, a symbol or the emphasis dots
  is a rule or a box the pass can measure, so `ink_of` and `ink_bounds` report
  its canonical top and its bottom below the baseline; the dots carry that
  geometry in their entry, because their ink is written into the text.  With
  `commute` off the inks of one group of nested decorations are packed into the
  band their canonical positions make — top is the shallowest top, bottom the
  deepest bottom, grown to the sum of the heights when they do not fit — in
  nesting order from the top, the leftover shared as equal gaps.  The two
  writings then occupy one band and differ only in order, and a `depth` deeper
  than the group's shallowest ink is overridden, which is the price of that
  symmetry.  The spans are intervals of one list and not brackets, so `collect`
  keeps the ones still open with the width at which each ends and builds a tree
  of frames, `place` packs one group, and the walk that writes the list reads
  each frame's offset.  The frame of a pair is found by its position in that
  tree, never by using the node as a table key: the userdata LuaTeX hands out
  for one node is not stable, and a lookup keyed by it silently returns nil.
  A shifted ink is written in the rule's height and depth, in a leader box's
  `shift` (positive downwards), or in the box of the dots.  A group whose
  outermost decoration leaves `commute` alone is not packed at all, so a
  document that never sets the key pays one walk over its spans and nothing
  else.  A drawing — the wave, the slash — reaches the page as PDF literals, so
  the nodes do not say where its ink is: it has no canonical interval, takes no
  part in the packing, and keeps its position.  A decoration written inside a
  box is in the box's own list, where the decoration around it cannot be seen,
  so its ink does not move either: the manual tells the reader to box the text
  rather than the decoration.
- **The emphasis dots put their ink in the text.**  A leaders pattern cannot
  follow a character when the inter-character glue stretches and cannot skip
  Latin, so `\CJKunderdot` gives its pair an empty leader box and the pass
  writes one dot behind each CJK character: a zero-width box holding the dot
  shifted by the `depth` key below the em box bottom, with a kern of half the
  advance and half the dot, so the ink is centred and the line keeps its width
  and leading.  A character that the span holds inside a box is dotted as well,
  and the box is entered with the bounds of the whole span, because `subtract`
  and the centre are measured from the start of the span and not from the start
  of the box.  A dot the pass writes carries `LuaCJKfntef.dot`, which is how a
  box that is packed twice is not dotted twice, and it copies the attributes of
  its character, so the dots take the color of their text; `format` replaces
  `luacolor`'s attribute value with the one the TeX side resolved, because a
  rule is colored by attribute.
- **A repeated pattern is written copy by copy by the pass, never repeated by
  `\leaders` and never spread by `\xleaders`.**  `\TeX` repeats only whole
  copies of a leader box, and it aligns them at the left edge of the enclosing
  box rather than at the left edge of the glue, drawing only a copy that lies
  wholly inside the glue: a span that is not a whole number of periods loses one
  at one end, which is what a wave showed whose span ended in the middle of a
  stretched line, and a one-em symbol of an indented character lost every copy,
  because its span began half a cell off that grid.  `\xleaders` is no help
  either: it divides the remainder into glue between two copies, and since a butt
  cap ends where its path ends, every gap is a hole in the stroke as wide as the
  stroke itself.  The `pre_append_to_vlist_filter` pass therefore divides the
  piece into `round(w / period)` whole cells and writes one copy of the leader
  box per cell at `floor(w / k)`, then a kern of the remainder, in place of the
  leaders glue.  Three details make that exact for a drawing: the width is read
  from the line's `glue_set` **and** `glue_sign`, because `glue_set` stays
  positive on a shrunk line; the ink of the copy is painted inside a scope scaled
  horizontally to the cell, because the drawing's period is one em and the cell
  is not; and the closing literal carries `Q` plus `1 0 0 1 <period> 0 cm`,
  because a `q … Q` around the content rewinds the point the backend advances
  from TeX's own bookkeeping.  A copy also drops l3draw's record of the
  drawing's origin, a box of no width that holds nothing but whatsits: every
  copy would record the same label, and the manual then reports `multiply
  defined`.  A symbol is a glyph, which does not scale, so its copy keeps its
  size and is centred in its cell by a kern instead, and that is what
  `\CJKunderanysymbol`, `\CJKunderanyline` and the `symbol` of the wave and the
  dots get.  A leader that is a rule, or a box that reduces to one solid rule, is
  left to `\leaders`, which fills it to the whole width of the glue; the dots
  keep the leader box of no ink they were given; and a box that never reaches a
  vertical list, such as `\hbox to`, keeps the plain `\leaders` remainder.  The
  wave's period is one em and its amplitude a quarter em.
- **A decoration symbol is not text the reader should copy.**  The glyphs of
  `\CJKunderanysymbol` and of the `symbol` key are wrapped in an
  `ActualText` marked-content sequence whose replacement is `U+200B`; readers
  drop it from the text they extract and select.  `selectable = true` opts out.
  The wrapper is a `pdf_literal` inside the leader box, not a change to the
  body.  Do not try to clone the font instead: a cloned font used in a
  `\leaders` box aborts LuaTeX at shipout.
- **Tagging is document-driven.**  The package never loads `tagpdf`; it checks
  for `\tag_*` and `\tagpdfpara*` with `\cs_if_exist:NT` and does nothing when
  tagging is off.  The manual driver declares
  `\DocumentMetadata{tagging=on}` and loads `latex-lab-testphase-l3doc`.
- **`CJKfilltwosides` is a `minipage`.**  The environment sets its body in
  `\minipage[position]{width}` inside a group that gives the inter-character
  glue an infinite stretch, and a width of zero or less passes `\linewidth`.
  The body is therefore a parbox whose settings the kernel keeps: `\parindent`
  and `\parskip` are zero, so a paragraph after a paragraph break starts at the
  left edge of the box and is filled like the first; the leading is the
  document's own, which an enclosing alignment would otherwise replace with
  `\lineskip`; `\textwidth` and `\columnwidth` follow the width; the list depth
  restarts; and `\\` is `\@normalcr`, so a cell of a table can hold the
  environment.  A `\footnote` inside is set at the bottom of the box, below the
  rule, and numbered with the box's own counter.  Do not go back to a
  hand-rolled `\vbox`: an insert in a vertical box is discarded at shipout, so
  the note disappears, and every one of those settings would have to be copied
  from the kernel.  The box leaves vertical mode through `\leavevmode`, so the
  text after the environment continues on its line, and a space after `\end` is
  ignored through `\ignorespacesafterend`, as `xeCJK` ignores it.  Under
  tagging, `latex-lab`'s minipage module owns the structure — it ends the
  paragraph around the box, opens a `text-minipage` for the body, and reopens
  the paragraph after it — so the package opens no MC of its own and leaves the
  paragraph hooks alone.
- **The selection rectangle is not ours.**  A PDF reader derives its height
  from the font's `hhea` ascent and descent.  For Yinshui Song that is
  1.437em, so the reader's box is taller than the 1em square even though the
  highlight is correct.  Tagging does not change this; do not add code that
  tries to make the selection square.
- **Three Lua modules, one module table.**  `LuaCJK.lua` only loads the core;
  `LuaCJK-core.lua` owns the load-time state and the passes;
  `LuaCJKfntef.lua` owns the decoration settings, may read what the core
  publishes (`LuaCJK.punct_class`), and must not redefine core behavior.
- **No narration in the Lua code.**  What a function or a pass does is prose in
  the dtx, above its `macrocode` chunk, so it reaches the manual; only a
  comment that explains one expression (a magic number, an invariant) stays as
  a Lua comment. The license header of the three modules comes from
  `\declarepreamble` in `LuaCJK.ins`, not from the dtx body. The license block
  and the file list therefore appear twice in the `.ins`, once under `%%` for
  the TeX files and once under `--` for the modules: `\declarepreamble` bakes
  `\MetaPrefix` into the text when it is declared, so the two cannot share one
  declaration, and a file added to the list is added in both copies.
- **`l3doc` bookkeeping.**  Follow the global `repo-rules` section "l3doc source
  style": `macrocode` is `%` plus exactly four spaces, every other documentation
  line is `%` plus one space, internal objects are `[int]`, and entries are
  separated by a blank `%` line. A `variable` whose name is a Lua identifier
  (dots, underscores) must carry `[int]`, or the PDF reports an undefined
  reference. Environments documented with `\begin{environment}{...}` in the
  user part must use `environment`, not `macro`, in the implementation part.
- **Fixed names are braces, not metavariables.**  In a `syntax` block
  `\tn{begin}\{document\}`, not `\tn{begin}\marg{document}` (which prints
  `{⟨document⟩}`); `\marg*` and `\oarg*` do not exist in this `l3doc`.  In
  running prose the same thing is one code span, `|\begin{document}|`, because
  the escaped braces would come out in the text font. `\file` takes plain text only,
  so keep `\meta` outside it. Every line of a `quote` but the last ends
  with `\\`.
- **Check the markup before committing.**  Two greps catch nearly everything:

  ```bash
  grep -nE '^%[ ]{0,3}\\(begin|end)\{macrocode\}' LuaCJK.dtx   # must be empty
  grep -c 'Reference `doc' build/doc/LuaCJK.log                      # must be 0
  ```

  The second reads a log a doc build leaves, so it applies when one exists:
  CI's, downloaded from the failing run, or else a local run made for that
  purpose.
- **Line breaks in prose.**  Start a sentence on a new line, and break a long
  sentence at a comma, semicolon, or colon rather than mid-phrase.  The line
  count of a paragraph and its width do not change; only the break points move.
  Code, `syntax` blocks, `quote` blocks, tables, and the braced variable lists
  (the `{ … }` after `\begin{variable}`) are left alone.
- **Spacing in prose.**  One space after a sentence-ending full stop, question
  mark, or exclamation mark, and no trailing space at the end of a line. TeX
  collapses runs of spaces and breaks lines itself, so neither controls the
  output; alignment padding in code, `syntax` blocks, docstrip tables, and
  license boxes stays as it is.
- **The package names itself.**  In prose the package is `\pkg{LuaCJK}`, like
  every other package it mentions; a file name is `\file{…}`, and a Lua field
  such as `LuaCJK.settings` is not marked at all.  The `\changes` entries
  follow the same rule, so the generated changelog carries the markup too.
- **Key names.**  An option name in running text is `\keys{name}`, not
  `\texttt{name}`, even outside a `keyval` environment. Inside one it appends
  `=`, so a cross-reference inside a `keyval` description stays `\texttt`.
- **Demos.**  A command without arguments gets no `syntax` block; a command with a
  visible effect gets a `codemo`. In a demo, parallel commands align their
  arguments, a command is not split from the text it affects, and font options
  come before the font name, with the break between the two arguments: the
  option list closes the line and `{font}` opens the next, so a family command
  reads `\setCJKfamilyfont{fam}[options]` then `{font}`.  A length in code drops
  the leading zero (`.3em`) while the prose keeps it (`0.3em`), and a
  line-ending `%` stays only where the space it removes would show in the demo's
  result.  Align a `syntax` continuation with `\` plus spaces, not `\phantom`.
  Three constraints come from `docext` and `l3doc` rather than
  from the package: the box is sized by the number of *source* lines, so the
  output must not have more lines than the body (let a decorated line wrap
  instead of adding a `\parbox`); a setting that is read at line breaking
  (`\LuaCJKDeclareCharClass`, `\LuaCJKDeclarePunctClass`,
  `\LuaCJKEditPunctStyle`, `\normalspacedchars`) applies to the whole
  paragraph, so a comparison needs `\par` and not `\\`; and `"` is active in
  `l3doc` and starts `\verb`, so a range list is shown without its optional
  leading quote. Keep a code line within about 40 monospace characters, or the
  left panel is overfull. The panel height and that width are `docext`'s
  business, not this package's: `../docext/AGENTS.md` states them canonically,
  and the two sentences above are only what a demo writer has to obey.
  A demo that covers a glyph takes its geometry from
  `\LuaCJKemdescent` and `1em`, never from the ink: the em box is the one-em
  square a reader selects, while the ink sits some way inside it, by a
  different amount vertically and horizontally. Quote the two bearings
  separately when a number is needed, and do not hard-code them here — they
  belong to the font, not to the package.
- **The manual describes the package, not the repository.**  No `.lvt` files,
  CI, build commands, or script names in the documentation part: how the
  package is tested and released belongs in this guide, and the principle
  behind an interface belongs in the implementation section, not next to the
  user instruction.
- **The user part has a fixed shape, in both languages.**  Five sections
  (Introduction, Loading, Fonts, Text layout, Comparison with xeCJK) followed
  by the appendix Implementation; `Fonts` carries six subsections and
  `Text layout` six, and no section is left with a single subdivision.  A new
  feature joins the theme it belongs to instead of opening a section of its
  own; the `ctex` material stays in Loading, and the decoration commands end
  the Text layout section.  The Chinese part repeats the shape exactly, with
  the translated titles (简介, 加载, 字体, 文本排版, 与 `xeCJK` 的比较).
- **`\LuaCJKsetup` gets one sentence.**  Its `function` entry states the
  syntax and that the keys are documented in the following sections; the two
  groups (per-node settings and global or load-time keys) are explained
  outside the environment, and every key is listed once, in the subsection
  that describes it.  A key added to a group in that introduction is a
  second place to forget, so the group lists stay short.
- **Documentation literals.**  Write code points (`U+2018`) rather than the
  characters themselves when the prose would otherwise need a font the manual
  does not set.
- **Demo grouping is not containment.**  A demo that declares fonts or char
  classes is grouped, and the `\begingroup`/`\endgroup` pair goes *outside*
  `codemo` so the reader does not see it; but the group holds only local
  settings.  `\setCJKmainfont` re-registers the family named by
  `\CJKrmdefault` for the rest of the document, and `AutoFakeBold` and
  `AutoFakeSlant` are global by design, so the driver defines the manual's own
  setup as `\LuaCJKdocsetup` and runs it again through the
  `env/codemo/after` hook.  A new global command used in a demo joins that
  command, or the headings after the demo lose their real bold face.

## Workflows

```bash
# the local loop: seconds to a minute
l3build unpack          # ~5 s, regenerates the derived files
l3build check <name>    # one test, the first thing to run after a change
l3build save <name>     # rewrite one baseline after an intended change
l3build changelog       # ~2 s, CHANGELOG.md from the dtx \changes entries
bash scripts/check-docs.sh             # ~1 s, the guide facts against the code
bash scripts/triage-issues.sh          # ~1 s, open issues with no subsystem label
bash scripts/triage-issues.sh --explain  # what the table suggests for every issue
bash scripts/session-check.sh          # ~3 s, the declared session check
texlua scripts/check-charclass.lua     # ~1 s, the CJK range table against Scripts.txt
texlua scripts/check-bilingual.lua     # ~1 s, the two documentation languages

# CI, on every push: the full suite, the manual and the ctex integrations
l3build check           # ~3 min, 94 tests, both test runs
l3build doc             # ~2 min, tagged manual, needs latex-lab and tagpdf
bash scripts/ctex-subset.sh            # ~3 min, needs ../ctex-kit or network
bash scripts/ctex-subset.sh --skip-unpack
l3build ctex-manual     # ~4 min, the ctex manual with the engine, needs network
l3build install-guide   # ~2 min, the install-latex-guide-zh-cn manual, needs network

# release time only
l3build tag             # syncs \GetIdInfo with build.lua's version and date
l3build ctan            # ~5 min, check + doc, then both release archives
l3build upload --dry-run  # validates the CTAN form, publishes nothing
```

The three groups are not interchangeable: the first is how a change is verified here,
the second is what CI decides on every push, and the third runs once per release.
A full `l3build check` joins the first only before a push that touches the node
pipeline, `build.lua`, or more than one baseline, because one test cannot see a
baseline broken elsewhere; `l3build doc` joins it when the appearance of a demo is
what is under test.  The global `repo-rules` skill states the rule and its reason.
`l3build doc`, `l3build tag` and `l3build changelog` all write into the
working tree: review and commit the README, the `\GetIdInfo` date and
`CHANGELOG.md` with the change that caused them.
`scripts/ctex-subset.sh` clones `ctex-kit` at tag `ctex-v2.6.8` into
`build/ctex-kit` when `../ctex-kit` is absent, so the first run in a fresh
checkout needs the network. `l3build ctex-manual` fetches the six ctex sources
from ctex-kit master, so it needs the network as well (or `CTEX_SRC=<dir>`); the
commit it resolved is printed and cached under `build/ctex-manual-src/<sha>`,
and nothing in `ctex-*.dtx` is ever written. `l3build install-guide` fetches
the install-latex-guide-zh-cn repository at its master commit (or
`GUIDE_SRC=<dir>`), caches it under `build/install-guide-src/<sha>` and copies
its `.tex` files, so that guide's sources are never written either. `l3build
changelog` needs no network: the extractor is the one the `docext` package
installs; the extractor's own comparison with the six changelogs of ctex-kit
runs in docext's CI, not here.

## Release

A release is one tag, one GitHub release and one CTAN upload, all from the
same commit, and the tag goes on the commit whose CI run is green.  The release
workflow does the building, the publishing and the upload; locally only the
version and date are prepared.

```bash
l3build tag && l3build changelog   # both must leave `git diff --exit-code` clean
bash scripts/check-docs.sh
git push                            # then wait for CI to pass
git tag -a LuaCJK-v<version> -m … && git push origin LuaCJK-v<version>
```

Pushing the tag starts `release.yaml`, which builds `luacjk-ctan.zip` and the
manual, checks them, uploads the archive to CTAN, and publishes the GitHub
release with those same files.  `l3build ctan` locally stays for debugging the
manual, not for releasing.

- The tag is `LuaCJK-v<version>`, the spelling the CHANGELOG heading and its
  release link use.
- A release edits `build.lua`'s `date` and nothing else in the sources.  The
  `\changes` dates record when each change was made and are not touched; the
  release date only has to be no earlier than the latest of them, which
  `scripts/check-docs.sh` enforces.
- `l3build ctan` writes `luacjk-ctan.zip`: the flat package directory
  `luacjk/` with `LuaCJK.dtx`, `LuaCJK.ins`, `README.md`, `LICENSE` and
  `LuaCJK.pdf`, and nothing else.  `packtdszip = false` keeps the tds archive
  out of the upload and out of the release; CTAN's TDS guidelines make it
  optional, and a package whose files live in a format-specific `tex/` tree is
  the case where it is useful rather than the case where it is needed.
  The tree itself is still built on every run, from `tdslocations`, and left
  in `build/tds/luacjk.tds.zip`: `l3build-ctan.lua` zips `tdsdir` before it
  consults `packtdszip`, which only decides whether the archive is copied into
  the upload and beside the repository.  It holds the seven installed files
  under `tex/lualatex/luacjk/`, the sources under
  `source/latex/LuaCJK/`, and the documentation under `doc/latex/LuaCJK/`, so
  it is one `cp` away if a distribution ever asks for it.
- `tdslocations` earns its keep without the archive: `l3build install` and
  `l3build uninstall` place the files with it, `install_files` lays out the
  tds tree with it, and `scripts/check-docs.sh` checks `installfiles` against
  it.
- No archive holds a file the sources generate besides documentation: not
  `*.sty`, `*.lua` or `*.def`, and not `CHANGELOG.md`.
  `scripts/`, `testfiles/`, `testsupport/`, `DEPENDS.txt`, `build.lua`, the CI
  configuration and the repository guides are not part of a release either.
- Every field of the CTAN form comes from `uploadconfig` in `build.lua`, so a
  new release edits that table and nothing else.
  `pkg` is `string.lower(module)`, the id the archive's top directory must
  carry, and `version` is the tag's version as written followed by the release
  date, `v0.2.2 2026-12-19`: CTAN drops the leading `v` when it displays the
  record, and its maintainers ask that the date found in the package files be
  repeated there.  `date` is the one source of it, so `scripts/check-docs.sh`
  keeps the record and the `\changes` history in step.
  `update` is left unset so that `l3build` detects a first release by itself,
  and the topics are `chinese`, `luatex` and `tagged-pdf`.
- Each contact URL is given once.  `repository` carries the checkout and
  `bugtracker` its `/issues`; `home` and `support` are left out because they
  would only repeat that pair, and `development` stays because
  `https://github.com/myhsia` is the owner's page and no other field names it.
  CTAN's maintainers drop the repeated ones themselves and say there is no
  need to fill in every field.
- Two fields are read rather than written.
  `announcement` is built on first access by the extractor fetched from docext,
  from the newest section of `CHANGELOG.md`: a subject line, then that release's
  bullets; when the text would pass the field's 8 192 characters it keeps
  whole bullets and closes with a line naming how many are left and where the
  full list is, so the first release announces 41 of its 46 changes and a
  later one usually passes through untouched.
  `note` is the content of `CTAN-NOTE.md`, sent verbatim as the internal
  message to the CTAN maintainers; an empty file sends none, and the file is
  emptied again once the upload is through, so no note outlives its release.
- `--dry-run` skips the publication step but still posts the archive to
  `https://ctan.org/submit/validate`, so it checks the form and publishes
  nothing.  A rehearsal with no network at all needs a `curl` stand-in on
  `PATH`, as the global `repo-rules` skill describes.
- The submission is `release.yaml`, not a local command: pushing the tag runs
  `l3build ctan`, judges the manual, uploads the archive to CTAN and publishes
  the GitHub release with the same two files, so the bytes CTAN receives, the
  bytes the release carries and the bytes CI built are one set.
  It has to be one job: a release created with the workflow token does not
  start another workflow, so an upload hanging off `release: published` would
  never run.  CTAN asks for no credentials, which is what makes this possible.
  `update` is unset there on purpose — `l3build` sends `true` and falls back
  to `false` when CTAN answers that the package does not exist, so one table
  serves the first release and every later one.
  A manual run of `release.yaml` only builds and prints: it publishes nothing,
  so it cannot burn a version on CTAN.
  `ctan.yaml` remains as a manual re-upload of an existing release.
  Once CTAN has taken an upload, `CTAN-NOTE.md` is emptied and committed.
- The GitHub release attaches `luacjk-ctan.zip` and `LuaCJK.pdf`, and its
  notes are the newest section of `CHANGELOG.md` — its bullets, without the
  `## [LuaCJK-v…]` heading — followed by a Files and Requirements block the
  workflow appends; `texlua "$(kpsewhich docext-extract-changes.lua)" --newest CHANGELOG.md`
  prints exactly that section, which is what the workflow runs.
The release workflow is now the one place a full build runs: it builds the two
assets with `l3build ctan`, sends the archive to CTAN and publishes the release
with the same files.  A local `l3build ctan` is for debugging the manual only.

## Validation

- A change is verified here with the local loop: `l3build unpack` and
  `l3build check <name>` for every test the change touches, plus the checks that
  fail in about a second (`scripts/check-docs.sh`, `l3build changelog` and its
  `git diff --exit-code`, `check-charclass.lua`, `check-bilingual.lua`).  The
  full suite, the manual and the `ctex` subset are CI's, on the pushed commit,
  and a report says which side ran what rather than implying the suite passed.
- `bash scripts/check-docs.sh` must print `OK: the guides agree with the
  sources`; it is the first thing CI runs and the thing to run before a
  commit that touches a number in either guide, or adds, renames, or removes
  a tracked file (the layout table is compared with `git ls-files` in both
  directions, skipping the guide itself, the version-control metadata and the
  generated README, which the table lists in prose rather than as a row).  It
  also runs `scripts/check-bilingual.lua`, so a change to one language of the
  user part without the other fails here.  A `\RequirePackage` name is
  resolved with `tlmgr search --global --file`, whose pattern matches anywhere
  in the path, so the lookup anchors on the file name: a bare `expl3.sty`
  would also find `blx-case-expl3.sty`.  The `hard` and
  `soft` words of `DEPENDS.txt` are what the
  script reads to decide whether a dependency belongs to the package proper
  or only to an optional output, so the word is part of the check, not a
  comment.
- `l3build check` must print `All checks passed`; the `.tlg` baselines must
  match byte for byte. A difference is a behavior change until proven
  otherwise.  CI runs the full suite on every push, so the whole thing is run
  here only before a push that touches the node pipeline, `build.lua`, or more
  than one baseline.
- Prove a documentation-only change inert rather than arguing it: unpack from
  a worktree of the previous commit, then `cmp build/unpacked/*` against the
  current build, and compare `mutool draw -F txt` output of the two PDFs. Both
  must be identical, which is the evidence that only prose moved.  A change
  that adds or edits one language of the user part moves the PDF by design;
  the evidence is then the identical derived files plus the unchanged text of
  the other language.
- `l3build changelog` needs `texlua` and the `docext` package and nothing else:
  the extractor is the `docext-extract-changes.lua` that the package installs,
  found through kpathsea, so a tree without docext fails with `cannot open
  docext-extract-changes.lua`.  The extractor's comparison against ctex-kit's
  six committed changelogs is docext's `scripts/check-extract-changes.sh`, not
  a check here.
- `l3build changelog` must leave `git diff --exit-code CHANGELOG.md` clean,
  and `bash scripts/check-docs.sh` checks the changelog facts: the newest
  `\changes` version against `build.lua`'s, its latest date no later than the
  release date there, and the first line of `CHANGELOG.md` against the released
  version.  It also checks that the `\GetIdInfo` version and date equal
  `build.lua`'s, which is what `l3build tag` writes and what the package
  reports: without it a version bump that was never tagged leaves the dtx one
  version behind and nothing says so.
- The manual is held to CI's `doc` step, on the Linux leg: no `^!` error, no
  `Reference ... undefined`, no `Missing character`, and no `multiply defined`
  label or `duplicate destination` warning in `build/doc/LuaCJK.log`: the two
  language parts restart the section numbering, so the `\LuaCJKdoclang` tags are
  what keep their labels and PDF destinations apart.  The manual ends with a
  Change History part; it is absent without `LuaCJK.gls`, which only the
  `glo`→`gls` dependency in `tex()` builds, and adding it to the table of
  contents shifts every page reference in the manual by one.  A doc build is run
  here only to debug a failure that CI reported, and then the log CI kept comes
  first (`gh run download`, see the `ci-artifacts` skill).
- The `docext.sty` that CI's `l3build doc` resolves is v0.2D or later, which
  `kpsewhich docext.sty` and its `\ProvidesPackage` line show.  An older copy
  in `TEXMFHOME` narrows the result panel of a demo whose body is a single
  vertical box, and nothing in the log says so.
- `bash scripts/ctex-subset.sh` must print `ctex subset: 21/21 passed`, every
  log must be free of `luatexja`, and the script additionally greps for the
  glue strings that prove the `ctex` option plumbing reached LuaCJK.  It is a
  CI job only: it needs a `ctex` checkout and three minutes.  The tree names
  `fontset = yinshui` in its own source since ctex 2.6.8, and `punct.lvt` names
  `YinshuiSong-Regular.ttf` directly, so the only adaptation is the appended
  engine option; this repository depends on `yinshui` and not on Fandol.
- `l3build ctex-manual` must print `ctex-manual: N pages, …` after applying the
  manual's five criteria to its log, plus two checks the manual's own build does
  not need: no `No file ctex.ind` or `No file ctex.gls` (the index and the
  change history were read, not skipped) and a log that names
  `ctex-engine-luacjk.def` and no `luatexja` (the `engine` option was not lost).
  It typesets the six sources of ctex-kit master, never writes them, and selects
  the backend from outside the manual with
  `\PassOptionsToPackage{engine = luacjk, fontset = yinshui}{ctex}`; the one
  driver command with no LuaCJK counterpart,
  `\xeCJKsetup{PoZheHaoLigature}`, is ignored by a shim that fails when the
  driver uses any other `\xeCJKsetup` call.  `fontset = yinshui` is explicit
  because the automatic fontset is the host's, and it also keeps the local run
  and CI setting the same faces.  Measured on 2026-12-05 at ctex-kit master
  `a296047`: 199 pages, 521 index entries, 41 change-history entries, four
  passes.  It is CI's Linux job; run it here only when a change to the engine
  interface is what is under test.
- `l3build install-guide` must print `install-guide: N pages, … contents
  entries (… master <sha>)` after the same four criteria (no `^!`, no undefined
  reference, no missing character, no multiply defined label), and it tolerates
  exactly one duplicate destination, `page.1`: LuaTeX's backend emits it for
  this document, LuaTeX-ja reproduces it and XeLaTeX does not, so it is the
  engine and not LuaCJK.  The document is a `ctexrep` class rather than a
  package user, so the engine is selected with
  `\PassOptionsToClass{engine = luacjk}{ctexrep}`; its hardcoded
  `fontset = founder` (commercial Founder fonts) is replaced by a two-line
  `ctex-fontset-founder.def` in the run directory that inputs the yinshui
  fontset, and a `begindocument/before` hook cannot do it because ctex applies
  the fontset while the class loads and refuses a second one.  The guide's own
  sources are never edited.  Measured on 2026-12-05 at master `69f821ad`: 62
  pages, 144 contents entries, three passes.  It is part of CI's Linux job.
- The `ctex` baselines cannot be compared: they were produced with LuaTeX-ja
  and describe a different line-breaking implementation, so the subset script
  only compiles the files and checks for the fallback. `ctex01.lvt` covers
  the real path inside `l3build check`, because it passes `engine = luacjk` to
  the class and so loads the engine file through the public option; the subset
  script needs a `ctex` checkout and therefore stays outside the normal run.
- A change that touches the node pipeline should also be looked at by hand in
  `build/doc/LuaCJK.pdf` for the affected demo, because a demo can typeset
  wrongly and still match its baseline; the extracted examples are the fastest
  place to see the effect.  That is the one reason to build the manual here, so
  the build happens when the appearance is the thing under test rather than
  after every change.
- `bash scripts/session-check.sh` must exit 0 and print nothing: it is the
  declared session check, and it reports any open issue that still has no
  subsystem label.  `bash
  scripts/triage-issues.sh` lists those issues itself, exit 0 when there are
  none, 1 when there are, and 2 when `gh` cannot ask GitHub.  A change to the
  keyword table is judged by `--explain` over the current board: every issue the
  table places must land where its report says the fix goes, and an issue it
  cannot place must stay `unclassified` rather than take a near-miss label.

Session check: `scripts/session-check.sh`

## CI

`.github/workflows/test.yaml` runs on every push to any branch and on pull
requests. Two jobs run on `ubuntu-latest`, `macos-latest`, and `windows-latest`,
and a third runs on Ubuntu only:

- `l3build`: install TeX Live (with `wintools.windows` on Windows, for
  `unzip`), then `bash scripts/check-docs.sh` (it calls
  `texlua` for the bilingual check, so it cannot run before the install),
  then `texlua scripts/check-charclass.lua`, then `l3build changelog` and a
  `git diff --exit-code CHANGELOG.md` that fails when the generated file is
  stale, then `l3build check`, then `bash scripts/check-test-logs.sh`, which
  fails on a TeX error in a test log other than the three a test provokes on
  purpose (`.tlg` comparison cannot see them: `nonstopmode` skips the token).
  The manual is built on the Linux leg only, and only if the check passed:
  it is one artifact judged once, while what the other platforms add is the
  behaviour of the package, not the appearance of its documentation.
  The doc step does not trust latexmk's exit code: latexmk counts LuaTeX's
  `unreferenced destination` warning as a broken reference, and
  `latex-lab-testphase-l3doc` creates four such destinations for the name
  tables of function environments, which stalled the Windows runner before it
  converged. The step warns when `l3build doc` exits nonzero and then applies
  the manual's own criteria to `build/doc/LuaCJK.log` — a non-empty PDF, and
  no `^!`, no `[Rr]eference .* undefined`, no `Missing character`, no
  `multiply defined`, no `duplicate destination`;
- `ctex-subset`: install TeX Live, then `l3build unpack`, then
  `bash scripts/ctex-subset.sh --skip-unpack`.
- `manuals`: install TeX Live, install zhmakeindex `v1.2.1-rc4` from its
  release — the same binary ctex-kit's own doc job uses, so the Chinese index
  sorts alike; the target falls back to `makeindex` — then `l3build
  ctex-manual` and `l3build install-guide`, each of which fetches its
  repository's master itself and prints the commit it resolved.  The job
  uploads `build/ctex-manual/ctex.pdf` and `.log` and
  `build/install-guide/install-latex-guide-zh-cn.pdf` and `.log` on every
  outcome.  It is Ubuntu only for the same reason as the manual step: it is one
  artifact judged once, and it needs zhmakeindex; the extra TeX Live packages
  are the `ctex manual` and `install-latex-guide-zh-cn` blocks of
  `.github/tl_packages`.

CI is the authority for the slow ones — the full suite, the manual, the `ctex`
subset and the external manuals — so a session pushes and reads that run rather
than repeating them here; a local repeat is made only for the two reasons the
global `repo-rules` skill states.

All three jobs need ctex 2.6.6 or later in TeX Live: the package, the manual
and both external manuals select the backend with ctex's `engine` option, which
2.6.6 adds. CI installs
TeX Live from the network, but the install action caches the tree under the TeX
Live revision, and a cache saved before the release keeps 2.6.5; worse, a run
whose mirror lags CTAN saves that old tree under the current key, so the next
run's exact cache hit skips the action's own `tlmgr update` and loses the
option without a word. That is a cache to delete (`gh cache delete`), not a job
to switch off. A machine whose tree is older updates with `tlmgr update ctex`;
this Mac also keeps a copy in `~/Library/texmf`, which kpathsea reads before
`texmf-dist`, so the two must be updated together. The same holds for the
`docext` package, which the changelog check needs: a cached tree saved before
`docext-extract-changes.lua` was released makes `l3build changelog` fail with
`cannot open docext-extract-changes.lua`, and that cache is deleted rather than
the check disabled.

On failure the `l3build` job uploads `build/**/*.diff`, `build/**/*.fc` and
`build/**/*.log` as
`luacjk-diff-<short-sha>-<os>`; download it with `gh run download` through the
proxy (see the `network-access` skill). CI and a local full run work from the
same tooling once the local ctex is the same 2.6.6 or later; the remaining
parity risks are a missing or surplus entry in `.github/tl_packages` and the
Yinshui faces the manual needs from `yinshui`.

A third workflow, `release.yaml`, is not a test either: pushing a `LuaCJK-v*`
tag starts it, and it builds, uploads and publishes the release.
It refuses to run unless `build.lua`'s version is the tag with the `LuaCJK-`
prefix removed, installs TeX Live, runs `l3build ctan`, applies the manual's
five criteria and `check-test-logs.sh`,
then runs `l3build upload` with `y` on stdin — the upload confirmation is the
only prompt a complete form still has — and finally `gh release create` with
`luacjk-ctan.zip` and `build/doc/LuaCJK.pdf`.  The archive CTAN receives is
therefore the archive the release carries, built once in that job.
It is one workflow on purpose: a release created with the workflow token does
not start another one, so an upload triggered by `release: published` would
never run; CTAN asks for no credentials, which is what lets the same job send
it.  A manual run only builds and prints, so it cannot burn a version.
`ctan.yaml` remains for re-uploading an existing release by hand, and it keeps
`luacjk-ctan.curlopt`, the exact request, as an artifact when it fails.

A change in ctex-kit cannot be seen by a workflow of this repository, so it is
not a CI job: `scripts/session-check.sh` is the session check declared below,
and the `upkeep` plugin of the global configuration runs it once a day and after
a directory change, so a change in the reference implementation reaches the next
session instead of waiting for a pull request.  The same wrapper is the only
place a session is told that open issues are still uncategorised, because a
repository may declare one check and not two.

A third workflow, `triage.yaml`, is not a test either: it labels and types an
issue when it is opened or reopened, and once a day it applies the same tables
to every open issue, so one that was missed while the workflow was down — or
that a later rule change places — is completed without a session.  It needs
nothing but the checkout and the default token (`permissions: issues: write`),
and it runs the committed script rather than a copy, so the rule that decides a
label in the absence of a session is the same rule the session check reports
against.

## Superseded decisions

Three ideas were tried and dropped; they are recorded so that a later session
does not rebuild them. The shadow engine file (a test-only copy of
`ctex-engine-luatex.def` dropped into the working directory) was how the
`ctex` path was tested before `ctex` took the `engine` option: there is now
one engine file with a fixed name and one redirect in `ctexopts.cfg`, and a
second file of any name either collides with `ctex`'s own or loses to it in
the TDS. The lowercase `luacjk.sty` alias was offered for the old spelling of
the package and removed: two names for one file drift apart, and a
case-sensitive file system lets one of them rot unnoticed. The `LuaTeX-CN`
conflict check (`ver@luatex-cn.sty`, and a `package/luatex-cn/before` hook) was
removed as well: LuaCJK rejects `luatexja` because that package owns the same
engine callback layer, but a third-party package that collides with LuaCJK is
its own business to detect, and blocking it here would freeze a decision the
CTeX maintainers have not made.

A fourth took three attempts. `module = "LuaCJK"` alone made `l3build ctan`
write `LuaCJK/` and `LuaCJK.tds.zip`, which CTAN rejects: the package id is
lower case only, and it has to be the archive's top directory.  Putting the id
*in* `module` fixed the archive but dragged the tag, the repository URL and
the changelog heading to a lower-case name, and it moved the tds zip's `doc/`
and `source/` directories to `luacjk/`, since `moduledir` is built from
`module`.  The settled form keeps `module = "LuaCJK"` for everything the
package owns and derives the id as `pkg = string.lower(module)`, which
`ctanpkg = pkg` carries to the archive's top directory and to
`uploadconfig.pkg`.  The price is two mixed-case directories inside the tds
zip, `doc/latex/LuaCJK/` and `source/latex/LuaCJK/`; lower case there would
need `moduledir`, which `l3build-variables.lua` assigns unconditionally after
`build.lua` is read.

A fifth was the font applied to the glyph nodes *after* the text was shaped:
`rewrite_fonts` copied each CJK glyph into the font its attribute named, and
the manual listed the CJK font's OpenType features as a consequence it could
not have.  It was replaced for the two reports that read it from the outside:
a base and a combining mark stayed two glyphs because the copy carries no
position, so `か` + U+3099 came out beside its base while the precomposed `が`
was one glyph, and a joiner never reached the font at all, so an emoji
sequence was split.  What replaces it is the substitution in front of shaping;
copying a shaped glyph cannot carry what shaping decided, and a character the
shaper must see cannot be removed at the input.

A sixth was the body of `CJKfilltwosides` set in a hand-rolled `\vbox` whose
lines were placed by the package: the `t` position rebuilt the vlist as a
`\vtop`, the `c` position centred it on `\Umathaxis\textstyle`, and the body
was tagged as one MC of the paragraph around it, which meant turning the
automatic paragraph hooks off around the box.  It went for two reports that
read the box from the outside: a paragraph after `\par` kept the surrounding
`\parindent` (15pt on the report's two-line box) while `xeCJK`'s minipage
starts at the left edge, and a `\footnote` became an `ins` node that a
vertical box discards at shipout, so the mark printed and the note never did.
What replaces it is `\minipage` itself: the kernel keeps the parbox settings,
the mpfootnote mechanism, and — through `latex-lab`'s minipage module — the
tagged structure, so none of it is copied here.

## Issue triage

Every issue carries **one subsystem label**; its **type** is the native GitHub
issue type (`Bug`, `Feature`, `Task`), which is not a label and is set on
GitHub's side, so nothing here repeats it.

- The subsystem labels are the commit scopes of the "Git style" section below
  (`core`, `fonts`, `chars`, `punct`, `spacing`, `breaks`, `verbatim`,
  `options`, `load`, `fntef`, `listings`, `ctex`, `math`, `manual`, `readme`,
  `doc`, `build`, `ci`, `layout`, `style`, `repo`), all purple.  The label names the
  place the fix lands, so it predicts the scope of the commit that closes the
  issue; `fntef` is therefore right for a report about `LuaCJKfntef`, even when
  the example also mentions a font.
- An open issue that the session finds without a subsystem label or a type is
  completed in that session, before the task it was doing: read the report and
  pick the subsystem from where the fix belongs.  `scripts/triage-issues.sh`
  lists exactly those issues and `scripts/session-check.sh` reports their count
  at the start of a day.
- Most issues never reach that point.  `triage.yaml` runs the same script with
  `--apply` when an issue is opened or reopened **and once a day**, and the
  script's ordered keyword table decides the label: first match wins, so an
  issue that names both `\CJKunderline` and `CJKglue` lands in `fntef`, where
  the fix belongs.  An issue whose title matches no rule is left unlabelled on
  purpose rather than given a guess, which is why the session check still has a
  job: it is the net for the reports the table cannot place.  The daily run is
  the net for the other way an issue misses its label — it was opened while the
  workflow was down, or a later rule change places it — because it applies to
  every open issue and only fills what is missing.
- **The table reads the title, never the body.**  A body is the reporter's
  apparatus, and it is nearly identical across the reports of one reporter —
  every issue here opens with `\usepackage{LuaCJK}` and
  `\setCJKmainfont{…}` — so a body scan labelled a question about `lstlisting`
  with `load` (#32) and a question about Japanese combining marks with `fonts`
  (#34).  The title is the part the reporter chose to name the defect with, and
  an option name is a rule only when it is the subject of the report, which
  reading the title enforces.  A consequence worth keeping: a report whose
  title names no subsystem (#33, #34) is unclassified, and a session labels it
  from the body, which is the reading the table is not allowed to do.
- **A session reads a body for the defect, never for the package list.**
  `\usepackage{LuaCJKfntef}` sits in almost every MWE of this board, because
  the reporters load it out of habit, so a label read from the `\usepackage`
  lines is `fntef` for every report: that is how #124 and #129, whose titles
  name the layout environment, were labelled `fntef` after the table had
  correctly declined to place them.  The module a report *loads* is apparatus;
  the command or environment it *fails on* is the subsystem.
- A keyword rule names the *file* the fix touches, never the topic the report
  mentions.  `PunctWidth` is `punct` although the reporter passes it as an
  option, and `LoadYinshui` is `load` although it loads fonts, because that is
  where the change goes.  A font feature, and the interface that sets one
  (`\addCJKfontfeatures`, `CharacterWidth`, `hwid`), is `fonts` for the same
  reason, `\hfill` names the glue whose subtype the spacing pass decides, so
  it is `spacing`, and `CJKfilltwosides` is the layout environment, so its
  name is `layout`.  `CheckSingle` and `WidowPenalty` are `breaks`, and their
  rule comes first: #215 underlines its last character, so the table read it as
  `fntef`, while the defect is the widow penalty of `apply_check_single`.
- **A code point is `chars`, and that rule comes last.**  A title whose only
  hook is a code point (`U+2027 的排版`) is about the character table, which is
  where a code point becomes CJK.  First match wins, so the code-point rule is
  the final line of the table: an issue that also names a subsystem
  (`U+0027 的间距`) takes that subsystem, which is where its fix lands.
- **The type comes from its own table, and its default is `Bug`.**  `Bug`,
  `Feature`, and `Task` are set by GitHub and no label stands in for them, so
  `--apply` fills whichever of the two an issue lacks.  A title cannot always
  tell a defect from a request — `不支持` means "this fails" in #29 and "this
  does not exist" in #67 — so only `Task` (`讨论`, `优化`, `是否有可能`) and
  `Feature` (`希望`, `建议`, `新增`, `增加`, `添加`, `新功能`, `feature`) are
  recognised, and everything else is a defect report.  Measured against the 48
  issues a person had already typed, that table is right for 42; the six misses
  are #67, #64, #5 (`Feature` read as `Bug`), #24 (`Bug` read as `Feature`),
  #86 (`Bug` read as `Task`), and #1 (`Feature` read as `Task`).  A wrong type
  is invisible, since nothing reports it, so a session corrects one it reads as
  wrong while it is in the thread.
- **A green triage run does not mean a label was applied.**  `--apply` prints
  `#N unclassified` and exits 0 when no label rule matches, which is the
  designed outcome; the run's own log is the only place that says so.  Read it
  before concluding that the workflow labelled an issue.

**Fixing an issue** follows the global rule in `repo-rules` ("Fixing an
issue"); what is local to this repository is the shape of the work.  The branch
is `fix/<scope>-<topic>`, off `main`, one theme per pull request, and the body
lists every issue that theme closes.  Before the reply, `l3build check` runs on
the tests the change touches, and the `\changes` entry and the regenerated
`CHANGELOG.md` travel in the same commit; `scripts/check-docs.sh` and
`l3build changelog` with a clean diff decide whether the commit is ready, and
the full suite, the manual and the `ctex` subset are CI's.  The before/after
image is rendered here from the merge base — `lualatex` on the report's MWE,
`pdfcrop`, then `mutool draw -r 300` — because the MWE in the report is what
the reader compares with.
An issue whose fix is already on the default branch — the report was filed
against the released version, which the default branch has moved past — takes
its before image from that release and says so in the reply; the pull request
is then a regression test, `chore(scope)` with no `\changes` entry, because
the behaviour is already recorded by the change that shipped it.
The image reaches the issue through a `<scope>-shots` branch of this
repository, one per subsystem: it holds
`docs/screenshots/<scope>/<number>-before.png` and `-after.png`, and the reply
embeds them by their `raw.githubusercontent.com` URL.  A screenshot never goes
on the branch under test.

## Git style

See the global `repo-rules` skill: `type(scope): summary`, commit only when
asked, never commit generated output or secrets. Scopes used in this
repository, one per subsystem: `core`, `fonts`, `chars`, `punct`, `spacing`,
`breaks`, `verbatim`, `options`, `load`, `fntef`, `listings`, `ctex`, `math`,
`manual`, `readme`, `doc`, `build`, `ci`, `layout`, `style`, `repo`.

expl3 source style — names through `@@`, the interface over the primitive,
hooks, alignment, and spaces around the slashes — is global; see the
`expl3 source style` section of `repo-rules`, not a copy here.
