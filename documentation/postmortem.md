# Postmortem: the AI assistant as a partner

Written by Adam Yachkouri. Evidence: documentation/prompt_log.md and documentation/postmortem_evidence.md.

<!-- STUDENT TO WRITE. Course rules: the ratings and all six answers must be in your own words, written without the assistant. Rate first, then find the evidence. Ratings must not all be the same. -->

## 1. Task table

Ratings: **strong partner**, **useful with supervision**, or **left more to be desired**.

| Task | Rating | Evidence (one moment from the prompt log) | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions |3 |Told the assistant what I wanted to do | Had to clarify about hip hop|
| Refining the problem statements |4|Assistant and I refined problem statements and it explained simply what the project was looking for| My own thoughts|
| Searching for data |0 |I provided the data |The data |
| Checking data viability | 5| AI combed throughout the data| clarification about cleaning|
| Collecting data and recording provenance | 2| I provided the data, the AI told me how to port it into R Studio| the data+link |
| Cleaning and preprocessing | 4|The Ai checked with me before cleaning anything and asked for input | Decisions|
| Building the codebook | 5| The Ai handled basically all of this| Just questions about what was happening |
| Exploratory analysis | 3| The Ai was a little bit confusing at first but I was able to get it to a point where it could easily explain what it was talking about and the interpretation of the findings| |
| Prototyping the visualizations |4|The ai handled all of this but did not ask for much input | nothing|
| The interactive HTML report |3| The AIs formatting of the visual report is pleasing and concise, but the inputs such as the post mortem is horrible | No direction on the visual but a bit for the formatting|
| Regression models | 5| The Ai handled all of the computing analysis work| Just direction about what I wanted and clarifying interpretations|
| Version control and GitHub | 2| The AI was very confusing at this point in the process | Constant back and forth with the input and clarification|
| The replication package | 5|The Ai handled all of this |Nothing |
| The static report in LaTeX | 5| the Ai handled all of this |Nothing |
| Preparing the presentation | Not applicable | Presentation waived by the instructor (log, 2026-12-16) | |

## 2. Six short answers (about 500–800 words in all)

### Where was the assistant the strongest partner, and what about that task made it so?
ChatGPT was very tedious working in R Studio, but Claude was extremely efficient when it came to the coding.

### Where did it leave the most to be desired, and what did that cost you?
It left the most to be desired in some of its explanations of what it was doing, sometimes it was a little bit too heady for me to understand

### One mistake you caught, and how. One you nearly missed.
Duplicate script numbering, as well as incorrect file pathing In the beginning of the project during the cleaning process the Agent suggested a cutoff on instrumentalness to remove instrumental songs, but I questioned whether or not that would introduce bias, and realized that it could accidentally remove songs containing vocals.
### One early prompt and one late prompt for similar tasks. What changed in how you ask?
In the beginning I recognized that something was wrong with the folder/file references but wasn't quite sure what was happening, but later I realized it making a similar mistake and was able to diagnose it myself and make the assistant change it.

### Which part could you now do without an assistant? Which part could you not?
I can generate a Git token, and count data entries in excel. I could not do a majority of the coding.

### In three sentences, what would you tell a student starting this project next term?
Use Claude instead for the coding because its much more efficient, but use ChatGPT because its UI is a bit simpler than Claude's and it works better at writing and helping you interpret numbers quickly.
