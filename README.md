<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/hero-light.svg">
    <img src="./assets/readme/hero-light.svg" width="100%" alt="volmap-sqlite, a read-only inspector that shows how a frozen SQLite file is laid out on disk">
  </picture>
</p>

<p align="center"><strong>English</strong> · <a href="./README.ko.md">한국어</a></p>

volmap-sqlite shows the pages behind your SQLite tables and indexes. It maps
every page to its role, follows B-tree and overflow links, and decodes cell
structure, all without writing to the database.

## How it works

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/how-it-works-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/how-it-works-light.svg">
    <img src="./assets/readme/how-it-works-light.svg" width="100%" alt="volmap-sqlite architecture: the CLI starts an InspectionSession that reads the frozen SQLite files, and the web or terminal adapter queries the session's inspection graph">
  </picture>
</p>

The `volmap-sqlite` executable opens one frozen main file and any adjacent
`-wal`, `-journal`, or `-shm` sidecars, then starts an `InspectionSession`. The
session scans pages into one inspection graph. It keeps page evidence in a
memory cache and spills to a private temporary SQLite file when the cache fills.
The web adapter serves that graph to the embedded browser UI over HTTP; with
`--terminal`, a terminal adapter reads the same graph instead.

## Quickstart

Install [`just`](https://github.com/casey/just), Python 3 with SQLite support,
and the [pinned build toolchain](release/README.md#pinned-build): Rust,
Node.js 25.8.0, npm 11.11.0, and a C toolchain. With
[mise](https://mise.jdx.dev/) installed, the recipes install and use the
Node.js and npm pins from `mise.toml` themselves, ahead of any other `npm` on
`PATH`. Then run:

```sh
git clone https://github.com/vimkim/volmap-sqlite.git && cd volmap-sqlite
just serve
```

`just serve` builds the executable, generates the demo databases, and serves the
catalog demo on `0.0.0.0:3000`. Open the **Page atlas** URL printed in the
terminal. The next line shows the bind address; from another machine, replace
`127.0.0.1` in that URL with the server's address. Stop the server with Ctrl-C.

Run `just --choose` to pick any other recipe from a menu.

## Proof

![Page atlas showing the catalog database's color-coded pages and selected-page evidence](docs/screenshots/page-atlas.png)

The **Page atlas** connects a physical page map with page roles, byte ranges,
and the tables or indexes that use each page.

![Schema flow showing the orders table declaration, root B-tree page, and attributed pages](docs/screenshots/schema-flow.png)

**Schema flow** traces a table or index from its stored declaration to its root
B-tree and the pages it owns. Both screenshots show the bundled catalog demo.

To take the same tour:

1. In **Page atlas**, select a page to see its role, byte layout, and cells.
2. Switch to **Schema flow** and select **orders** to follow its storage path.
3. Select **documents**, then **Root B-tree page**, and select its cell. Choose
   **Deep-inspect selected cell** to decode that record and follow its overflow
   chain. Application values appear only after this explicit action. BLOBs show
   their type and length.

## Usage

### Demos

| Command | What it opens |
| --- | --- |
| `just example web` | Catalog demo in the browser (same as `just serve`) |
| `just example web wal` | WAL demo: sidecar reporting for a valid WAL |
| `just example web damaged` | Damaged demo: a cell pointer aimed inside the page header |
| `just example terminal` | Catalog demo in the terminal; `q` exits |
| `just example guide` | Print what to inspect in each demo |

The [example guide](examples/README.md) walks through each demo.

### Your own database

```sh
just user web '/path/to/frozen.sqlite'
just user web '/path/to/frozen.sqlite' --listen 127.0.0.1:0
just user terminal '/path/to/frozen.sqlite'
```

Arguments after the path go straight to the executable. `--listen` replaces the
recipe's `0.0.0.0:3000` address. `VOLMAP_HOST` and `VOLMAP_PORT` change the
default address, and `just serve-dev2` binds `192.168.4.2` only.

The executable also runs without `just`. Its own default address is
`127.0.0.1:3000`:

```sh
./volmap-sqlite /path/to/frozen.sqlite
./volmap-sqlite /path/to/frozen.sqlite --terminal
```

A non-loopback address has no built-in authentication or TLS, so protect the
port yourself on shared networks.

### Choose a stable input

Use a stopped database or a stable copy of the main file and its adjacent
sidecars. Volmap inspects the **main-file image**. It reports WAL and rollback
journal files but does not apply their changes, so the pages it shows may
differ from the latest committed database state. Change detection cannot make a
live database safe to inspect.

Volmap reports structural diagnostics. It does not modify, repair, or recover
databases, and it has no SQL console.

### Key options

| Option | Effect |
| --- | --- |
| `--terminal` | Open the keyboard-driven terminal view instead of the web server |
| `--listen ADDR` | Web server address (default `127.0.0.1:3000`) |
| `--semantic-metadata` | Add schema metadata read by a resource-limited helper process from a private copy |
| `--max-*`, `--page-cache-bytes` | Resource budgets for scans, traversals, deep inspection, and web responses |

`volmap-sqlite --help` lists every budget with its default.

## Development

| Command | What it runs |
| --- | --- |
| `just check` | Format check, Clippy, Rust tests, frontend typecheck, and frontend tests |
| `just test` | `cargo test --locked --all-targets --all-features` |
| `just lint` | `cargo clippy` with warnings as errors |
| `just fmt` | `cargo fmt` |
| `just test-frontend` | Frontend build and Vitest suite |
| `just fuzz` | Default hostile-input fuzz profile |
| `just user release` | Pinned release executable under `target/v1-release` |
| `just readme-diagrams` | Regenerate the How it works SVGs from `assets/readme/source/how-it-works.json` |

`just readme-diagrams` needs the Archify skill. Set `ARCHIFY` if it is not at
`~/.agents/skills/archify`.

## Documentation

- [Detailed usage and technical reference](docs/usage.md) covers inspection
  behavior, limits, APIs, and verification commands.
- [Guided examples](examples/README.md) covers the catalog, WAL, and damaged demos.
- [Release builds and verification](release/README.md) covers prerequisites,
  reproducible builds, and checksums.
- [Domain glossary](CONTEXT.md) defines the terms used throughout the Inspector.

## License

Apache-2.0, as declared in [Cargo.toml](Cargo.toml).
