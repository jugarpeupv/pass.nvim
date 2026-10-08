## Why

Checking out an old commit from the `<C-l>` git log picker leaves the
store on a detached HEAD, and the only way back to the newest commits
is a manual `git checkout` in a terminal. A branch picker one keystroke
away removes that round-trip. `<C-b>` is the natural key, so copy-all
moves to the free `<C-p>` to make room.

## What Changes

- `<C-b>` in the git log picker opens the branches picker; confirming
  a branch re-attaches HEAD, bringing the newest commits back.
- Copy-all in the main picker is rebound from `<C-b>` to `<C-p>`
  (overriding snacks' default, same as the other custom keys).
- Both picker titles carry their hints: the main legend gains `<C-p>`,
  and the log picker title names `<C-b>`.
- README keymap table updated (`<C-p>` copy-all, `<C-b>` branches in
  the log picker).

## Capabilities

### New Capabilities

- `picker-git-branches`: return to a branch tip from the git log
  picker via `<C-b>`, which opens the branches picker.

### Modified Capabilities

- `picker-password-copy`: copy-all moves from `<C-b>` to `<C-p>`.
- `picker-keymap-hints`: title legend scenario gains `<C-p>`; log
  picker title hint covered by the new capability's spec.

## Impact

- `fnl/pass/init.fnl`: `M.log` gains the `<C-b>` key and branches
  action; main picker key swap plus title/descs; recompiled
  `lua/pass/init.lua` via nfnl.
- `README.md`: keymap table updated.
- No new dependencies.
