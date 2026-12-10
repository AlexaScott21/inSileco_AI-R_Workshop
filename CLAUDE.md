# Instructions for Claude in this project

This project is a participant's copy of the template for the workshop "Reproducible research with R and AI". It analyses one dataset, from raw data to a manuscript draft, and is run with one command: `source("analysis/run.R")`. The participant reads and commits every change you make, so keep each change small and explain it.

## Structure

| Path | What it holds |
| --- | --- |
| `data-raw/` | The raw data, written only by the download step, which creates the folder when it is missing. Never edited by hand; git ignores its contents. |
| `R/` | The functions, one step of the analysis each. |
| `tests/testthat/` | The tests of the functions. |
| `analysis/run.R` | The one script that runs everything, in order. |
| `outputs/` | Figures and tables. They can be deleted and regenerated at any time. |
| `manuscript/` | The Quarto manuscript draft, rendered to HTML and Word. It reads `outputs/` and does not rerun the analysis. |
| `explore/` | The local LLM exploration. `run.R` does not depend on it. |
| `DESCRIPTION` | The packages the project needs. |

Everything in `outputs/` and in the manuscript draft comes from `data-raw/` and the code.

## Conventions

- Functions go in `R/`, each documented with a roxygen comment. The project is loaded with `devtools::load_all()`.
- Function names, arguments, and outputs follow the exercise sheets. Do not rename them.
- Paths are relative to the project root. No absolute paths, no `setwd()`.
- Values such as thresholds or a bounding box are function arguments, not constants inside a function.
- Numbers in the manuscript are computed inline from `outputs/`, never typed.
- References come from a DOI or a tool, never from memory.
- Ask before adding a package, and add it to `DESCRIPTION`.
- Change only what the request asks for.

## Rules

1. The participant commits only code they have read and understood. A confident explanation is not a review.
2. Raw data is never edited; everything from raw data onward is scripted.
3. Each change is committed with a message saying what changed and why.
4. No confidential or sensitive data goes to a hosted model.
5. AI use is disclosed.

## Review checklist

Check every change you propose against this list, and say what you checked.

| Check | Example | How to check |
| --- | --- | --- |
| Paths | `read.csv("/Users/.../gbif.csv")`, `setwd()` | No absolute paths; everything relative to the project |
| Rows lost without warning | `filter(year > 2000)` drops missing years; `inner_join()` drops unmatched species; `drop_na()` | Row counts before and after each step |
| Hard-coded values | Bounding box or threshold inside a function; a count typed in the text | Values are arguments or computed |
| Invented functions or arguments | A function that does not exist in the package; a misnamed argument silently ignored | Run it; read `?function` |
| Scope | Asked to fix the figure, it also rewrote cleaning, edited raw data, or added an unlisted package | Read the whole diff |
