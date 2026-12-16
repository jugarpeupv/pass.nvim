## Why

Opening the password picker is slow because `list-passwords` walks the
whole store synchronously before the picker renders, and it descends
into `.git/` (the store is a git repo) — on this machine that is 131
git objects walked to produce 6 entries. The walk also runs fresh on
every open.

## What Changes

- The entry walk skips dot-directories (`.git`, etc.), cutting the
  traversal from the full store tree to just the password entries.
- The entry list is cached between opens and invalidated on insert,
  update, rename, and delete, so warm opens don't rescan at all.
- The first (cold) scan runs asynchronously through a snacks finder:
  the picker appears immediately and fills in as entries are found.

## Capabilities

### New Capabilities

- `picker-password-listing`: enumerates picker entries from the store,
  skipping dot-directories, caching the result, invalidating it on
  mutations, and scanning asynchronously on first open.

## Impact

- `fnl/pass/utils.fnl`: replace `vim.fs.find` with a pruning recursive
  walk; add `password-list-cache`, `invalidate-password-list`, and the
  `password-finder` picker finder; invalidate the cache in
  `save-content`, `mv`, and `rm`; recompiled `lua/pass/utils.lua` via
  nfnl.
- `fnl/pass/init.fnl`: `M.open` switches from `:items` to the async
  `:finder`; recompiled `lua/pass/init.lua`.
- `plugin/pass.fnl` keeps using `list-passwords` for command completion
  (now a cached getter).
- No new dependencies.
