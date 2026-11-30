# Contracts that machines check

A project has parts that must agree with each other: the visor must call the API the way the API
expects, the code must ask the database for columns that exist. When two parts stop agreeing, the
usual way to find out is a bug in production.

The template makes each of those agreements a **contract that a machine checks**. When a part
drifts, a check fails within minutes and names the problem. This matters with coding agents more
than ever: an agent cannot notice a mistake by intuition, but it can read a failed check and fix
it.

## The chain

```mermaid
flowchart LR
    code["Python code<br/>with types"] -- "generates" --> openapi["openapi.json<br/>the API's schema"]
    openapi -- "generates" --> types["schema.d.ts<br/>TypeScript types"]
    types -- "type-checks" --> visor["The visor's<br/>calls to the API"]
    code -- "tested against" --> db[("A real<br/>PostgreSQL")]
```

Each arrow is checked by `make check` and by the CI.

## The layers

### Types

A type says what kind of value something is: this function takes a number and returns a list of
stops. A **type checker** reads the code without running it and reports where the pieces do not
fit, such as passing text where a number is expected.

The API is typed Python, checked by pyright or ty. The visor is TypeScript, checked by its
compiler. A whole class of mistakes is caught before any test runs.

### The OpenAPI schema

[OpenAPI](https://www.openapis.org) is a standard format for describing an API: its routes, what
each one takes and what it returns. FastAPI writes this description from the code itself.

The project saves it as `backend/openapi.json` and commits it with the code. A check fails if the
committed file does not match what the code would generate now. So the file is always true, and a
pull request that changes the API shows the change to the contract in its diff.

### A client generated from the schema

The visor does not write its calls to the API by hand. Its TypeScript types
(`frontend/src/api/schema.d.ts`) are generated from `openapi.json`. If the API renames a field
and the visor still uses the old name, the visor stops compiling.

One command regenerates both files after an API change:

```bash
make types
```

### Tests against a real database

Many projects test against a fake database, which is faster to set up and accepts queries the
real one would reject. Here the tests run the real SQL against a real PostgreSQL, the same
version as production: locally in Docker, and in the CI as a service. A query with a typo in a
column name fails a test, not a user's request.

### Browser tests

Playwright opens the visor in a real browser, clicks and types as a person would, and checks what
appears on the screen.

### The CI

The CI (continuous integration) runs all of the above on every pull request, on GitHub's
machines. The repository is set so that a pull request can only merge when the CI passes. The CI
runs the same `make` targets as your machine, so both always agree on what passing means.

## What it looks like when a contract breaks

Suppose an agent renames `name` to `title` in an API response and forgets the visor:

1. `make check` regenerates nothing by itself; it compares. The step
   "OpenAPI schema up to date" fails and says to run `make types`.
2. After `make types`, the visor's types have `title`. The step "Visor types (tsc)" fails at the
   exact line that still reads `name`.
3. The agent fixes that line, the checks pass, and the mistake never left its machine.

No one had to remember that the visor used that field.
