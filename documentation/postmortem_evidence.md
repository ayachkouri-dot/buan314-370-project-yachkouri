# Postmortem evidence (Prompt 13.1)

Tallied by Claude Code on 2026-12-18 from documentation/prompt_log.md only (no Git history exists before 2026-12-18). Counts are of log rows. "No record" means the log is silent. This table rates nothing; the ratings are the student's (documentation/postmortem.md). ChatGPT = assistant until the row marked "Assistant changed"; Claude Code after.

| Task | Prompts (log rows) | Times student asked again / corrected the assistant | First-try checkpoint failures | Assistant errors the student caught (quoted) | Loops back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | 3 (12-16: "how do i do this?", dataset link, "focus on rap music") | 0 | No record | No record | 0 |
| Refining the problem statements | 13 (12-16, "lets break it down step by step" to "Given a predetermined instrumental…") | 2: "nah sorry just give me a format to write my own business problem"; "nah thats a bad constraint" | No record | Proposed budget/studio-time constraint rejected ("nah thats a bad constraint", 12-16) | 1: binary cutoff changed from provisional 70 to median after the viability screen (12-16) |
| Searching for data | 1 (12-16: student supplied the Hugging Face link) | 0 | No record | No record | 0 |
| Checking data viability | 6 (12-16: "Lets do it", instrumentalness rows, threshold rows) | 2: "is that a bias tho to remove instrumentalness below .5?"; "but it might remove songs that arent instrumentals" | 1: provisional 70 cutoff failed the 0.2 correlation screen (12-16) | Instrumentalness cutoff proposed by assistant was dropped after the student raised selection bias (12-16) | 1 (scope rap → hip-hop, 12-16) |
| Collecting data and recording provenance | 21 (12-16 setup/download rows; 12-18 provenance rows) | 4: "nah it output … /Users/[…]"; "oh i think you did something that created another folder"; "returns false"; "the part where output comes out in r is gone now" | 1: getwd() showed the home folder, not the project (12-16) | "oh i think you did something that created another folder that isnt in BUAN PROJECT FOLDER" (12-16) | 0 |
| Cleaning and preprocessing | 4 (12-16: "approved.", clean output, wrangling log rows) | 0 | 0 (all validation checks passed first run, 12-16) | No record | 0 |
| Building the codebook | 7 (12-18) | 1: "why both called 3" | 0 | Assistant proposed a second script numbered 03 ("why both called 3", 12-18) | 0 |
| Exploratory analysis | 10 (12-18, EDA plan to spreadsheet check) | 1: student pasted Q10–11 code without output; assistant asked for console results instead of assuming (12-18) | 0 | Assistant corrected the student's "False" label to "not explicit or unknown"; Q9 finding contained assistant wording that the student had copied (flagged, 12-18) | 0 |
| Prototyping the visualizations | 14 (12-18, palette to Figure 6) | 3: "rror in file(filename…) … cannot open file scripts/07_figure_style.R"; "why do i need to rename them"; "so lets just change that code to reference the proper name" | 1: style script path failed because filenames start with "scripts:" (12-18) | Assistant suggested renaming files; student declined and asked for code to use the real names (12-18) | 0 |
| The interactive HTML report | 1 (12-18, Claude Code continuation) | 0 | No record | No record | 0 |
| Regression models | 3 (12-18: predictor approval, expectations, fit) | 0 | 0 | No record by the student. Claude's own visual check found a Figure 7 title written before results existed ("15 to 65"; actual 10 to 80) and fixed it (12-18) | 0 |
| Version control and GitHub | 2 (12-16: "do i select create a git repository"; 12-18 Claude Code) | 0 | 1: Git initialized on 12-16 but no commit existed until 12-18 (found by Claude Code) | No record | 0 |
| The replication package | 1 (12-18, Claude Code) | 0 | 0 (master run passed first try) | No record | 0 |
| The static report in LaTeX | 1 (12-18, Claude Code) | 0 | Pending Overleaf compile | No record | 0 |
| Preparing the presentation | 1 (12-16: "he said the presentation is no longer required") | 0 | Not applicable (waived) | Not applicable | 0 |

Dates of every row behind these counts are in the Date column of documentation/prompt_log.md. Suggested spot checks: the "why both called 3" row (12-18), the instrumentalness rows (12-16), and the "scripts:" path rows (12-18).
