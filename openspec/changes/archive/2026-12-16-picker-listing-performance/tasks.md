## 1. Implementation

- [x] 1.1 In `fnl/pass/utils.fnl`, replace `M.list-passwords` with a
  pruning recursive walk (`walk-passwords`) plus a `password-list-cache`
  var; keep `M.list-passwords` as the cached getter.
- [x] 1.2 Add `M.invalidate-password-list` and call it in
  `save-content`, `mv`, and `rm` after a successful run.
- [x] 1.3 Add `M.password-finder` (cached table when warm, async scan
  when cold) and switch `M.open` from `:items` to `:finder` in
  `fnl/pass/init.fnl`.

## 2. Verify

- [x] 2.1 Recompile Fennel to Lua via nfnl headless.
- [x] 2.2 Run `openspec validate --all` to confirm specs pass.
- [x] 2.3 Hand over to the user for in-Neovim testing. (User tested and approved.)
