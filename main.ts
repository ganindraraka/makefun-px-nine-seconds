// entrypoint for make.fun's "Nine seconds before the deadline" video-on-X bounty.
//
// The bounty scores the X post this repository names, not this program: the gate reads
// POST.json from /output and then reads the post it points at. All this program has to do
// is carry POST.json from the repository root into /output, where the gate looks for it.
//
// It does that in three small, deliberate steps: read the root POST.json, check that it
// actually names an X post (so a leftover placeholder never slides through as "valid"), and
// write it out. Standard library only, no network, no clock, no paths outside the repo, so
// the two runs the gate makes write the same bytes.

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

const BOT_DIR = process.env.MAKEFUN_BOT_DIR ?? '/bot';
const OUTPUT_DIR = process.env.MAKEFUN_OUTPUT_DIR ?? '/output';
const POST = join(BOT_DIR, 'POST.json');
const OUT = join(OUTPUT_DIR, 'POST.json');

// An X post address we are willing to hand in: a status URL on x.com or twitter.com.
const X_POST = /^https?:\/\/(?:www\.)?(?:x|twitter)\.com\/[^/]+\/status\/\d+/;

function loud(message: string): never {
  console.error(`nine-seconds entry: ${message}`);
  process.exit(1);
}

// 1. read the post address this entry names
let raw: string;
try {
  raw = readFileSync(POST, 'utf8');
} catch (err) {
  loud(`could not read ${POST} (${(err as Error).message})`);
}

// 2. it must name a post, not the starter's placeholder
let url: string;
try {
  url = String((JSON.parse(raw) as { url?: unknown }).url ?? '');
} catch {
  loud(`${POST} is not valid JSON`);
}
if (!url) loud(`${POST} names no post (no "url")`);
if (!X_POST.test(url)) loud(`${POST} does not name an X post: ${url}`);

// 3. write it out as-is, so the gate reads exactly the address posted
mkdirSync(OUTPUT_DIR, { recursive: true });
try {
  writeFileSync(OUT, raw.endsWith('\n') ? raw : raw + '\n');
} catch (err) {
  loud(`could not write ${OUT} (${(err as Error).message})`);
}
