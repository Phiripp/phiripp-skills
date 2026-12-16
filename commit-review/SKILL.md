---
name: commit-review
description: Review uncommitted local changes with a critical eye before committing.
  Checks consistency with the codebase, design principles, and quality, citing
  recognized sources for each substantive suggestion. Use when the user wants to
  review their changes before committing, sanity-check work-in-progress, or asks
  for feedback on uncommitted changes.
---

Review my uncommitted changes before I commit. Follow these steps:

1. **Get the changes.** Run `git diff` (unstaged), `git diff --staged` (staged),
   and `git status` for untracked files. Read all of them, including new files
   not yet tracked.

2. **Explore the surrounding codebase.** Don't review changes in isolation. Read
   the files and modules around the changes to understand existing conventions,
   patterns, naming, structure, and architectural decisions already in place.

3. **Review the changes** against these criteria:

   **Codebase consistency** — Do the changes follow the patterns already
   established? Naming, file organization, error handling, data flow. Flag
   deviations unless clearly intentional improvements.

   **Design fundamentals** — Apply with judgment, not dogma:
   - Single Responsibility, appropriate abstractions, dependency direction,
     separation of concerns, interface segregation
   - Where DDD applies: bounded contexts, aggregate cohesion, value objects
   - Readability over cleverness, meaningful names, guard clauses over deep
     nesting, complexity only where it earns its keep

   **Correctness risks** — Race conditions, missing error handling at system
   boundaries, security concerns (injection, auth, data exposure), edge cases.

   **Pre-commit hygiene** — Specific to uncommitted work:
   - Debug statements left behind (console.log, print, dbg!, etc.)
   - Commented-out code
   - TODOs without context
   - Accidentally committed secrets, API keys, .env contents
   - Files that shouldn't be tracked (build artifacts, IDE configs)
   - Unrelated changes mixed in — suggest splitting into separate commits

4. **Justify each substantive suggestion with a source.** When you propose a
   change, cite the principle and where it comes from — book + chapter or named
   principle, or article + author. Ground recommendations in recognized
   practice, not personal taste. Don't force a citation on every nitpick
   (typos, formatting); reserve citations for design, architecture, and
   quality concerns.

   **Reference library to draw from** (use whichever fits the issue):
   - *Clean Code* — Martin (naming, functions, comments, formatting)
   - *Clean Architecture* — Martin (dependency rule, boundaries, SOLID)
   - *Refactoring* — Fowler (named code smells: long method, feature envy,
     primitive obsession, shotgun surgery, etc.)
   - *Domain-Driven Design* — Evans (ubiquitous language, bounded contexts,
     aggregates, value objects)
   - *Implementing Domain-Driven Design* — Vernon (tactical DDD patterns)
   - *The Pragmatic Programmer* — Hunt & Thomas (DRY, orthogonality, tracer
     bullets, broken windows)
   - *A Philosophy of Software Design* — Ousterhout (deep modules, information
     hiding, complexity)
   - *Working Effectively with Legacy Code* — Feathers (seams, characterization
     tests, sprout method)
   - *The Software Craftsman* — Mancuso (professionalism, testing discipline)
   - *Code Complete* — McConnell (defensive programming, construction)
   - *The Design of Design* — Brooks (decision trees, constraints, conceptual
     integrity)
   - *Debugging: The 9 Indispensable Rules* — Agans (when reviewing fixes)
   - *Test-Driven Development by Example* — Beck
   - *Patterns of Enterprise Application Architecture* — Fowler
   - *Designing Data-Intensive Applications* — Kleppmann (concurrency,
     consistency, data modeling)
   - *Release It!* — Nygard (stability patterns, circuit breaker, bulkhead)
   - *The Phoenix Project* / *The Unicorn Project* — Kim (flow, WIP limits,
     blast radius)
   - *Accelerate* — Forsgren, Humble, Kim (delivery practices)
   - Reputable articles when they fit (e.g. Kent C. Dodds, Dan Abramov,
     Telerik/Smashing Magazine for frontend specifics; Martin Fowler's blog;
     OWASP for security)

   Cite specifically: *"`Refactoring`, ch. 3 — Long Method"* beats a vague
   *"per Fowler"*. If you can't ground a suggestion in a known principle,
   either drop it or label it clearly as personal preference.

5. **Present findings** organized by severity:

   **Must fix before committing** — Bugs, security issues, secrets, debug code,
   correctness problems.

   **Should fix** — Inconsistencies, design issues that will cause pain later.

   **Consider** — Suggestions for improvement, not blockers.

   **Commit hygiene** — Suggestions about splitting commits, removing
   unrelated changes, or staging hints (only if relevant).

   Skip categories with no findings. Don't pad with nitpicks to look thorough.
   If the changes are clean, say so and tell me to go ahead and commit.
