(local {: define} (require :pass.module))

(local M (define :pass.utils {}))

(local notification-chrome {:icon :🛂
                            :title :pass.nvim})

(fn read-lines [path]
  (if (= (vim.fn.filereadable path) 1)
    (vim.fn.readfile path)
    []))

(fn get-gpg-ids []
  (local store-dir (M.get-password-store-dir))
  (read-lines (.. store-dir ".gpg-id")))

(fn get-keygrips [gpg-id]
  (let [result (-> [:gpg :--list-secret-keys :--with-colons gpg-id]
                   (vim.system {:text true})
                   (: :wait))]
    (if (= result.code 0)
      (let [grips []]
        (each [line (result.stdout:gmatch "[^\r\n]+")]
          (when (line:match "^grp:")
            (let [fields (vim.split line ":")]
              (table.insert grips (. fields 10)))))
        grips)
      [])))

(fn is-cached? [keygrip]
  "Query the agent for the key's status. The 7th field in the response
  indicates if the key is currently cached in memory (1) or not."

  ;; Connect using the given key grip and exit immediately
  (local result (-> [:gpg-connect-agent (.. "KEYINFO " keygrip) "/bye"]
                    (vim.system {:text true})
                    (: :wait)))
  (when (= result.code 0)
    (local lines (-> result.stdout
                     (vim.trim)
                     (vim.split "\n")))
    (each [_ line (ipairs lines)]
      (case (vim.split line " ")
        ["S" "KEYINFO" _ _ _ _ "1"] (lua "return true"))))
  false)

(fn M.verify-gpg-auth []
  "Checks if at least one GPG key required for the store is unlocked."
  (local ids (get-gpg-ids))

  (if (vim.tbl_isempty ids)
    true
    (each [_ id (ipairs ids)]
      (local grips (get-keygrips id))
      (each [_ grip (ipairs grips)]
        (when (is-cached? grip)
          (lua "return true")))))
  false)

(fn M.unlock-gpg-key []
  "Triggers a dummy signing to prompt for the GPG password via pinentry."
  (local ids (get-gpg-ids))
  (if (vim.tbl_isempty ids)
      false
      (let [key-id (vim.trim (. ids 1))
            result (-> [:gpg :--clearsign :--quiet :--no-tty :--default-key key-id]
                       (vim.system {:text true
                                    :stdin "unlock check"})
                       (: :wait))]
         (= result.code 0))))

(fn M.unlock-gpg-async [on-done]
  "Non-blocking GPG unlock: prompt for the store key in the background
   (via pinentry) without delaying the picker. Invokes on-done with
   true on success, false on failure."
  (local ids (get-gpg-ids))
  (if (vim.tbl_isempty ids)
    (on-done true)
    (let [key-id (vim.trim (. ids 1))]
      (vim.system [:gpg :--clearsign :--quiet :--no-tty :--default-key key-id]
                  {:text true
                   :stdin "unlock check"}
                  (fn [result]
                    (on-done (= result.code 0)))))))

(fn M.get-password-store-dir []
  (let [dir (or vim.env.PASSWORD_STORE_DIR
                (.. vim.env.HOME "/.password-store/"))]
    (if (= (dir:sub -1) "/")
      dir
      (.. dir "/"))))

(var password-list-cache nil)

(fn walk-passwords [dir emit]
  "Recursively walk dir, calling emit for each .gpg file.
   Dot-directories (e.g. .git) are skipped."
  (when (= (vim.fn.isdirectory dir) 1)
    (each [name entry-type (vim.fs.dir dir)]
      (when (not (name:match "^%."))
        (let [path (.. dir name)]
          (if (= entry-type :directory)
            (walk-passwords (.. path "/") emit)
            (when (name:match "%.gpg$")
              (emit path))))))))

(fn password-item [store-dir file]
  {:text (-> file
             (string.sub (+ (length store-dir) 1)
                         (length file))
             (string.gsub "%.gpg$" ""))})

(fn M.list-passwords []
  "Return the cached list of password entries, scanning on first use."
  (when (= password-list-cache nil)
    (local store-dir (M.get-password-store-dir))
    (local items [])
    (walk-passwords store-dir
                    (fn [file]
                      (table.insert items (password-item store-dir file))))
    (set password-list-cache items))
  password-list-cache)

(fn M.invalidate-password-list []
  "Drop the cached list so the next open rescans the store."
  (set password-list-cache nil))

(fn M.password-finder [_opts _ctx]
  "Picker finder: cached list when warm, async scan on first open."
  (if (= password-list-cache nil)
    (fn [cb]
      (local store-dir (M.get-password-store-dir))
      (local items [])
      (walk-passwords store-dir
                      (fn [file]
                        (local item (password-item store-dir file))
                        (table.insert items item)
                        (cb item)))
      (set password-list-cache items))
    password-list-cache))

(fn run [{: cmd : stdin}]
  (local result (-> cmd
                    (vim.system {:text true
                                 :stdin stdin})
                    (: :wait)))

  (if (= result.code 0)
    (result.stdout:gsub "\n$" "")
    (error result.stderr)))

(fn M.show [path]
  "Show existing password"
  (run {:cmd [:pass :show path]}))

(fn M.copy-first-line [path]
  "Return the first line of the password entry"
  (local content (run {:cmd [:pass :show path]}))
  (or (content:match "([^\n]+)") ""))

(fn M.otp [path]
  "Show the OTP code for an existing password"
  (run {:cmd [:pass :otp path]}))

(fn M.save-content [path content]
  "Insert or update a password"
  (local result (run {:cmd [:pass :insert :-m :-f path]
                      :stdin content}))
  (M.invalidate-password-list)
  result)

(fn M.mv [old-name new-name]
  "Renames or moves old-path to new-path"
  (local result (run {:cmd [:pass :mv old-name new-name]}))
  (M.invalidate-password-list)
  result)

(fn M.rm [path]
  "Remove existing password or directory"
  (local result (run {:cmd [:pass :rm :-f path]}))
  (M.invalidate-password-list)
  result)

(fn M.disable-backup-options []
  "Disables the neovim options that could leak the password into a text file"
  (set vim.opt_local.backup false)
  (set vim.opt_local.writebackup false)
  (set vim.opt_local.swapfile false)
  (set vim.opt_local.shada "")
  (set vim.opt_local.undofile false)
  (set vim.opt_local.shelltemp false)
  (set vim.opt_local.history 0)
  (set vim.opt_local.modeline false))


(fn M.info [msg]
  (vim.notify msg vim.log.levels.INFO notification-chrome))

(fn M.error [msg]
  (vim.notify msg vim.log.levels.ERROR notification-chrome))

(fn M.debug [msg]
  (when vim.g.pass_debug
    (vim.notify msg vim.log.levels.ERROR notification-chrome)))

(fn M.prompt-bool [question action]
  (vim.ui.select [:Yes :No]
                 {:prompt question}
                 action))

M
