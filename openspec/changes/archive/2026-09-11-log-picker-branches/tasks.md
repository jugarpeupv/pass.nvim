## 1. Implementation

- [x] 1.1 Rebind copy-all `<C-b>` → `<C-p>` in the main picker
  (`fnl/pass/init.fnl`): key spec plus `:desc` ("Copy all lines").
- [x] 1.2 Append `<C-p> all` to the main picker title legend.
- [x] 1.3 Add `<C-b>` branches key, `:desc`, title hint, and branches
  action to `M.log`: close the log picker and open
  `snacks-picker.git_branches` with the same `:cwd`.
- [x] 1.4 Update README keymap table (`<C-b>` → `<C-p>` for copy-all;
  document `<C-b>` branches in the log picker).

- [x] 1.5 Bind `<C-b>` to the shared branches action in the main
  picker (key, `:desc`, title legend, README row).

## 2. Verify

- [x] 2.1 Recompile Fennel to Lua via nfnl headless.
- [x] 2.2 Run `openspec validate --all` to confirm specs pass.
- [x] 2.3 Hand over to the user for in-Neovim testing. (User tested and approved.)
