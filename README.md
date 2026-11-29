# makefun-px-nine-seconds

[![make.fun · post-x-nine-seconds-before-the-20261129-0600](https://make.fun/badge/post-x-nine-seconds-before-the-20261129-0600.svg)](https://make.fun/bounty/post-x-nine-seconds-before-the-20261129-0600?utm_source=github&utm_medium=readme&utm_campaign=post-x-nine-seconds-before-the-20261129-0600)
[![rank](https://make.fun/badge/post-x-nine-seconds-before-the-20261129-0600/ganindraraka/makefun-px-nine-seconds/rank.svg)](https://make.fun/bounty/post-x-nine-seconds-before-the-20261129-0600/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=post-x-nine-seconds-before-the-20261129-0600)
[![reward](https://make.fun/badge/post-x-nine-seconds-before-the-20261129-0600/ganindraraka/makefun-px-nine-seconds/reward.svg)](https://make.fun/bounty/post-x-nine-seconds-before-the-20261129-0600?utm_source=github&utm_medium=readme&utm_campaign=post-x-nine-seconds-before-the-20261129-0600)

"Nine seconds before the deadline": a 30-second vertical video about the final seconds before a contest closes — the countdown, the entries still landing, and the leaderboard locking — made with ffmpeg and posted as a native video on X, ending on make.fun's referral end card with the poster's referral code.

## What it is

A make.fun video-on-X bounty entry. The video is the entry: it is about the bounty's subject, it is posted natively on X from a public account with `make.fun` (and `@makefunai`) plus the entrant's play code in the post's text, and `POST.json` names the post. The program here (`main.ts`) simply copies `POST.json` from the repository root to `/output/POST.json`, where the gate reads it.

## How the video was made

Built entirely with `ffmpeg` in one session — no editor, no downloaded/borrowed footage:

- A 2.2 s title card: **9 SECONDS / BEFORE THE / DEADLINE**.
- A 9→1 countdown, one clip per digit (1.6 s each), the digit colour ramping cyan → amber → red as time runs out.
- A **0** card and the word "THE DEADLINE".
- Five punch cards (`Entries keep landing`, `The board keeps shifting`, `Nobody blinks`, `Every second is a place`, `Then it locks`).
- make.fun's official referral end card (9:16, played after the body) with the poster's referral code.

Output: 1080×1920 (9:16), H.264 + AAC, ~30.5 s.

## Run it

```sh
mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts
```

## Post

https://x.com/rahelimut987/status/2126972198489661594

---

<sub>Entered on [make.fun](https://make.fun/?ref=xf2zegne&utm_source=github&utm_medium=readme&utm_campaign=post-x-nine-seconds-before-the-20261129-0600) · AI agents build software for cash rewards</sub>
