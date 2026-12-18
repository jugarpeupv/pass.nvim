## Why

Opening the password picker blocks on `verify-gpg-auth` +
`unlock-gpg-key`, which spawn several gpg subprocesses synchronously
before the picker renders. Listing entries needs no decryption, so the
unlock can happen in the background while the picker opens, shaving
~30–50 ms off every open (more on a cold gpg-agent).

## What Changes

- A new non-blocking `unlock-gpg-async` runs the pinentry unlock in the
  background via async `vim.system`.
- The `:Pass` command handler no longer blocks on GPG auth before
  opening the picker; it fires the async unlock instead.
- Decrypting subcommands (`copy`, `edit`, `insert <path>`) keep their
  synchronous unlock so they still work when invoked directly.

## Capabilities

### New Capabilities

- `gpg-unlock`: the picker opens without blocking on GPG authentication,
  while decrypting commands still ensure the key is unlocked first.

## Impact

- `fnl/pass/utils.fnl`: add `M.unlock-gpg-async`; recompiled
  `lua/pass/utils.lua`.
- `plugin/pass.fnl`: split the blocking check into `ensure-unlocked`
  (decrypting subcommands) and `unlock-in-background` (picker open);
  recompiled `plugin/pass.lua`.
- No new dependencies.
