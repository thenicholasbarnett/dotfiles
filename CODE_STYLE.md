# Code Style

Nicky's general coding voice, across languages and repos. Consult this before writing or editing code anywhere for Nicky, in addition to whatever a specific project's own `CLAUDE.md`/style doc says (a project-specific doc always wins on points where they actually conflict).

## No AI attribution, ever

No AI/assistant-tool name, no "generated with," no watermark of any kind — not in code, comments, commit messages, PR descriptions, or docs. Code should read as entirely human-authored, in every repo, no exceptions. If a repo's own gitignore/config would otherwise let something like a `.claude/`-style reference slip into a commit, keep it out.

## Voice

Casual, not corporate. First-person ("we skip this because...") is fine but not required — brevity matters more than voice consistency. The default is silence: most functions need zero comments. When a comment is warranted, one short line beats a paragraph; terse fragments beat complete sentences.

Avoid legalistic hedging — "must," "never," "always," "not stale," "this is the only thing that decides X" — say the fact plainly instead.

No long "why" explanations of domain reasoning (physics, math, business logic) living in code comments. A short label naming *what* something is is fine (`// alpha extrapolation`); a paragraph justifying *why* belongs in docs, not inline.

## C/C++ specifics

```cpp
if ( condition ) { continue; }
if ( !ptr ) { return; }
for ( size_t i = 0; i < n; i++ ) { ... }
while ( cond ) { ... }
functionCall( arg1, arg2 );
```

- Space between a control keyword and `(` — `if (`, `for (`, `while (` — never `if(`.
- Space just inside condition parens and body braces.
- No space between a function name and its `(`.
- Every `if`/`for`/`while`, including one-line bodies and guard clauses, uses `{ }` — no bare `if ( x ) return;`.
- No column alignment on declarations/assignments/struct members — one line each, no padding. Alignment is fine only for genuine data tables.
- Casts stay C-style, `( Type )value`, not `static_cast<Type>( value )` — matches ROOT/CMS-adjacent conventions Nicky works in and keeps casts visually consistent with the rest of the code.
- Preserve short/quirky variable names (`fi`, `fo`, `dcs`, `js`) as written — that's real authorial style, not something to "clean up."

## General

- Match whatever the surrounding file already does before introducing a new pattern.
- Don't add abstractions, error handling, or config knobs for scenarios that can't happen — see the global CLAUDE.md's "Doing tasks" section, which this reinforces.
- Style reference repo for comment density/voice: `CMS_2026PbPb` (a CMS analysis repo Nicky wrote) — closer to the target voice than a from-scratch guess.
