---
name: ste
description: Summarize or explain something in ASD-STE100 Simplified Technical English, at 80% strictness by default or an optional given percentage. With no argument, it rewrites the previous assistant reply in STE. With text, a question, a PR, or a topic, it summarizes or answers that in STE. Use when the user types /ste, $ste, or ste, or asks to "say that in STE", "summarize in ASD-STE100", "simplified technical English", or "STE at N%".
argument-hint: "[percent] [text, question, PR, or topic — empty = the last reply]"
---

# ste — say it in Simplified Technical English

ASD-STE100 (STE) is a controlled English for technical manuals. It uses short sentences, the active voice, and one meaning for each word, so a reader can't misread it. This skill restates content in STE at a set strictness.

## 1. Read the arguments

- **Percentage (optional).** A number from 0 to 100, with or without `%`, anywhere in the arguments. Remove it from the rest. With no number, use **80**.
- **Source.** This is everything left after you remove the number.
  - **Empty:** the source is your previous reply in this conversation. If there is no previous reply, ask the user what to summarize, then stop.
  - **Text or a question:** summarize the text or answer the question.
  - **A PR, branch, file, repo, or system of the user's:** read the real thing first (the diff, README, CLAUDE.md, or code). Don't guess. If it doesn't exist (for example, no PR is open for the branch), say so in one line and explain what does exist.

## 2. Apply the strictness band

Use the highest band that is at or below the percentage.

| Band | Rules |
|---|---|
| **100** | Strict STE. Procedural sentences have no more than 20 words. Descriptive sentences have no more than 25. One instruction per sentence. Active voice only. Approved simple words only: "start," not "commence"; "before," not "prior to"; "make sure," not "ensure"; "use," not "utilize." One word means one thing. Use the same word for the same thing each time. No contractions, idioms, or phrasal verbs that you can replace. Use numbered steps for procedures. |
| **80** (default) | STE structure, with some plain-English words allowed. Sentences have about 25 words or fewer. Active voice, one idea per sentence, and the same word for the same thing. Common everyday words are fine even when they are not on the STE word list. Some flow between sentences is fine. No idioms. |
| **60** | Short and plain. Active voice and one idea per sentence are still the main rules. Contractions and a few common idioms are fine. The word rules are loose. |
| **below 50** | The user's normal plain voice: short sentences and everyday words. STE rules don't apply. |

At every level, technical names stay exact. Keep table, file, function, and resource names as they are, in backticks. STE allows technical names. Define an unavoidable technical term inline, once.

## 3. Write it

- **First line:** the level used, exactly `STE <N>%`, alone on the line.
- Then the summary. Keep every fact that matters from the source. Add no new facts and no new opinions. Remove repetition, hedging, and filler.
- Make it as short as the content allows. There is no fixed word count and no fixed shape. A short source can be two sentences. A long source can have a numbered list.
- Use a numbered list for steps, issues, or several separate items. Use plain paragraphs for everything else. Use no headers if the summary is under about 200 words.
- If the source has a caveat, open question, or next action, keep it, in one sentence.
- Do not offer a deeper version or a different percentage at the end. The user knows they can ask.
