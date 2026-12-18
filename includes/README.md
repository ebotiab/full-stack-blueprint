# Shared parts of generated files

Jinja files that generated files include; Copier never writes them to a project, because they
live outside `template/` (the include path starts at the repository root:
`{% include 'includes/readme/deploy.md.jinja' %}`).

`workflows/current-main.yml.jinja` provides the production revision check shared by the FastAPI
Cloud and Vercel deploy workflows. It runs with read-only repository access before deploy secrets
become available. The calling job defines `COMMIT` and checks the `revision` step's output.

`readme/` holds the sections a project's documentation needs wherever it lives:

- With `docs=markdown` the generated `README.md` includes them all, so the README is the manual.
- With `docs=zensical` the pages of the documentation site (`docs/*.md`) include them, and the
  README stays short and links to those pages.

Rules for the documentation parts

- No heading of their own: the file that includes a part writes the heading at its level. A part
  with a subheading takes its level from the variable `h` (`{{ h | default('##') }}#`).
- They render without a trailing newline (a closing `{#- … -#}` comment or `{%- endif -%}`), so
  the including file decides the spacing.
- Links to another section go through a variable with the README's anchor as default
  (`{{ agents_link | default('#handing-work-to-agents') }}`); the site's page sets it to a file.
- With `docs=markdown` the README must render exactly as before a change that only moves text:
  compare a generated README before and after.
