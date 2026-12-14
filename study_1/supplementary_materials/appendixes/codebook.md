# Codebook

The data file is the LimeSurvey export, a CSV file with question codes as column names and answer codes as values. The export must contain answer codes, not answer texts. The analysis script is `study1_analysis.qmd`. Its import step reads the export, renames subquestion columns such as `Q9[EID1]` to `Q9_EID1` (the form used below), and builds the variables of Part 2. Its preparation step consists of the import step and the two exclusions of Part 3.

## Part 1. Columns in the export

### System columns (added by LimeSurvey)

| Column | Content | Use |
|---|---|---|
| `id` | Response ID, in order of arrival | Keeps the first response per Prolific ID (Part 3) |
| `submitdate` | Date and time of submission | Not analyzed |
| Other system columns (for example `lastpage`, `startlanguage`, `seed`) | Set by LimeSurvey | Not analyzed |

### Random assignment (computed by LimeSurvey once per participant and not shown to participants)

| Column | Content | Values |
|---|---|---|
| `cond1` | Condition, drawn at random from 1 to 4 with equal probability (simple randomization) | 1 = Neutral control, 2 = Guilt only, 3 = Guilt and Neutral promise, 4 = Guilt and Relief promise |

### Demographic questions and bot check (all participants)

| Column | Question | Values |
|---|---|---|
| `Q1` | Please enter your Prolific ID | Text. Used only to find second responses from the same Prolific ID (Part 3). The preparation step deletes it right after that exclusion, before the analyses |
| `Q2` | What is your gender? | 1 = man, 2 = woman, `-oth-` = other |
| `Q2_other` | Gender, other (text) | Text. Not analyzed |
| `Q3` | Tyler fell and broke his leg. What did Tyler break? (bot check) | Text. Passed if the answer contains the word "leg" or "legs" (any capitalization) |
| `Q4` | Which year were you born? | `AO01` = 2008, `AO02` = 2007, … `AO82` = 1927. Year of birth = 2009 - code number |
| `Q5` | Where would you place yourself along the political spectrum? | 1 = extremely conservative, 2 = conservative, 3 = slightly conservative, 4 = moderate/middle of the road, 5 = slightly liberal, 6 = liberal, 7 = extremely liberal |
| `Q6` | Are you of Hispanic, Latino, or Spanish origin? | 1 = yes, 0 = no. Not analyzed |
| `Q7` | With which race do you most strongly identify? | 1 = White or Caucasian, 2 = Black or African American, 3 = American Indian, Eskimo, or Aleut, 4 = Asian or Pacific Islander, 5 = Multiracial, `-oth-` = other. Not analyzed |
| `Q7_other` | Race, other (text) | Text. Not analyzed |
| `Q8` | What is your highest level of education? | 1 = less than a high school diploma, 2 = high school diploma or GED, 3 = some college, but no degree, 4 = associate's degree, 5 = bachelor's degree, 6 = graduate or professional degree |

### Environmental self-identity (all participants, items in random order)

| Column | Item | Values |
|---|---|---|
| `Q9_EID1` | I see myself as an environmentally-friendly person | 1 = strongly disagree, 2 = disagree, 3 = somewhat disagree, 4 = neutral, 5 = somewhat agree, 6 = agree, 7 = strongly agree |
| `Q9_EID2` | I am the type of person who acts in an environmentally-friendly way | same |
| `Q9_EID3` | Acting environmentally-friendly is an important part of who I am | same |

### Filler task (all participants, five remote associates triads in random order)

| Column | Triad | Values |
|---|---|---|
| `Q10a` to `Q10e` | LOSER/THROAT/SPOT, SHOW/LIFE/ROW, NIGHT/WRIST/STOP, DUCK/FOLD/DOLLAR, DEW/COMB/BEE | Text, a fourth word that forms a compound word with all three words of the triad, or "UNSURE". Not analyzed |

### Vote (all participants)

| Column | Question | Values |
|---|---|---|
| `Q14` | After reading the mission statement of both companies, which one would you like to support? | 1 = Company A, 2 = Company B. Not analyzed |

### Experienced guilt and pride (all participants, items in random order)

The Neutral control condition (`cond1` = 1) answered `Q17` right after the vote. The three conditions with the guilt manipulation (`cond1` = 2, 3 or 4) answered `Q16` right after the feedback. The import step takes the answers from `Q17` for `cond1` = 1 and from `Q16` for `cond1` = 2, 3 or 4, and stores both in the same variables (Part 2).

| Column | Item | Values |
|---|---|---|
| `Q16_G1`, `Q17_G1` | Guilty | 1 = very slightly or not at all, 2 = a little, 3 = moderately, 4 = quite a bit, 5 = extremely |
| `Q16_G2`, `Q17_G2` | Regretful | same |
| `Q16_G3`, `Q17_G3` | Remorseful | same |
| `Q16_P1`, `Q17_P1` | Proud | same |
| `Q16_P2`, `Q17_P2` | Content | same |
| `Q16_P3`, `Q17_P3` | Pleased with myself | same |

The feedback page (`Q15`) and the three pages of the promise (`PM1`, `PMneutral`, `PMpositive`) only display text. They are not analyzed.

### Mood repair motivation (all participants, items in random order)

The instruction read "Please read each statement and indicate how much you agree or disagree with it right now."

| Column | Item | Values |
|---|---|---|
| `MoodRepair_1` | I have little motivation to do anything about this mood. | 1 = strongly disagree, 2 = disagree, 3 = somewhat disagree, 4 = neither agree nor disagree, 5 = somewhat agree, 6 = agree, 7 = strongly agree. Reverse scored |
| `MoodRepair_2` | I want to feel better fast, so I'll do something as soon as I can to improve my mood. | same |
| `MoodRepair_3` | I'm not interested in trying to cheer up. | same. Reverse scored |
| `MoodRepair_4` | I want to do something to specifically improve my mood. | same |
| `MoodRepair_5` | I will try to feel better than I do right now. | same |

### Anticipated mood (all participants, items in the order below)

The instruction read "Please think about the rest of this survey. How do you expect to feel? Choose the answer that best describes how you expect to feel."

| Column | Item | Values |
|---|---|---|
| `AMC_1` | How do you expect to feel during the rest of this survey? | 1 = very depressed and sad, 2 = quite depressed and sad, 3 = moderately depressed and sad, 4 = slightly depressed and sad, 5 = neither sad nor happy, 6 = slightly happy and pleased, 7 = moderately happy and pleased, 8 = quite happy and pleased, 9 = very happy and pleased |
| `AMC_2` | How do you expect to feel at the end of this survey? | same |

### Feedback perception (all participants)

| Column | Question | Values |
|---|---|---|
| `Q26` | The carbon footprint of the company I voted for was: | 1 = extremely bad, 2 = moderately bad, 3 = slightly bad, 4 = neither good nor bad, 5 = slightly good, 6 = moderately good, 7 = extremely good, 9999 = N/A (I wasn't given any information about the company's carbon footprint) |

### Picture choice (Guilt and Neutral promise and Guilt and Relief promise conditions, pictures in random order)

| Column | Question | Values |
|---|---|---|
| `PictureChoiceNeutral` | Choose the picture that makes the least difference to how you feel. Only `cond1` = 3 | 1 = Cups 2, 2 = Fence 2, 3 = Rocks 5, 4 = Paperclips 4 (OASIS image names). Not analyzed |
| `PictureChoiceRelief` | Choose the picture that makes you feel the best. Only `cond1` = 4 | 1 = Cat 5, 2 = Penguins 2, 3 = Beach 6, 4 = Siblings 1 (OASIS image names). Not analyzed |

## Part 2. Variables built by the analysis script

| Variable | Built from | Meaning |
|---|---|---|
| `id` | `id` | Response ID |
| `prolific_id` | `Q1` | Prolific ID without spaces at the start or the end. Used only to find second responses (Part 3). Deleted right after that exclusion, before the analyses |
| `cond`, `condition` | `cond1` | Condition, as a number from 1 to 4 and as its name |
| `guilt` | `cond` | Guilt manipulation. 1 = conditions 2 to 4, 0 = Neutral control condition. MC1 and H1 (Guilt only vs. Neutral control), E3 (all four conditions) |
| `relief` | `cond` | Relief promise. 1 = Guilt and Relief promise, 0 = the other conditions. MC2 and H2 (vs. Guilt only), E1 and E2 (vs. Guilt and Neutral promise) |
| `neutral` | `cond` | Neutral promise. 1 = Guilt and Neutral promise, 0 = the other conditions. MC3 and H3 (vs. Guilt only) |
| `eid_1` to `eid_3`, `eid` | `Q9_EID1` to `Q9_EID3` | Environmental self-identity, mean of three items (1 to 7). Covariate. E3 uses it z-scored (`eid_z`) |
| `guilt_exp_1` to `guilt_exp_3`, `guilt_exp` | `Q17_G1` to `Q17_G3` (Neutral control) or `Q16_G1` to `Q16_G3` (conditions 2 to 4) | Experienced guilt, mean of three items (1 to 5). MC1, E3 |
| `pride_exp_1` to `pride_exp_3` | `Q17_P1` to `Q17_P3` (Neutral control) or `Q16_P1` to `Q16_P3` (conditions 2 to 4) | Experienced pride items (1 to 5). No score is computed. The items count only for the rule on incomplete responses (Part 3) |
| `repair_motiv_1` to `repair_motiv_5`, `repair_motiv` | `MoodRepair_1` to `MoodRepair_5` | Mood repair motivation, mean of five items (1 to 7). Items 1 and 3 are reversed first (8 - answer). H1 to H3, E1 |
| `antmood_exp_1`, `antmood_exp_2`, `antmood_exp` | `AMC_1`, `AMC_2` | Anticipated mood, mean of two items (1 to 9). MC2, MC3, E2 |
| `gender` | `Q2` | "man", "woman" or "other". Covariate, entered as two dummy variables (woman, other) with man as the reference category |
| `age` | `Q4` | Age in years = 2026 - year of birth. 2026 is the year of data collection (`survey_year` in the script). Covariate |
| `edu` | `Q8` | Education (1 to 6). Covariate |
| `pol` | `Q5` | Political orientation (1 = extremely conservative, 7 = extremely liberal). Covariate |
| `bot_check`, `bot_pass` | `Q3` | Answer to the bot check, and TRUE if the answer contains the word "leg" or "legs" (any capitalization). Used only in the sensitivity analysis S1 |
| `feedback_perception` | `Q26` | Feedback perception (1 to 7). The answer 9999 (N/A) becomes a missing value. Manipulation check of the feedback, successful if the mean is below 4 in each of the three conditions with the guilt manipulation |

Each outcome (`guilt_exp`, `antmood_exp`, `repair_motiv`) is divided by its standard deviation pooled within the four conditions (`guilt_exp_d`, `antmood_exp_d`, `repair_motiv_d`). The coefficient of each 0/1 condition variable is therefore a Cohen's *d*.

## Part 3. Exclusions

1. Incomplete responses. A response counts as incomplete if it has a missing value on `cond`, on any item of environmental self-identity, experienced guilt, experienced pride, mood repair motivation or anticipated mood, or on `gender`, `age`, `edu` or `pol`.
2. Second responses from the same Prolific ID (`Q1`). Among the responses that remain after step 1, the first response (the lowest `id`) is kept.

Right after step 2, the preparation step deletes the Prolific ID.

Nobody is excluded on the bot check or on feedback perception. The sensitivity analysis S1 repeats H1 to H3 without the participants who failed the bot check.
