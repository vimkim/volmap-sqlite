# Build and run the Inspector on your own frozen files.
mod user
# Generate and inspect small, frozen demonstration databases.
mod example

dev2_host := "192.168.4.2"

# Show every available command.
[private]
default:
    @just --list --list-submodules

# Serve the catalog demo on 0.0.0.0:3000 (VOLMAP_HOST/VOLMAP_PORT override).
[group('serve')]
serve:
    just example web

# Serve the catalog demo on the dev2 address only.
[group('serve')]
serve-dev2:
    VOLMAP_HOST={{dev2_host}} just example web

# Run every check: format, lint, Rust tests, typecheck, and frontend tests.
[group('check')]
check: fmt-check lint test typecheck test-frontend

# Run the Rust test suite.
[group('check')]
test:
    cargo test --locked --all-targets --all-features

# Build the frontend and run its Vitest suite.
[group('check')]
test-frontend: frontend-deps
    utils/npm.sh --prefix frontend test

# Typecheck the frontend TypeScript.
[group('check')]
typecheck: frontend-deps
    utils/npm.sh --prefix frontend run typecheck

# Lint Rust code with Clippy; warnings fail.
[group('check')]
lint:
    cargo clippy --locked --all-targets --all-features -- -D warnings

# Check Rust formatting without changing files.
[group('check')]
fmt-check:
    cargo fmt -- --check

# Format Rust code in place.
[group('check')]
fmt:
    cargo fmt

# Run the default hostile-input fuzz profile.
[group('check')]
fuzz:
    python3 fuzz/run.py

# Install the pinned frontend dependencies with the mise.toml Node.js and npm.
[group('setup')]
frontend-deps:
    utils/npm.sh --prefix frontend ci --no-audit --no-fund

# Regenerate the README architecture SVGs with Archify (ARCHIFY overrides the path).
[group('docs')]
readme-diagrams:
    utils/readme-diagrams.sh

# Remove Cargo build output, generated demos, and release artifacts under target/.
[group('clean')]
clean:
    cargo clean
