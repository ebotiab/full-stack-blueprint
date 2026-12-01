# Contracts that machines check

A project has parts that must agree. The visor must call the API the way the API expects. The
code must ask the database for columns that exist. When two parts stop agreeing, the usual way
to find out is a bug in production.

The template turns each of those agreements into a **contract that a machine checks**. When a
part drifts, a check fails within minutes and names the problem.

This matters most with coding agents. An agent cannot notice a mistake by intuition. It can read
a failed check and fix it.

## The chain

```mermaid
flowchart TD
    code["Python code, with types<br/>the API"]
    openapi["openapi.json<br/>the API's schema"]
    types["schema.d.ts<br/>TypeScript types"]
    visor["The visor's calls to the API"]
    db[("A real PostgreSQL")]
    code -- "generates" --> openapi
    openapi -- "generates" --> types
    types -- "type-check" --> visor
    code -- "is tested against" --> db
```

Every arrow is checked by `make check` and by the CI. Change one end, and the other end stops
passing until it follows.

## The layers

### Types

A *type* says what kind of value something is: this function takes a number and returns a list
of stops. A *type checker* reads the code without running it. It reports where the pieces do not
fit, such as text passed where a number is expected.

The API is typed Python, checked by pyright or ty. The visor is TypeScript, checked by its
compiler. A whole class of mistakes is caught before any test runs.

### The OpenAPI schema

[OpenAPI](https://www.openapis.org) is a standard format that describes an API: its routes, what
each one takes and what it returns. FastAPI writes this description from the code itself.

The project saves it as `backend/openapi.json` and commits it with the code. A check fails if
the committed file does not match what the code would generate now. So the file is always true,
and a pull request that changes the API shows the change to the contract in its diff.

### A client generated from the schema

The visor does not describe the API by hand. Its TypeScript types
(`frontend/src/api/schema.d.ts`) are generated from `openapi.json`. If the API renames a field
and the visor still uses the old name, the visor stops compiling.

One command regenerates both files after an API change:

```bash
make types
```

### Tests against a real database

Many projects test against a fake database. It is faster to set up, and it accepts queries the
real one would reject. Here the tests run the real SQL against a real PostgreSQL 18: in Docker
on your computer, as a service in the CI. A query with a typo
in a column name fails a test, not a user's request.

### Browser tests

Playwright opens the visor in a real browser, at a desktop and a phone size. It clicks and types
as a person would, and checks what appears on the screen.

These tests check the visor, not the API. They answer the visor's `/api` requests themselves,
through one helper, so they need neither the API nor the database:

```ts
await mockApi(page, {
  'GET /api/messages': { json: [{ id: 1, text: 'Hello from the test', created_at: '2026-11-18T10:05:00Z' }] },
})
```

### The CI

The CI (continuous integration) runs all of the above on every pull request, on GitHub's
machines. It has two halves, `Backend` and `Frontend`, and skips the half a pull request cannot
affect. Once `main` is protected, a pull request merges only when both pass.

The CI runs the same `make` targets as your computer. Both always agree on what passing means.

## What `make check` runs

A project generated with the defaults runs these 15 steps. A documentation site
(`docs=zensical`) adds one more: its build.

| Step | What it catches |
| --- | --- |
| File names unique ignoring case | Two files that are one file on macOS and Windows, and two on Linux. |
| Python format (ruff format) | Code that is not in the project's one style. |
| Python lint (ruff check) | Likely bugs, such as SQL built by pasting text together. |
| Workflows (zizmor) | Security problems in the GitHub Actions workflows. |
| Python types (pyright) | Pieces of the API that do not fit together. |
| OpenAPI schema up to date | An API that changed while `openapi.json` did not. |
| Python tests (pytest + PostgreSQL) | Behaviour that broke, and SQL the real database rejects. |
| Agent instructions and skills | A file that Codex or Claude Code would no longer find, or an `AGENTS.md` longer than Codex reads. |
| Visor format (oxfmt) | Code that is not in the project's one style. |
| Visor lint (oxlint) | Likely bugs in the visor. |
| Visor types (tsc) | A call to the API that no longer matches the API. |
| API types up to date | An `openapi.json` that changed while `schema.d.ts` did not. |
| Visor unit tests (Vitest) | Plain logic that broke. |
| Visor build (vite build) | A visor that would not build for production. |
| Visor browser tests (Playwright) | A screen that no longer does what a person expects. |

The command keeps going after a failure and ends with a summary, one line per step.

## What it looks like when a contract breaks

Suppose an agent renames `text` to `title` in the example route's response, and forgets the
rest. This is what a real project prints.

**1. `make check` compares.** It regenerates nothing by itself. Two steps fail:

```text
backend/openapi.json is out of date: run 'make types' and commit the result.
…
  FAIL  OpenAPI schema up to date (backend/openapi.json) (2s)
  FAIL  Python tests (pytest + PostgreSQL) (3s)
```

The schema no longer matches the code, and the test that reads `text` no longer finds it.

**2. After `make types`, the visor's types have `title`.** Now the visor's compiler points at
the exact line that still reads `text`:

```text
src/App.tsx(36,24): error TS2339: Property 'text' does not exist on type
  '{ id: number; title: string; created_at: string; }'.
…
  FAIL  Visor types (tsc) (1s)
```

**3. The agent fixes the test and that line.** The checks pass, and the mistake never left its
machine.

No one had to remember that the visor used that field.
