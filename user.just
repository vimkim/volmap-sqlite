set positional-arguments

host := env_var_or_default("VOLMAP_HOST", "0.0.0.0")
port := env_var_or_default("VOLMAP_PORT", "3000")

# Build the local executable and its embedded browser assets.
build:
    utils/npm.sh --prefix frontend ci --no-audit --no-fund
    utils/npm.sh --prefix frontend run build
    cargo build --locked --target-dir target

# Serve on all interfaces at port 3000; --listen overrides the address.
web database *args: build
    VOLMAP_LISTEN="{{host}}:{{port}}" utils/web.sh "$@"

# Open your frozen database in the terminal; q exits.
terminal database *args: build
    ./target/debug/volmap-sqlite --terminal "$@"

# Print the local executable's version and content identity.
version: build
    ./target/debug/volmap-sqlite --version

# Build the pinned release executable under target/v1-release.
release:
    python3 release/build.py
