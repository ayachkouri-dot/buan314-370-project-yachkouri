# Postmortem: the AI assistant as a partner

Written by Adam Yachkouri. Evidence: documentation/prompt_log.md and documentation/postmortem_evidence.md.

## 1. Task table

Ratings: **strong partner**, **useful with supervision**, or **left more to be desired**.

| Task | Rating | Evidence (one moment from the prompt log) | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions |Useful with supervision |"yeah we'll substitute hip hop for rap|
| Refining the problem statements |Useful with supervision|"show the essence of a descriptive statement predictive statement and prescriptive statement all together"| My own thoughts|
| Searching for data |Useful with supervision|"also this is the data set we working wit"|The data|
| Checking data viability | Strong partner|"but it might remove songs that aren't instrumentals"| clarification about cleaning|
| Collecting data and recording provenance |Strong partner|"I just paste this into R Studio to download?"| the data+link |
| Cleaning and preprocessing |Strong partner|"approved." Approval of proposed cleaning clarified decisions| Decisions|
| Building the codebook |Strong partner|"why both called 3"| Just questions about what was happening|
| Exploratory analysis | Useful with supervision|"I approved the EDA plan. My Expectations are:"| My expectations|
| Prototyping the visualizations |Strong partner|"are we generating those graphs in r as well?" | nothing|
| The interactive HTML report |Left more to be desired| The AIs formatting of the visual report is pleasing and concise, but the inputs such as the post mortem is horrible | No direction on the visual but a bit for the formatting|
| Regression models | Strong partner| The Ai handled all of the computing analysis work| Just direction about what I wanted and clarifying interpretations|
| Version control and GitHub | Left more to be desired|"do I select create a git repository"| Constant back and forth with the input and clarification|
| The replication package | Strong partner|the run_all.R creation from Claude|Nothing |
| The static report in LaTeX | Strong partner| the Ai handled all of this |Nothing |
| Preparing the presentation | Not applicable | "the presentation is no longer required"|update on requirement |

## 2. Six short answers (about 500–800 words in all)

### Where was the assistant the strongest partner, and what about that task made it so?
ChatGPT was very tedious working in R Studio, but Claude was extremely efficient when it came to the coding, as I used Claude Code, so I assume its capabilities in writing code and projects like this higher than ChatGPT which seems to be more of an all purpose tool. However ChatGPT was a very strong partner in explaining where it was in the process as well as helping me understand numbers and Claude Code's UI. 

### Where did it leave the most to be desired, and what did that cost you?
It left the most to be desired in some of its explanations of what it was doing, sometimes it was a little bit too heady for me to understand. That cost me the ability to provide better input at each point of the project because I didn't fully understand some of the things it was doing.

### One mistake you caught, and how. One you nearly missed.
Duplicate script numbering, as well as incorrect file pathing In the beginning of the project during the cleaning process the Agent suggested a cutoff on instrumentalness to remove instrumental songs, but I questioned whether or not that would introduce bias, and realized that it could accidentally remove songs containing vocals. I'm glad this mistake came early on in the process because had the coding fully gotten underway I most likely would have overlooked such a thing. Another mistake that I ran into with ChatGPT is when it creates the titles for new scripts/folders it can actually kind of duplicate them or misname them (early prompt:"oh I think you did something that created another folder that isn't in BUAN PROJECT FOLDER"), often times including scripts/ in the actual title of the script. This was something I noticed immediately but didn't think mattered until we were doing the figures formatting and it referenced the incorrect name, so I had to address the issue and explain how to move forward. (Later prompt: "lets just change that code to reference the proper name")

### One early prompt and one late prompt for similar tasks. What changed in how you ask?
In the beginning I recognized that something was wrong with the folder/file references but wasn't quite sure what was happening, but later I realized it making a similar mistake and was able to diagnose it myself and make the assistant change it. I think I became slowly more aware of what it was doing with coding as we approached the hand off to Claude, at which point when I gave it to Claude the term hand off is fitting because it almost felt like I gave the ball to the running back and let it go the rest of the way when it came to coding. Compared to ChatGPT though it was like for every single sub part I was meticulously going back and forth with it and inputting in RStudio and such.

### Which part could you now do without an assistant? Which part could you not?
I can generate a Git token, and count data entries in excel. I could not do a majority of the coding. I am genuinely certain that if it were not for the creation of AI in the first place I would have never even been able to take a course like this, which is something I value about AI that I know others detest, it lets you do things that you would otherwise not have the capability of even beginning.

### In three sentences, what would you tell a student starting this project next term?
Use Claude instead of ChatGPT for the coding. Claude is a much more efficient workflow. However use ChatGPT because its UI is a bit simpler than Claude's and it works better at writing and helping you interpret numbers quickly, that way you can stay a bit more on top of the project in the sense of providing input.
