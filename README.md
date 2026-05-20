# cheatsheet-skill

A [Claude Code](https://claude.com/claude-code) skill that builds a dense, exam-ready **cheatsheet** from your course lecture slides (and, optionally, past papers) - one LaTeX source file that compiles to **exactly 2 A4 pages** (a single sheet, double-sided).

![preview](examples/preview.png)

## What it does

Given your lecture decks, the skill:

- Extracts the testable material: specs, algorithms, formulas, API signatures, priority/ordered lists, and A-vs-B comparisons. Skips narrative fluff.
- Lays it out landscape A4, 6 columns, ~5.3pt, ragged-right - tuned to fill two pages.
- Keeps display math and wide tables inside the column rules with an auto-shrink macro (`\feq`) and `\resizebox`, so nothing overflows.
- If you point it at past papers / an exam base, builds dedicated `[EXAM]` sections that cite the year and question number.
- Compiles, verifies the page count is 2 with zero overfull boxes, and **measures** how full the last page is (renders to a 1-bit bitmap and finds the last inked row) instead of eyeballing it.

## Requirements

- [Claude Code](https://claude.com/claude-code)
- A LaTeX install with `pdflatex` (e.g. TeX Live or MiKTeX)
- `pdftoppm` (from poppler) for rendering the PDF to images during the visual check

## Install

Copy the skill into your personal skills directory:

```bash
# macOS / Linux
mkdir -p ~/.claude/skills
cp -r skills/cheatsheet ~/.claude/skills/

# Windows (PowerShell)
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse skills\cheatsheet "$HOME\.claude\skills\"
```

Restart Claude Code so the skill is picked up.

## Usage

Start Claude Code in your course folder, then:

```
/cheatsheet
```

With no arguments it auto-discovers `*.pdf` / `*.pptx` in the current directory and one level up, treating files whose names contain `exam`, `paper`, `past`, `quiz` as the exam base.

You can also point at inputs explicitly:

```
/cheatsheet ./lectures ./pastpapers          # first path = slides, rest = exam base
/cheatsheet slides=./lectures exams=./exams   # labeled, order-independent
```

Or just describe it in plain language ("make a cheatsheet from these slides") and the skill triggers itself.

## How it stays on 2 pages

The bundled `template.tex` carries a tuned preamble. Density is controlled by the body font size; 5.0-5.2pt is the readable floor. To add content, trim something or drop the font 0.1-0.2pt - then recompile and re-check the page count. See `skills/cheatsheet/SKILL.md` for the full workflow and conventions.

## License

MIT - see [LICENSE](LICENSE).
