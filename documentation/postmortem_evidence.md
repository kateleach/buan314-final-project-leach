# Postmortem evidence

Counts taken only from the record: `documentation/prompt_log.md` (entries 1 to 112), `documentation/wrangling_log.md` and the Git commit history (107 commits before this file). Each count lists the prompt-log entries behind it as `#entry (date)`. Where the record is silent, the cell says "no record".

## Summary table

| Task | Prompts given | Times asked again or corrected | Checkpoints failed on first try | Errors caught by Kate | Times sent back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | no record | no record | no record | no record | no record |
| Refining the problem statements | 3: #18, #19, #20 (all 2026-12-18) | 1: #18 (2026-12-18) | 1: #18 (2026-12-18) | 1: #18 (2026-12-18) | 1: #18 (2026-12-18) |
| Searching for data | no record | no record | no record | no record | no record |
| Checking data viability | no record (the scorecard from Parts 1 and 2 was only copied into proposal.md in #18, 2026-12-18) | no record | no record | no record | no record |
| Collecting data and recording provenance | 5: #21, #22, #23, #24, #25 (all 2026-12-18) | 1: #23 (2026-12-18) | 1: #26 (2026-12-18) | 0 | 0 |
| Cleaning and preprocessing | 11: #27 (2026-12-19), #28, #29, #30, #31, #35, #36, #37, #38, #61, #62 (all 2026-12-18) | 1: #31 (2026-12-18) | 0 | 0 | 2: #36 (2026-12-18); #37 and #38 (2026-12-18) |
| Building the codebook | 3: #32, #33, #34 (all 2026-12-18) | 0 | 0 | 0 | 0 |
| Exploratory analysis | 17: #39 to #51, #53, #54, #55, #56 (all 2026-12-18) | 4: #41, #42, #43, #44 (all 2026-12-18) | 0 | 0 | 1: #53 to #56 (2026-12-18) |
| Prototyping the visualizations | 5: #57, #58, #59, #60, #63 (all 2026-12-18) | 1: #63 (2026-12-18) | 0 | 0 | 1: #61 and #62 (2026-12-18) |
| The interactive HTML report | 11: #64, #65, #66 (2026-12-18); #99, #100, #101, #102, #103, #104, #105, #106 (2026-12-19) | 2: #104, #105 (2026-12-19) | 1: #103 (2026-12-19) | 1: #104 (2026-12-19) | 0 |
| Regression models | 20: #52, #67, #68, #69, #70 (2026-12-18); #71 to #85 (2026-12-19) | 3: #74, #80, #84 (all 2026-12-19) | 3: #81 (2026-12-19) | 2: #80, #84 (2026-12-19) | 0 |
| Version control and GitHub | 17: #1, #4, #5, #6 (2026-12-07); #7 to #17 (2026-12-18); #26 (2026-12-18); #107 (2026-12-19) | 4: #9, #11, #12, #13 (all 2026-12-18) | 0 | 0 | 0 |
| The replication package | 7: #86 to #92 (all 2026-12-19) | 1: #87 (2026-12-19) | 1: #91 (2026-12-19) | 0 | 0 |
| The static report in LaTeX | 9: #93, #94, #95, #96, #97, #98, #108, #109, #110 (all 2026-12-19) | 1: #96 (2026-12-19) | 1: #96 (2026-12-19) | 1: #96 (2026-12-19) | 1: #108 (2026-12-19) |
| Preparing the presentation | no record | no record | no record | no record | no record |
| Not one of the 15 tasks | 4: #2, #3 (2026-12-07, editing CLAUDE.md); #111, #112 (2026-12-19, Part 11 confirmation and this file) | 0 | 0 | 0 | 0 |

Total prompts in the log: 112. Every entry is counted once, in one row.

## Errors caught by Kate, with the log entries quoted

| Task | Kate's entry | What Kate wrote (from the log) | The log entry for the work she caught |
|---|---|---|---|
| Refining the problem statements | #18 (2026-12-18) | "The format looks great but my work is missing." | No earlier entry: the record is silent on Parts 1 and 2 before #18. #18's own summary: "Filled proposal.md with the three problem statements, the 11-criterion scorecard and the Go recommendation from Parts 1 and 2" |
| Regression models | #80 (2026-12-19) | "you literally put my exact word for words, including the questions I asked you" | #79 (2026-12-19): "Created documentation/interpretations.md with Kate's 11 sentences exactly as written" |
| Regression models | #84 (2026-12-19) | "Don't be quite so literal in repeating exactly what i said" | #83 (2026-12-19): "Saved Kate's three explanations in documentation/model_expectations.md and her Part 8 interpretation draft in documentation/interpretations.md, word for word" |
| The interactive HTML report | #104 (2026-12-19) | "I think you forgot this part when building it" | #103 (2026-12-19): "2 of 10 report figures drawn so far (Figure 1, explorer), 8 figures and 7 tables still placeholders" |
| The static report in LaTeX | #96 (2026-12-19) | "Overleaf failed to compile my report. The first error in its log is: [The project needs more compile time. Upgrade to paid plan for faster compile]" | #95 (2026-12-19): "Wrote the LaTeX report (main.tex, 9 sections, 3 appendices, APA bibliography of checked references) [...] and script 14 to build and check a self-contained Overleaf ZIP" |

## What is behind each count

### Times asked again or corrected

| Entry | Date | Task | From the log |
|---|---|---|---|
| #9 | 2026-12-18 | Version control and GitHub | "ok can you reexplain what just happened in simple terms" |
| #11 | 2026-12-18 | Version control and GitHub | "im confused it seems that there are 2? is this on purpose" |
| #12 | 2026-12-18 | Version control and GitHub | screenshot sent; "Explained which repository holds the project" |
| #13 | 2026-12-18 | Version control and GitHub | "from here on out, i need you to be very simple" |
| #18 | 2026-12-18 | Refining the problem statements | "my work is missing [...] i want to commit work as a I go, not one final commit at the end" |
| #23 | 2026-12-18 | Collecting data and recording provenance | "when you say "i left out host details" what does that mean" |
| #31 | 2026-12-18 | Cleaning and preprocessing | "but my professor needs to access the data and see the changes on his own computer." |
| #41 | 2026-12-18 | Exploratory analysis | "this is subjective, what is "unusual", remove htis question. i also dont like 2." |
| #42 | 2026-12-18 | Exploratory analysis | "give me my updated list of sub questions." |
| #43 | 2026-12-18 | Exploratory analysis | "no i only needed 12 subquestions, slim down." |
| #44 | 2026-12-18 | Exploratory analysis | "we shoulndt assume it does it might now" |
| #63 | 2026-12-18 | Prototyping the visualizations | "fix the text size [...] fix the title to be accurate simple and represent the data [...] can you fix the spacing so its accurate" (commit 6573b0e, 2026-12-18, "Fix spacing, title and text size of the Q6 line figure") |
| #74 | 2026-12-19 | Regression models | "you could do 1 amenity because there is no data for 0 amenities." (#73, 2026-12-19, had "flagged amenities = 0 as outside the data") |
| #80 | 2026-12-19 | Regression models | see the errors table |
| #84 | 2026-12-19 | Regression models | see the errors table |
| #87 | 2026-12-19 | The replication package | "the recording is no longer a requirement for the project" |
| #96 | 2026-12-19 | The static report in LaTeX | see the errors table |
| #104 | 2026-12-19 | The interactive HTML report | see the errors table |
| #105 | 2026-12-19 | The interactive HTML report | the five-check prompt of #103 given again after the page was finished |

### Checkpoints failed on the first try

| Entry | Date | Task | From the log |
|---|---|---|---|
| #18 | 2026-12-18 | Refining the problem statements | Parts 1 and 2 checkpoint: "i see that I am missing some things" |
| #26 | 2026-12-18 | Collecting data and recording provenance | End-of-session check: "added a step-0 wrangling-log row (raw data downloaded, unchanged), a codebook note that no variables exist yet" |
| #81 | 2026-12-19 | Regression models | Part 8 checkpoints: "added three worked examples to the yes/no model script [...] created documentation/model_expectations.md for Kate to fill in expected slope directions; reported what is still missing" (worked examples, expected directions, interpretation: 3) |
| #91 | 2026-12-19 | The replication package | Part 9 checkpoints: "flagged [...] that the classmate test needs a real classmate". The record has no later entry showing the classmate test done |
| #96 | 2026-12-19 | The static report in LaTeX | "Overleaf failed to compile my report" |
| #103 | 2026-12-19 | The interactive HTML report | Five-check report: "2 of 10 report figures drawn so far" |

### Times sent back to an earlier part

| Entry | Date | Task where it happened | From the log |
|---|---|---|---|
| #18 | 2026-12-18 | Refining the problem statements | back to Parts 1 and 2: "Filled proposal.md [...] from Parts 1 and 2" |
| #36 | 2026-12-18 | Cleaning and preprocessing | after validation (#35): "i have to go back, i would like to also keep latitude and longitude [...]" ("Revised step 1 [...] re-ran cleaning") |
| #37, #38 | 2026-12-18 | Cleaning and preprocessing | after validation: "Added cleaning step 21 (drop listings with maximum_nights above 1,125; 4 dropped" |
| #53 to #56 | 2026-12-18 | Exploratory analysis | back to cleaning: "Created costs_more_than_predicted as cleaning step 22", then "Kept availability_30 (step 1, 18 columns) and replaced step 22 with above_similar_median" |
| #61, #62 | 2026-12-18 | Prototyping the visualizations | back to cleaning: "Changed cleaning step 5 to drop the 31 listings priced over 10,000" |
| #108 | 2026-12-19 | The static report in LaTeX | back to the LaTeX report after the HTML was published: "put the interactive report address on the title page" |

## Notes on the record

- The prompt log starts on 2026-12-07 with the folder setup. Brainstorming, refining before #18, searching for data, checking viability and preparing the presentation have no log entries.
- Entry #27 is dated 2026-12-19 but sits between entries dated 2026-12-18.
- The wrangling log is rewritten by `scripts/03_clean_data.R` on every run, so it shows only the final steps, not earlier versions. On revisions it has no record; the counts above for cleaning come from the prompt log.
- In the 107 commits before this file, one message contains "Fix": 6573b0e (2026-12-18), "Fix spacing, title and text size of the Q6 line figure". No commit message contains "revert", "correct", "mistake" or "undo".
- Entry #111 (Part 11 confirmation, 2026-12-19) was not written to the log at the time. It was added with this file.
- Assigning each entry to one task was a judgement made for this table. The entry numbers are listed so you can move any of them.
