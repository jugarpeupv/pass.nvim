## Context

`M.log` opens `snacks-picker.git_log` with only `{:cwd ...}`. Snacks'
`git_log` source confirms with the built-in `git_checkout` action
(checking out the commit detaches HEAD), and its `git_branches` source
confirms with the same action (checking out a branch re-attaches HEAD).
Both pickers accept the same `:win`/`:actions` overrides the main
picker already uses. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- `<C-b>` in the log picker opens the branches picker for the store.
- Copy-all moves `<C-b>` → `<C-p>` in the main picker; both titles and
  `?` descs updated; README updated.

**Non-Goals:**
- Branch auto-detection or "jump to newest" without user choice (the
  user picks the branch explicitly).
- Changing what `<CR>` does in either picker.

## Decisions

### Branches via nested picker, not custom checkout logic

A shared `M.branches` action closes the current picker and opens
`snacks-picker.git_branches` with the store `:cwd`. It is bound to
`<C-b>` in **both** the main picker and the log picker, so there is no
need to go through `<C-l>` first. Confirm stays the built-in
`git_checkout`, so no git plumbing of our own and no branch-name
detection heuristics.

**Alternative considered:** a "checkout newest" action with
origin-HEAD → main/master → `switch -` fallbacks — rejected, it guesses
intent; explicit branch choice is predictable.

### `<C-p>` for copy-all, overriding snacks default

`<C-p>` is snacks' `list_up` by default; overriding it matches what the
main picker already does for `<C-b>`, `<C-o>`, `<C-s>`, and `<C-x>`.
`<C-b>` in the main picker falls back to the harmless default
(`preview_scroll_up`, no visible effect with preview hidden).

### `<C-b>` overrides preview scroll-up in the log picker

Unlike the main picker, the log picker *shows* a preview (`git_show`),
so rebinding `<C-b>` loses preview scroll-up there (`<C-f>`
scroll-down still works). Accepted: the branches escape hatch is worth
more than one scroll direction.

### Titles carry both hints

- Main: append `, <C-p> all, <C-b> branches` to the existing legend.
- Log: explicit title (e.g. `Git Log (<C-b> branches)`) plus `:desc` on
  the key so `?` documents it, same mechanism as the main picker.

## Risks / Trade-offs

- **Main title grows longer** on the narrow `select` float; the user
  tests fit and reports back (established pattern).
- **Otherwise low risk**: keymaps plus one nested-picker action, no new
  dependencies, checkout itself stays snacks-built-in.
