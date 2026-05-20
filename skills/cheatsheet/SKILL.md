---
name: cheatsheet
description: This skill should be used when the user wants to build an exam cheatsheet / revision sheet / "cheat sheet" / 速查表 from course lecture slides (PDF or PPTX, required) and optionally past papers or an exam base. Produces a single dense LaTeX file that compiles to exactly 2 A4 pages (one sheet, double-sided), 6-column landscape, with auto-fitting formulas and tables. Trigger when the user says things like "make a cheatsheet for this course", "为这门课做一个 cheatsheet", "compress my notes onto one A4", "exam crib sheet from these slides".
version: 1.0.0
---

# Exam Cheatsheet Builder

Builds a high-density, single-source LaTeX cheatsheet from course materials. The output mirrors a proven design: landscape A4, 6 columns, ~5.3pt body, ragged-right, with display math and wide tables that auto-shrink so nothing crosses a column rule. Hard target: **exactly 2 PDF pages** (one A4 sheet printed double-sided).

## Inputs

- **Lecture slides (required)**: PDF and/or PPTX, usually in the working directory or a parent directory. These are the primary content source. Convert/read them to extract testable material.
- **Exam base / past papers (optional)**: PDFs of old exams, a question bank, or a folder the user points to. When present, mine recurring topics and build dedicated `[EXAM]` sections that cite the year and question number.

### How the user points at inputs

Accept any of these in the invocation (the text after `/cheatsheet`, or the surrounding request) and resolve them to absolute paths before reading:

- **Nothing given**: auto-discover. Glob the current working directory, then one level up, for `*.pdf` and `*.pptx`. Treat decks as slides; files/folders whose names contain `exam`, `paper`, `past`, `quiz`, `真题`, `试卷` as the exam base. List what was found and confirm before writing content.
- **Bare paths** (files or folders): e.g. `/cheatsheet ./lectures ./pastpapers`. The first is slides, the rest exam base. A folder means "use every PDF/PPTX inside it".
- **Labeled paths**: `slides=...` (also `lectures=`, `课件=`) and `exams=...` (also `pastpapers=`, `真题=`). Order-independent.
- **`@`-mentions**: the user may tab-complete paths as `@lectures/`; treat the mentioned path the same as a bare path.

If both slides and exam base resolve to the same folder, split by the name keywords above. If no slides can be found, ask the user where they are - do not proceed. Do not invent course content; everything comes from the supplied materials.

## Workflow

1. **Gather sources.** Find the lecture files (`*.pdf`, `*.pptx`) and any exam base. Read them with the Read tool (PDFs render directly; for PPTX, convert or read text). Skim every deck so coverage is complete, not just the first one.
2. **Start from the template.** Copy this skill's `template.tex` to `cheatsheet.tex` in the working directory. Never hand-roll the preamble - the bundled one is tuned to hit 2 pages and prevent overflow.
3. **Extract content** per the Content Rules below, one `\section*` per chapter/topic. Prefer many small `\subsection*` blocks and tight `itemize`/`enumerate` lists.
4. **Add `[EXAM]` sections** if an exam base was given: group past-paper topics under `\section*{\examkey{[EXAM] ...}}` with `(YEAR Qn)` citations inline, and include worked example formulas via `\feq{...}`.
5. **Compile and verify** (see Build & Verify). Must be 2 pages with zero Overfull boxes.
6. **Inspect visually** by rendering to PNG and reading the images; fix any overlap or awkward breaks.
7. **Tune density** (see Density Tuning) until it fills 2 pages with only minor bottom slack on page 2.
8. **Clean up** scratch files (`*.aux`, `*.log` may stay; delete `pg-*.png`).

## Content Rules

Include (this is what scores marks):

- Technical items: specs, algorithms, formulas, API signatures, exact parameter names.
- Importance / priority / ordered lists (e.g. pipeline stages, ranked items, step sequences).
- A-vs-B comparisons, as prose or a `tabular`.
- Definitions of key terms, kept to one line each.

Skip: narrative fluff, marketing history, anecdotes, anything not testable.

When the user names specific topics to add, add those and pull related technical detail from the slides around them.

## LaTeX Conventions

- `\examkey{...}` - red bold; for exam-critical terms and `[EXAM]` labels.
- `\examhl{...}` - yellow highlight. `\exambox{...}` - boxed note. Use sparingly.
- Code / API names in `\texttt{}`.
- `[EXAM]` section headers carry the years seen, e.g. `\section*{\examkey{[EXAM] Quaternions (2017, 2018)}}`.

## Wide Content (the formula/table overflow fix)

Columns are only ~46mm, so raw display math and 4-column tables cross the column rule. This is the most common defect - prevent it:

- **Every display equation** uses `\feq{...}`, never `$$...$$` or `\[...\]`. `\feq` shrinks an equation to column width only when it would overflow, and leaves normal-size ones alone.
- **Long inline `$...$`** cannot line-break and will overflow. Move any long inline formula onto its own line as `\feq{...}`.
- **Wide tabulars** are wrapped: `\resizebox{\columnwidth}{!}{\begin{tabular}...\end{tabular}}`.
- After compiling, `grep -n "Overfull" cheatsheet.log` must return nothing. If it reports a line, fix that specific equation/table with `\feq` or `\resizebox`.

## Build & Verify

```bash
pdflatex -interaction=nonstopmode cheatsheet.tex
grep -i "Output written" cheatsheet.log    # must say "2 pages"
grep -n "Overfull" cheatsheet.log          # must return nothing
```

To inspect the result, render to images and Read them (the source PDF may be password-protected, so reading the PDF directly can fail):

```bash
pdftoppm -png -r 150 cheatsheet.pdf pg     # -> pg-1.png, pg-2.png
```

Read `pg-*.png`, check for column-rule overlap and cramped tables, judge free space per the next section, then delete the PNGs.

## Reading the layout: the 6 columns are equal height

`multicols` is the balanced variant, so within a single page the 6 columns are filled to (nearly) the **same height**. Free space is therefore a **uniform whitespace band along the bottom of all 6 columns of the last page** - never a single short column next to five full ones. Read it this way:

- **Page 1**: should be 6 full columns, bottom to bottom. If page 1 has slack, the document is underfull overall.
- **Last page (page 2)**: all 6 columns should end at the same vertical line. The empty band below that line, as a fraction of column height, is your slack. Estimate slack from that band across the whole page, not from one column.
- **Target end states**: all columns full (band ~0), or all columns equally partial (e.g. all ~80%, all ~50%). A page where columns 1-5 are full and column 6 is at 40% is a **defect**, not "60% free in column 6".

When you see unequal column heights on the last page, the layout failed to balance - do not treat the short column as the only place to add content. Causes and fixes:

- **A large unbreakable block** (a tall `\resizebox` table, a big matrix in `\feq`, or a long `itemize`/`enumerate` that won't split) forces a break and starves the next column. Fix: split the list into two shorter lists, move the block earlier, or shorten it.
- **A stray `\columnbreak`** left in the body. Remove it.
- **Accidental `multicols*`** (the non-balancing variant). The template uses plain `\begin{multicols}{6}`; keep it. Do not add `\raggedcolumns`.
- **Last-resort balancing**: if content genuinely cannot be made granular enough, insert `\columnbreak` by hand at sensible points so the columns end evenly.

Only after the last-page columns are equal height should you judge whether to add or cut content.

## Density Tuning

The template fills 2 pages at 5.3pt / 6 columns. Judge fill from the balanced-column band described above, not from any single column. Adjust only these knobs, re-checking page count after each change:

- **Over 2 pages**: drop body font 0.1-0.2pt (`\renewcommand{\normalsize}{\fontsize{...}{...}}` and the matching `\subsection*` size), or trim the least testable content, or remove duplicate definitions. 5.0-5.2pt is the readable floor - do not go below without telling the user.
- **Last page band is large** (all columns equally short): add more detail from the slides, or nudge font up slightly. If instead the columns are unequal, that is a balance defect - fix it per the section above before adding content.
- Margins (2.2mm), `\columnsep` (2.5pt), `\parskip`, and `\arraystretch` are already near minimum; change them only as a last resort.
- `ragged2e`'s `\RaggedRight` is intentional (text not justified, prints clean). Keep it.

## Output Discipline

- No em dashes, smart quotes, or decorative Unicode. Plain hyphens and straight quotes only. Output must be copy-paste safe.
- After any edit, recompile and confirm the page count is still 2 before reporting done.
- Report the final page count and that Overfull is zero.
- Consider writing a short `CLAUDE.md` in the cheatsheet's directory recording the 2-page constraint, build commands, and that the PDF may be password-protected (render with `pdftoppm` to inspect), so future sessions stay consistent.
