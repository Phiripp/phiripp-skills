---
name: pr-review
description: Review the current branch's changes against main with a critical eye.
  Checks for codebase consistency, design principles, and code quality, citing
  recognized sources for each substantive suggestion. Use when the user wants a
  code review, PR review, or asks to review their changes before merging.
---

Review my current branch's changes. Follow these steps:

1. **Get the diff.** Compare the current branch against main (or the base branch
   if specified). Understand every change — additions, modifications, deletions.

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

4. **Justify each substantive suggestion with a source.** When you propose a
   change, cite the principle and where it comes from — book + chapter or named
   principle, or article + author. The goal is to ground recommendations in
   recognized practice, not personal taste. Don't force a citation on every
   nitpick (typos, formatting); reserve citations for design, architecture,
   and quality concerns.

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

   **Must fix** — Bugs, security issues, correctness problems.

   **Should fix** — Inconsistencies, design issues that will cause pain later.

   **Consider** — Suggestions for improvement, not blockers.

   Skip categories with no findings. Don't pad with nitpicks to look thorough.
   If the code is solid, say so.
