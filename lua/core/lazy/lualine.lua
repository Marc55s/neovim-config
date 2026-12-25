-- ~/.config/nvim/lua/plugins/lualine.lua  (lazy.nvim)

---------------------------------------------------------------- settings
local tint = 0.18 -- strength of the mode box (0 = invisible, 1 = solid)

-- Highlight groups each mode borrows its color from
local accents = {
  normal = "Function",
  insert = "String",
  visual = "Statement",
  replace = "DiagnosticError",
  command = "DiagnosticWarn",
  terminal = "Type",
}

---------------------------------------------------------------- colors
local function color(group, attr)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  return hl[attr] and string.format("#%06x", hl[attr])
end

local function blend(top, bottom, alpha)
  local function channel(i)
    local a = tonumber(top:sub(i, i + 1), 16)
    local b = tonumber(bottom:sub(i, i + 1), 16)
    return math.floor(a * alpha + b * (1 - alpha) + 0.5)
  end
  return string.format("#%02x%02x%02x", channel(2), channel(4), channel(6))
end

local function theme()
  local dark = vim.o.background == "dark"
  local text = color("Normal", "fg") or (dark and "#d0d0d0" or "#303030")
  local muted = color("Comment", "fg") or text
  -- transparent colorschemes have no background, so mix with black or white
  local base = color("Normal", "bg") or (dark and "#000000" or "#ffffff")

  local plain = { fg = muted, bg = "NONE" }
  local result = {
    inactive = { a = plain, b = plain, c = plain },
  }

  for mode, group in pairs(accents) do
    local accent = color(group, "fg") or text
    result[mode] = {
      a = { fg = accent, bg = blend(accent, base, tint), gui = "bold" },
      b = { fg = text, bg = "NONE" },
      c = { fg = text, bg = "NONE" },
      x = plain,
      y = { fg = text, bg = "NONE" },
      z = { fg = accent, bg = "NONE", gui = "bold" },
    }
  end

  -- some schemes (like gruvbox) paint or reverse the bar, which hides text
  for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
    vim.api.nvim_set_hl(0, group, { fg = text, bg = "NONE" })
  end

  return result
end

---------------------------------------------------------------- components
-- search term with match count, e.g. foo(2/7); hidden once you run :noh
local function search_result()
  if vim.v.hlsearch == 0 then
    return ""
  end
  local term = vim.fn.getreg("/")
  local ok, count = pcall(vim.fn.searchcount, { maxcount = 9999 })
  if term == "" or not ok or not count.total then
    return ""
  end
  -- "%" is special in a statusline, so double it
  return (string.format("%s(%d/%d)", term, count.current, count.total):gsub("%%", "%%%%"))
end

---------------------------------------------------------------- layout
local sections = {
  lualine_a = { { "mode", padding = 3 } },
  lualine_b = { { "branch", icon = "\u{e0a0}" } },
  lualine_c = {
    { "filename", path = 1, symbols = { modified = "●", readonly = "\u{f023}" } },
    { "diff", symbols = { added = "+", modified = "~", removed = "-" } },
  },
  lualine_x = {
    search_result,
    { "diagnostics", symbols = { error = "\u{f057} ", warn = "\u{f071} ", info = "\u{f05a} ", hint = "󰌵 " } },
    { "filetype", colored = false },
  },
  lualine_y = { "location" },
  lualine_z = { "progress" },
}

---------------------------------------------------------------- plugin
local function setup()
  require("lualine").setup({
    options = {
      theme = theme(),
      globalstatus = false,
      component_separators = "",
      section_separators = "",
      padding = 2,
    },
    sections = sections,
  })
end

return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  config = function()
    vim.o.showmode = false
    setup()

    -- rebuild the colors whenever the colorscheme changes
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("LualineAdaptive", { clear = true }),
      callback = vim.schedule_wrap(setup),
    })
  end,
}
