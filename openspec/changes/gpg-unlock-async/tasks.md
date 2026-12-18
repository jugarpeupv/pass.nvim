## 1. Implementation

- [x] 1.1 Add `M.unlock-gpg-async` to `fnl/pass/utils.fnl` (async
  `vim.system` clearsign).
- [x] 1.2 In `plugin/pass.fnl`, add `ensure-unlocked` and
  `unlock-in-background`; use the former for decrypting subcommands and
  the latter for the picker-open path.

## 2. Verify

- [x] 2.1 Recompile Fennel to Lua via nfnl headless.
- [x] 2.2 Run `openspec validate --all` to confirm specs pass.
- [ ] 2.3 Hand over to the user for in-Neovim testing.
