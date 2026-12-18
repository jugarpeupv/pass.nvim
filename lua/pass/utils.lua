-- [nfnl] fnl/pass/utils.fnl
local _local_1_ = require("pass.module")
local define = _local_1_.define
local M = define("pass.utils", {})
local notification_chrome = {icon = "\240\159\155\130", title = "pass.nvim"}
local function read_lines(path)
  if (vim.fn.filereadable(path) == 1) then
    return vim.fn.readfile(path)
  else
    return {}
  end
end
local function get_gpg_ids()
  local store_dir = M["get-password-store-dir"]()
  return read_lines((store_dir .. ".gpg-id"))
end
local function get_keygrips(gpg_id)
  local result = vim.system({"gpg", "--list-secret-keys", "--with-colons", gpg_id}, {text = true}):wait()
  if (result.code == 0) then
    local grips = {}
    for line in result.stdout:gmatch("[^\r\n]+") do
      if line:match("^grp:") then
        local fields = vim.split(line, ":")
        table.insert(grips, fields[10])
      else
      end
    end
    return grips
  else
    return {}
  end
end
local function is_cached_3f(keygrip)
  local result = vim.system({"gpg-connect-agent", ("KEYINFO " .. keygrip), "/bye"}, {text = true}):wait()
  if (result.code == 0) then
    local lines = vim.split(vim.trim(result.stdout), "\n")
    for _, line in ipairs(lines) do
      local case_5_ = vim.split(line, " ")
      if ((_G.type(case_5_) == "table") and (case_5_[1] == "S") and (case_5_[2] == "KEYINFO") and true and true and true and true and (case_5_[7] == "1")) then
        local _0 = case_5_[3]
        local _1 = case_5_[4]
        local _2 = case_5_[5]
        local _3 = case_5_[6]
        return true
      else
      end
    end
  else
  end
  return false
end
M["verify-gpg-auth"] = function()
  local ids = get_gpg_ids()
  if vim.tbl_isempty(ids) then
  else
    for _, id in ipairs(ids) do
      local grips = get_keygrips(id)
      for _0, grip in ipairs(grips) do
        if is_cached_3f(grip) then
          return true
        else
        end
      end
    end
  end
  return false
end
M["unlock-gpg-key"] = function()
  local ids = get_gpg_ids()
  if vim.tbl_isempty(ids) then
    return false
  else
    local key_id = vim.trim(ids[1])
    local result = vim.system({"gpg", "--clearsign", "--quiet", "--no-tty", "--default-key", key_id}, {text = true, stdin = "unlock check"}):wait()
    return (result.code == 0)
  end
end
M["unlock-gpg-async"] = function(on_done)
  local ids = get_gpg_ids()
  if vim.tbl_isempty(ids) then
    return on_done(true)
  else
    local key_id = vim.trim(ids[1])
    local function _11_(result)
      return on_done((result.code == 0))
    end
    return vim.system({"gpg", "--clearsign", "--quiet", "--no-tty", "--default-key", key_id}, {text = true, stdin = "unlock check"}, _11_)
  end
end
M["get-password-store-dir"] = function()
  local dir = (vim.env.PASSWORD_STORE_DIR or (vim.env.HOME .. "/.password-store/"))
  if (dir:sub(-1) == "/") then
    return dir
  else
    return (dir .. "/")
  end
end
local password_list_cache = nil
local function walk_passwords(dir, emit)
  if (vim.fn.isdirectory(dir) == 1) then
    for name, entry_type in vim.fs.dir(dir) do
      if not name:match("^%.") then
        local path = (dir .. name)
        if (entry_type == "directory") then
          walk_passwords((path .. "/"), emit)
        else
          if name:match("%.gpg$") then
            emit(path)
          else
          end
        end
      else
      end
    end
    return nil
  else
    return nil
  end
end
local function password_item(store_dir, file)
  return {text = string.gsub(string.sub(file, (#store_dir + 1), #file), "%.gpg$", "")}
end
M["list-passwords"] = function()
  if (password_list_cache == nil) then
    local store_dir = M["get-password-store-dir"]()
    local items = {}
    local function _18_(file)
      return table.insert(items, password_item(store_dir, file))
    end
    walk_passwords(store_dir, _18_)
    password_list_cache = items
  else
  end
  return password_list_cache
end
M["invalidate-password-list"] = function()
  password_list_cache = nil
  return nil
end
M["password-finder"] = function(_opts, _ctx)
  if (password_list_cache == nil) then
    local function _20_(cb)
      local store_dir = M["get-password-store-dir"]()
      local items = {}
      local function _21_(file)
        local item = password_item(store_dir, file)
        table.insert(items, item)
        return cb(item)
      end
      walk_passwords(store_dir, _21_)
      password_list_cache = items
      return nil
    end
    return _20_
  else
    return password_list_cache
  end
end
local function run(_23_)
  local cmd = _23_.cmd
  local stdin = _23_.stdin
  local result = vim.system(cmd, {text = true, stdin = stdin}):wait()
  if (result.code == 0) then
    return result.stdout:gsub("\n$", "")
  else
    return error(result.stderr)
  end
end
M.show = function(path)
  return run({cmd = {"pass", "show", path}})
end
M["copy-first-line"] = function(path)
  local content = run({cmd = {"pass", "show", path}})
  return (content:match("([^\n]+)") or "")
end
M.otp = function(path)
  return run({cmd = {"pass", "otp", path}})
end
M["save-content"] = function(path, content)
  local result = run({cmd = {"pass", "insert", "-m", "-f", path}, stdin = content})
  M["invalidate-password-list"]()
  return result
end
M.mv = function(old_name, new_name)
  local result = run({cmd = {"pass", "mv", old_name, new_name}})
  M["invalidate-password-list"]()
  return result
end
M.rm = function(path)
  local result = run({cmd = {"pass", "rm", "-f", path}})
  M["invalidate-password-list"]()
  return result
end
M["disable-backup-options"] = function()
  vim.opt_local.backup = false
  vim.opt_local.writebackup = false
  vim.opt_local.swapfile = false
  vim.opt_local.shada = ""
  vim.opt_local.undofile = false
  vim.opt_local.shelltemp = false
  vim.opt_local.history = 0
  vim.opt_local.modeline = false
  return nil
end
M.info = function(msg)
  return vim.notify(msg, vim.log.levels.INFO, notification_chrome)
end
M.error = function(msg)
  return vim.notify(msg, vim.log.levels.ERROR, notification_chrome)
end
M.debug = function(msg)
  if vim.g.pass_debug then
    return vim.notify(msg, vim.log.levels.ERROR, notification_chrome)
  else
    return nil
  end
end
M["prompt-bool"] = function(question, action)
  return vim.ui.select({"Yes", "No"}, {prompt = question}, action)
end
return M
