-- [nfnl] plugin/pass.fnl
local pass = require("pass")
local utils = require("pass.utils")
local subcmds = {"copy", "edit", "insert", "delete", "rename", "log"}
local function complete(arg_lead, cmd_line, cursor_pos)
  local args = vim.split(cmd_line, " ")
  local n = #args
  if (n == 2) then
    local tbl_26_ = {}
    local i_27_ = 0
    for _, v in ipairs(subcmds) do
      local val_28_
      if vim.startswith(v, arg_lead) then
        val_28_ = v
      else
        val_28_ = nil
      end
      if (nil ~= val_28_) then
        i_27_ = (i_27_ + 1)
        tbl_26_[i_27_] = val_28_
      else
      end
    end
    return tbl_26_
  else
    local cmd = args[2]
    if ((cmd ~= "log") and vim.list_contains(subcmds, cmd)) then
      local passwords = utils["list-passwords"]()
      local tbl_26_ = {}
      local i_27_ = 0
      for _, v in ipairs(passwords) do
        local val_28_
        if vim.startswith(v.text, arg_lead) then
          val_28_ = v.text
        else
          val_28_ = nil
        end
        if (nil ~= val_28_) then
          i_27_ = (i_27_ + 1)
          tbl_26_[i_27_] = val_28_
        else
        end
      end
      return tbl_26_
    else
      return nil
    end
  end
end
local function tail(arr)
  local elems = vim.tbl_extend("keep", arr, {})
  table.remove(elems, 1)
  return elems
end
local function ensure_unlocked()
  if utils["verify-gpg-auth"]() then
    return true
  else
    utils.debug("GPG key locked. Attempting to unlock...")
    local ok_3f = utils["unlock-gpg-key"]()
    if not ok_3f then
      utils.error("Failed to unlock GPG key.")
    else
    end
    return ok_3f
  end
end
local function unlock_in_background()
  local function _9_(ok_3f)
    if not ok_3f then
      return utils.error("Failed to unlock GPG key.")
    else
      return nil
    end
  end
  return utils["unlock-gpg-async"](_9_)
end
local function command_handler(_11_)
  local args = _11_.args
  local fargs = _11_.fargs
  local cmd = fargs[1]
  local path = table.concat(tail(fargs), " ")
  if (cmd == "copy") then
    if ensure_unlocked() then
      return pass.copy({text = path})
    else
      return nil
    end
  elseif (cmd == "edit") then
    if ensure_unlocked() then
      return pass.edit(nil, {text = path})
    else
      return nil
    end
  elseif (cmd == "insert") then
    if (path == "") then
      unlock_in_background()
      return pass.insert({finder = {filter = {pattern = path}}})
    else
      if ensure_unlocked() then
        return pass.edit(nil, {text = path})
      else
        return nil
      end
    end
  elseif (cmd == "delete") then
    return pass.delete(nil, {text = path})
  elseif (cmd == "rename") then
    return pass.rename(nil, {text = path})
  elseif (cmd == "log") then
    return pass.log()
  else
    local _ = cmd
    unlock_in_background()
    return pass.open(args)
  end
end
return vim.api.nvim_create_user_command("Pass", command_handler, {nargs = "*", complete = complete})
