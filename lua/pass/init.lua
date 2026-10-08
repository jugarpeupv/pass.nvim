-- [nfnl] fnl/pass/init.fnl
local _local_1_ = require("pass.module")
local define = _local_1_.define
local utils = require("pass.utils")
local M = define("pass", {})
local function update_password_on_save(_2_)
  local buf = _2_.buf
  local old_content = _2_["old-content"]
  local path = _2_.path
  local picker = _2_.picker
  local new_lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local new_content = table.concat(new_lines, "\n")
  if (vim.trim(new_content) == vim.trim(old_content)) then
    utils.debug("The password didn't change")
    return
  else
  end
  if (new_content == "") then
    local function _4_()
      return M.delete(picker, {text = path})
    end
    vim.schedule(_4_)
    return
  else
  end
  local ok_3f = pcall(utils["save-content"], path, new_content)
  if ok_3f then
    utils.info(("Password saved: " .. path))
    vim.api.nvim_set_option_value("modified", false, {scope = "local", buf = buf})
  else
    utils.error(("Failed to save password: " .. path))
  end
  return nil
end
M.edit = function(picker, entry)
  local path = ((entry and entry.text) or (picker and picker.finder.filter.pattern))
  if (picker and picker.close) then
    picker:close()
  else
  end
  if (vim.trim(path) == "") then
    return
  else
  end
  local ok_3f, result = pcall(utils.show, path)
  local content
  if ok_3f then
    content = result
  else
    content = ""
  end
  local label
  if ok_3f then
    label = "Edit"
  else
    label = "Insert"
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, ("pass://" .. path))
  vim.api.nvim_set_option_value("buftype", "acwrite", {scope = "local", buf = buf})
  vim.api.nvim_set_option_value("filetype", "pass", {scope = "local", buf = buf})
  vim.api.nvim_set_option_value("bufhidden", "wipe", {scope = "local", buf = buf})
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(content, "\n"))
  local width = math.min(80, (vim.o.columns - 4))
  local height = math.min(20, (vim.o.lines - 4))
  local row = math.floor(((vim.o.lines - height) / 2))
  local col = math.floor(((vim.o.columns - width) / 2))
  local win_config = {relative = "editor", width = width, height = height, row = row, col = col, style = "minimal", border = "rounded", title = (" " .. label .. ": " .. path .. " "), title_pos = "center"}
  local win = vim.api.nvim_open_win(buf, true, win_config)
  vim.api.nvim_set_option_value("winblend", 0, {win = win})
  utils["disable-backup-options"]()
  local function _11_()
    return update_password_on_save({buf = buf, path = path, picker = picker, ["old-content"] = content})
  end
  return vim.api.nvim_create_autocmd("BufWriteCmd", {buffer = buf, callback = _11_})
end
M.rename = function(picker, entry)
  if not entry then
    return
  else
  end
  local old_path = entry.text
  local function on_rename(new_path)
    if (not new_path or (new_path == old_path)) then
      return
    else
    end
    local ok_3f = pcall(utils.mv, old_path, new_path)
    if ok_3f then
      utils.info(("Renamed " .. old_path .. " to " .. new_path))
    else
      utils.error(("Failed to rename " .. old_path))
    end
    local pattern = ((picker and picker.finder.filter.pattern) or "")
    if picker then
      picker:close()
      return M.open(pattern)
    else
      return nil
    end
  end
  return vim.ui.input({prompt = ("Rename " .. old_path), default = old_path}, on_rename)
end
M.delete = function(picker, entry)
  local pattern = ((picker and picker.finder.filter.pattern) or "")
  if (picker and picker.close) then
    picker:close()
  else
  end
  if not entry then
    return
  else
  end
  local path = entry.text
  local function _18_(choice)
    if (choice == "Yes") then
      local ok_3f = pcall(utils.rm, path)
      if ok_3f then
        utils.info(("Deleted: " .. path))
      else
        utils.error(("Failed to delete: " .. path))
      end
      if picker then
        local function _20_()
          return M.open(pattern)
        end
        return vim.schedule(_20_)
      else
        return nil
      end
    else
      return nil
    end
  end
  return utils["prompt-bool"](("Delete " .. path .. "?"), _18_)
end
M.copy = function(picker, entry)
  local entry0 = (entry or picker)
  local path = entry0.text
  if (vim.trim(path) == "") then
    return
  else
  end
  local password = utils["copy-first-line"](path)
  vim.fn.setreg("+", password)
  return utils.info(("Copied password " .. path))
end
M["copy-all"] = function(picker, entry)
  local entry0 = (entry or picker)
  local path = entry0.text
  if (vim.trim(path) == "") then
    return
  else
  end
  local password = utils.show(path)
  vim.fn.setreg("+", password)
  return utils.info(("Copied " .. path))
end
M["otp-copy"] = function(picker, entry)
  local path = entry.text
  if (vim.trim(path) == "") then
    return
  else
  end
  local ok_3f, code = pcall(utils.otp, path)
  if ok_3f then
    vim.fn.setreg("+", code)
    picker:close()
    return utils.info(("Copied OTP for " .. path))
  else
    return utils.error(("No OTP secret found for " .. path))
  end
end
M["username-copy"] = function(picker, entry)
  local entry0 = (entry or picker)
  local path = entry0.text
  if (vim.trim(path) == "") then
    return
  else
  end
  local content = utils.show(path)
  local username = nil
  local username_count = 0
  for line in content:gmatch("[^\r\n]+") do
    local value = line:match("^username:%s*(.+)$")
    if value then
      username_count = (username_count + 1)
      if (username == nil) then
        username = vim.trim(value)
      else
      end
    else
    end
  end
  if username then
    vim.fn.setreg("+", username)
    if (username_count > 1) then
      utils.info(("Multiple username lines found in " .. path .. ", using first"))
    else
    end
    return utils.info(("Copied username for " .. path))
  else
    return utils.error(("No username found in " .. path))
  end
end
M.branches = function(picker)
  if (picker and picker.close) then
    picker:close()
  else
  end
  local snacks_picker = require("snacks.picker")
  return snacks_picker.git_branches({cwd = utils["get-password-store-dir"]()})
end
M.log = function()
  local snacks_picker = require("snacks.picker")
  return snacks_picker.git_log({title = "Git Log (<C-b> branches)", cwd = utils["get-password-store-dir"](), win = {input = {keys = {["<c-b>"] = {"branches", mode = {"i", "n"}, desc = "Open branches picker"}}}}, actions = {branches = M.branches}})
end
local function auto_close_picker(action)
  local function _33_(picker, entry)
    picker:close()
    return action(entry)
  end
  return _33_
end
M.insert = function(picker)
  local pattern = ((picker and picker.finder.filter.pattern) or "")
  if (picker and picker.close) then
    picker:close()
  else
  end
  local function _35_(new_path)
    return M.edit(picker, {text = new_path})
  end
  return vim.ui.input({prompt = "New password's path: ", default = pattern}, _35_)
end
M.open = function(pattern)
  local ok_3f, snacks_picker = pcall(require, "snacks.picker")
  if not ok_3f then
    utils.error("snacks.nvim is required to run the picker")
    return
  else
  end
  return snacks_picker.pick({title = "Password Store (<CR> password, <C-x> delete, <C-e> edit, <C-i> insert, <C-l> log, <C-s> username, <C-o> otp, <C-p> all, <C-b> branches)", pattern = pattern, items = utils["list-passwords"](), format = "text", layout = {preset = "select"}, win = {input = {keys = {["<c-r>"] = {"rename", mode = {"i", "n"}, desc = "Rename entry"}, ["<c-x>"] = {"delete", mode = {"i", "n"}, desc = "Delete entry"}, ["<c-e>"] = {"edit", mode = {"i", "n"}, desc = "Edit entry"}, ["<c-i>"] = {"insert", mode = {"i", "n"}, desc = "Insert new password"}, ["<c-l>"] = {"log", mode = {"i", "n"}, desc = "Show password store git log"}, ["<c-o>"] = {"otp-copy", mode = {"i", "n"}, desc = "Copy OTP code and close picker"}, ["<c-s>"] = {"username-copy", mode = {"i", "n"}, desc = "Copy username"}, ["<c-p>"] = {"copy-all", mode = {"i", "n"}, desc = "Copy all lines"}, ["<c-b>"] = {"branches", mode = {"i", "n"}, desc = "Open branches picker"}}}}, confirm = "copy", actions = {rename = M.rename, insert = M.insert, edit = M.edit, delete = M.delete, log = auto_close_picker(M.log), ["otp-copy"] = M["otp-copy"], ["username-copy"] = M["username-copy"], copy = M.copy, ["copy-all"] = M["copy-all"], branches = M.branches}})
end
return M
