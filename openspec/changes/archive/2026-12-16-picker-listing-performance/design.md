## Context

`list-passwords` (`fnl/pass/utils.fnl`) enumerates entries with
`vim.fs.find` over the store dir, which recurses into `.git/` (the
store is a git repo) and blocks the UI because it runs synchronously
inside `M.open` before `snacks-picker.pick`. Snacks pickers accept a
`finder` function `(opts, ctx) -> items[] | fun(cb)`: a returned table
is processed synchronously, a returned function is run in an async
coroutine that yields between items.

## Goals / Non-Goals

**Goals:**
- Skip dot-directories during the walk (biggest win: ~131 git objects
  walked today for 6 entries).
- Cache the list between opens; invalidate on insert/update/rename/
  delete.
- First scan non-blocking via an async finder.

**Non-Goals:**
- Switching listing to a `pass ls` subprocess (slower: fork + pass also
  walks the tree).
- Live filesystem watching (a rescan on next open after a mutation is
  enough).

## Decisions

### Pruning walk replaces `vim.fs.find`
`vim.fs.find` has no supported way to skip descending a directory (the
`skip` option on `vim.fs.dir` proved ineffective in 0.13.0, and
`vim.fs.find` ignores it). A small recursive walk over `vim.fs.dir`
checks each name against `^%.` and only descends non-dot directories.
Also fixes the pattern to `%.gpg$` (the old `".gpg$"` treated `.` as
"any character").

### Cache plus explicit invalidation
A module-local `var` holds the list. `save-content`, `mv`, and `rm`
invalidate it after a successful `run`, so the next open reflects the
mutation. Command completion keeps calling the cached `list-passwords`.

### Async finder, table on warm open
`password-finder` returns the cached table when warm (instant, sync
path) and an async function when cold, which walks while calling `cb`
per item (so snacks yields and stays responsive) and caches the result
on completion. `M.open` swaps `:items` for `:finder`.

## Risks / Trade-offs

- **Cached table aliasing**: snacks mutates item tables (`idx`,
  `score`) during `add`; these are idempotent fields and `text` is
  never mutated, so reusing the cached table across opens is safe.
- **Cold async scan** is still a synchronous recursive walk inside the
  coroutine, but per-item `cb` yields keep the UI responsive even on
  large stores.
