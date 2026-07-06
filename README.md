# editor-defaults

Editor defaults for indentation and whitespace, with per-language overrides for Python, Go, Rust, TypeScript, shell, YAML, JSON, Markdown, Makefiles, and cron files.

Install the bundled `.editorconfig` into a repository:

    scripts/install-editorconfig.sh /path/to/repo

Validate an installed file:

    scripts/check-editorconfig.sh /path/to/repo/.editorconfig

Run the test suite:

    tests/run-tests.sh
