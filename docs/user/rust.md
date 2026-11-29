# Rust development

How to write, build, run, debug and test Rust (cargo) projects in this config.

`<leader>` is **Space**. Most binds are shared with C/C++ (see
[c-cpp.md](c-cpp.md)). The `<leader>r` build/run binds work out which build
system to use from the nearest `Cargo.toml` or `CMakeLists.txt`, so the same
keys work in both languages.

## The pieces

| Plugin        | Job                                                                |
| ------------- | ------------------------------------------------------------------ |
| rustaceanvim  | rust-analyzer client, runnables, debuggables, Rust-specific actions |
| rust-analyzer | Completion, navigation, and clippy diagnostics on save             |
| overseer      | Runs cargo builds and programs; task list with output and history  |
| Trouble       | Lists of diagnostics, quickfix entries, symbols, references        |
| neotest       | Discovers, runs and debugs tests                                   |
| nvim-dap      | Debugger, using codelldb                                           |
| conform       | Formatting with rustfmt                                            |

## One-time setup

```sh
rustup component add rust-analyzer clippy rustfmt
```

rust-analyzer must come from rustup, not Mason. The debugger (codelldb) is
installed by Mason and found automatically.

Optional: if `cargo-nextest` is installed, tests run through it instead of
`cargo test`.

## Diagnostics

Every time you save, rust-analyzer runs **`cargo clippy`** across the whole
workspace. Errors and clippy lints then appear inline in every affected file,
including files that aren't open. You don't need to build to see errors.

Navigation is the same as C/C++: `]e`/`[e` for errors, `]w`/`[w` for
warnings, `]d`/`[d` for any diagnostic, `<leader>cd` to show the one under the
cursor, and `<leader>ld` to list them all in Trouble.

Rust-specific:

| Key          | Action                                                    |
| ------------ | --------------------------------------------------------- |
| `<leader>ce` | Explain the error under the cursor (`rustc --explain`)    |
| `<leader>cE` | Show the full cargo-style error, with arrows and notes    |

## Build

| Key          | Action                                                           |
| ------------ | ---------------------------------------------------------------- |
| `<leader>rb` | `cargo build`                                                    |
| `<leader>rB` | `cargo clean`, then `cargo build`                                |
| `<leader>rc` | `cargo clean`                                                    |
| `<leader>ry` | Switch between the dev and release profiles (affects build and run) |
| `<leader>rt` | Pick a workspace package to build (`-p`), or the whole workspace |
| `<leader>rs` | Stop running cargo tasks                                         |

Builds run from the workspace root, in the background. Errors go to the
quickfix list, which opens if the build fails (`]q`/`[q`, `<leader>lq`).
Build errors don't become extra inline diagnostics, because clippy already
shows them. The profile and package choices last until you restart nvim.

`<leader>rf` and `<leader>rg` only apply to CMake. In a Rust project they
just show a notification.

## Run

| Key          | Action                                                        |
| ------------ | ------------------------------------------------------------- |
| `<leader>rr` | Re-run the last runnable (opens a picker the first time)      |
| `<leader>rT` | Pick a runnable: binaries, examples, tests, benches           |
| `<leader>ra` | Enter program arguments, then pick a runnable to run with them |
| `<leader>R`  | Run whatever is under the cursor: `main`, a test, a test module |

Programs run as overseer tasks, and their output opens docked at the bottom.
The output is a real terminal, so programs that read input work. Move into
it and press `i` to type. Starting a new run replaces the previous one.
`<leader>ro` opens the task list, where earlier runs and their output are
kept (see [c-cpp.md](c-cpp.md#task-list-overseer) for the keys).

## Debug

| Key          | Action                                                    |
| ------------ | --------------------------------------------------------- |
| `<leader>rd` | Re-debug the last debuggable (opens a picker the first time) |

This builds in debug mode and starts codelldb. The stepping, breakpoint and
inspection keys are the same as for C/C++: `<F5>` continue, `<F9>` breakpoint,
`<F10>`/`<F11>`/`<F12>` step, `<leader>dh` inspect, and so on. See
[c-cpp.md](c-cpp.md#debug).

## Test

Tests are found from `#[test]` functions, so there are no file-naming rules,
and running a test builds it first.

| Key          | Action                            |
| ------------ | --------------------------------- |
| `<leader>tn` | Run the nearest test or test module |
| `<leader>tf` | Run all tests in the file         |
| `<leader>td` | Debug the nearest test            |
| `<leader>ts` | Toggle the test summary tree      |
| `<leader>to` | Toggle the output panel           |

The summary tree keys are the same as for C/C++.

## Writing code

Navigation is shared with C/C++: `gd`, `gr`, `gI`, `gt`, `gai`/`gao`,
`<leader>ss`/`sS`, `]]`/`[[`, and the Trouble panels.

Rust buffers replace or add these:

| Key                | Action                                                 |
| ------------------ | ------------------------------------------------------ |
| `K` / `<leader>cK` | Hover, with actions (run, debug, go to implementations) |
| `<leader>ca`       | Code actions, grouped by category                      |
| `<leader>cm`       | Expand the macro under the cursor, recursively         |
| `<leader>cC`       | Open this package's `Cargo.toml`                       |
| `<leader>cp`       | Go to the parent module                                |
| `<leader>cr`       | Rename symbol                                          |
| `<leader>cf`       | Format (rustfmt)                                       |
| `<leader>uh`       | Toggle inlay hints (types, parameter names)            |

Completion works the same as everywhere else: `<Tab>`/`<S-Tab>` to move,
`<CR>` to accept.

## Other cargo commands

`<leader>rO` (`:OverseerRun`) lists cargo tasks such as `check`, `clippy`,
`doc`, `bench`, `update` and `fmt`. In a workspace it offers both
package-level and workspace-level versions. Their errors go to the quickfix
list too.

## Troubleshooting

- **No completion, hover or diagnostics**: rust-analyzer isn't running.
  `:checkhealth rustaceanvim` usually says why. The most common cause is the
  rustup component missing (see [One-time setup](#one-time-setup)).
- **`<leader>rr`/`<leader>rd`/`<leader>R` say "Open a Rust file first"**:
  these use rust-analyzer, so run them from a `.rs` buffer. Build and clean
  work from any file in the project.
- **Diagnostics are slow to appear after saving**: clippy is running. Large
  workspaces take a moment.
- **The wrong project builds in a mixed CMake/cargo tree**: whichever of
  `Cargo.toml` or `CMakeLists.txt` is closer to the current file wins.
