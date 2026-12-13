-- 跟随 macOS 外观。其他平台或读取失败时，07:00 至 18:59 使用浅色主题。
-- 启动、重新获得焦点及每分钟检查一次，也可用 :ColorschemeSync 手动同步。
local light, dark = "tokyonight-day", "tokyonight-moon"
local interval_ms = 60000
local is_mac = vim.fn.has("mac") == 1
local command = { "defaults", "read", "-g", "AppleInterfaceStyle" }
local options = { text = true, timeout = 1500, env = { LC_ALL = "C" } }

local function theme(result)
  if result then
    if result.code == 0 then
      local style = vim.trim(result.stdout or "")
      if style == "Dark" then
        return dark
      elseif style == "Light" then
        return light
      end
    elseif result.code == 1 then
      -- 浅色模式通常没有这个键。兼容新旧版 defaults 的错误信息。
      local err = result.stderr or ""
      if err:find("Could not find key 'AppleInterfaceStyle'", 1, true)
        or err:find("AppleInterfaceStyle) does not exist", 1, true)
      then
        return light
      end
    end
  end
  local hour = tonumber(os.date("%H"))
  return hour >= 7 and hour < 19 and light or dark
end

local function read_appearance(callback)
  if is_mac then
    local ok, process = pcall(vim.system, command, options, callback)
    if ok then
      return process
    end
  end
  if callback then
    callback(nil)
  end
end

-- LazyVim 启动时需要立即加载主题，后续检查均异步执行。
local function load_theme()
  local process = read_appearance()
  vim.cmd.colorscheme(theme(process and process:wait()))
end

-- 重载配置时关闭旧定时器，并让已经排队的回调失效。
if _G.lazyvim_colorscheme_stop then
  _G.lazyvim_colorscheme_stop()
end
local timer
local pending, stopped = false, false
local function stop()
  stopped = true
  if timer and not timer:is_closing() then
    timer:close()
  end
end
_G.lazyvim_colorscheme_stop = stop

local function following()
  local name = vim.g.colors_name or ""
  return not stopped and (name == "tokyonight" or name:match("^tokyonight%-"))
end

local function sync()
  if pending or not following() then
    return
  end
  pending = true
  read_appearance(vim.schedule_wrap(function(result)
    pending = false
    -- 查询期间用户可能通过 <leader>uC 选择了其他主题。
    if following() then
      local target = theme(result)
      if vim.g.colors_name ~= target then
        vim.cmd.colorscheme(target)
      end
    end
  end))
end

local group = vim.api.nvim_create_augroup("lazyvim_colorscheme_follow_system", { clear = true })
local function start()
  timer = vim.uv.new_timer()
  if timer then
    timer:start(interval_ms, interval_ms, vim.schedule_wrap(sync))
  end
end

if vim.g.did_very_lazy then
  start()
else
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", once = true, callback = start })
end
vim.api.nvim_create_autocmd("FocusGained", { group = group, callback = sync })
vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = stop })
vim.api.nvim_create_user_command("ColorschemeSync", sync, { desc = "按系统外观同步 TokyoNight 主题" })

return {
  "LazyVim/LazyVim",
  opts = { colorscheme = load_theme },
}
