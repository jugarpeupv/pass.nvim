## Context

`plugin/pass.fnl`'s `command-handler` calls `verify-gpg-auth` then
`unlock-gpg-key` synchronously before dispatching any command, so
opening the picker waits on several `gpg` / `gpg-connect-agent`
subprocesses. `verify-gpg-auth` checks whether a store key is already
cached; `unlock-gpg-key` runs a dummy `gpg --clearsign` to prompt
pinentry once.

## Goals / Non-Goals

**Goals:**
- Opening the picker no longer blocks on the GPG check/unlock.
- Decrypting subcommands (`copy`, `edit`, `insert <path>`) still unlock
  the key before decrypting.

**Non-Goals:**
- Changing the gpg-agent caching settings.
- Removing the unlock entirely for decrypting commands.

## Decisions

### Background unlock via async `vim.system`
`unlock-gpg-async` reads `.gpg-id` and runs the same
`gpg --clearsign --no-tty --default-key <id>` as `unlock-gpg-key`, but
through the callback form of `vim.system`, so Neovim's event loop is
free and pinentry (a separate process) prompts without blocking. It
skips the `verify-gpg-auth` pre-check: a clearsign on an already-cached
key succeeds without prompting, so the separate cache probe is
redundant.

### Split the command handler by whether decryption is immediate
`ensure-unlocked` keeps the original synchronous check for `copy`,
`edit`, and `insert <path>`. The open path (and `insert` without a
path, `delete`, `rename`, `log`) do not block; the open path fires
`unlock-in-background` so the key is ready by the time the user
copies or edits.

**Alternative considered:** move the unlock into the copy/edit actions
only — rejected, because a clearsign on open consolidates the prompt
into one predictable moment and keeps the existing "prompt once"
behavior.

## Risks / Trade-offs

- **Pinentry focus**: `pinentry-mac` may take focus from the open
  picker when it prompts. This is the intended trade-off; if it proves
  disruptive, the unlock can move to the copy/edit actions instead.
- **Race on decrypting subcommands**: `pass show` would prompt on
  demand even without the synchronous unlock; keeping it synchronous
  for those paths avoids redundant prompts.
