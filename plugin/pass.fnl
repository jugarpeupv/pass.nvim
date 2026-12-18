(local pass (require :pass))
(local utils (require :pass.utils))

(local subcmds [:copy :edit :insert :delete :rename :log])

(fn complete [arg-lead cmd-line cursor-pos]
  (local args (vim.split cmd-line " "))
  (local n (length args))

  (if (= n 2)
      (icollect [_ v (ipairs subcmds)]
         (if (vim.startswith v arg-lead)
           v))
      (do
        (local cmd (. args 2))
        (when (and (not= cmd :log)
                   (vim.list_contains subcmds cmd))
          (local passwords (utils.list-passwords))
          (icollect [_ v (ipairs passwords)]
            (if (vim.startswith v.text arg-lead)
                v.text))))))
(fn tail [arr]
  (local elems (vim.tbl_extend :keep arr []))
  (table.remove elems 1)
  elems)

(fn ensure-unlocked []
  "Synchronously ensure the store GPG key is unlocked. Used by commands
   that decrypt an entry immediately. Returns false on failure."
  (if (utils.verify-gpg-auth)
    true
    (do
      (utils.debug "GPG key locked. Attempting to unlock...")
      (local ok? (utils.unlock-gpg-key))
      (when (not ok?)
        (utils.error "Failed to unlock GPG key."))
      ok?)))

(fn unlock-in-background []
  "Kick off a non-blocking GPG unlock so the key is ready by the time
   the user copies or edits, without delaying the picker."
  (utils.unlock-gpg-async (fn [ok?]
                            (when (not ok?)
                              (utils.error "Failed to unlock GPG key.")))))

(fn command-handler [{: args : fargs}]
  (local cmd (. fargs 1))
  (local path (table.concat (tail fargs) " "))

  (case cmd
    :copy (when (ensure-unlocked)
            (pass.copy {:text path}))
    :edit (when (ensure-unlocked)
            (pass.edit nil {:text path}))
    :insert (if (= path "")
              (do
                (unlock-in-background)
                (pass.insert {:finder {:filter {:pattern path}}}))
              (when (ensure-unlocked)
                (pass.edit nil {:text path})))
    :delete (pass.delete nil {:text path})
    :rename (pass.rename nil {:text path})
    :log (pass.log)
    _ (do
        (unlock-in-background)
        (pass.open args))))

(vim.api.nvim_create_user_command :Pass command-handler {:nargs :*
                                                         : complete})
