---
name: "explain-bottoms-up"
description: "Explain a topic extremely bottoms up, in plain simple English, so one read gives a strong 'now I really get it' feeling. Only when the user types /explain-bottoms-up."
disable-model-invocation: true
---

# Explain bottoms up

Explain the topic the user gave (the skill argument; if none, the thing we were just discussing) extremely bottoms up, in plain simple English, in a way that is extremely simple to read once and then you get it. The reader should finish with a strong feeling of "wow, I really get it this time".

## How

1. **Start from the problem.** Before naming the thing, say what situation makes it necessary and what goes wrong without it.
2. **Build upward in small steps.** Each step uses only what earlier steps already explained.
3. **Define every term the first time it appears,** in everyday words. Never use a term before it is defined.
4. **Use one small running example** from start to end, ideally from this codebase. Don't switch examples halfway.
5. **Plain words, short sentences.** Prefer "it does X" over jargon. No filler, no hedging, no history lessons.
6. **End with a recap of 3 lines or fewer** that the reader can re-read to get the whole thing back.

## Don't

- Don't start with a definition or an analogy that needs its own explaining.
- Don't list every edge case; mention one only if skipping it would mislead.
- Don't pad to look thorough. Shorter and clear beats longer and complete.
