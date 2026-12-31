local autocmd = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("user_config", { clear = true })

local theme_file = vim.fn.stdpath("data") .. "/last_theme.txt"

local function save_theme(theme)
    if not theme or theme == "" then return end
    if not vim.tbl_contains(vim.fn.getcompletion("", "color"), theme) then return end
    local ok, result = pcall(vim.fn.writefile, { theme }, theme_file)
    if not ok or result ~= 0 then
        vim.notify("Error saving theme", vim.log.levels.ERROR)
    end
end

local function load_theme()
    if vim.fn.filereadable(theme_file) == 0 then return end
    local theme = vim.trim(vim.fn.readfile(theme_file)[1] or "")
    if theme ~= "" and not pcall(vim.cmd.colorscheme, theme) then
        vim.notify("Colorscheme not found: " .. theme, vim.log.levels.WARN)
    end
end

local function set_picker_highlights()
    local function get_hl(name)
        return vim.api.nvim_get_hl(0, { name = name, link = false })
    end
    local bg = get_hl("Normal").bg or "#000000"
    local bg_alt = get_hl("Visual").bg or "#1e1e2e"
    local green = get_hl("String").fg or "#a6e3a1"
    local red = get_hl("Error").fg or "#f38ba8"

    local highlights = {
        SnacksPicker = { bg = bg },
        SnacksPickerBorder = { fg = bg_alt, bg = bg },
        SnacksPickerPreview = { bg = bg },
        SnacksPickerPreviewTitle = { fg = bg, bg = green },
        SnacksPickerInputSearch = { fg = red, bg = bg },
        SnacksPickerList = { bg = bg },
        SnacksPickerListBorder = { fg = bg, bg = bg },
        SnacksPickerListTitle = { fg = bg, bg = bg },
    }
    for name, value in pairs(highlights) do
        vim.api.nvim_set_hl(0, name, value)
    end
end

autocmd("VimEnter", {
    group = group,
    nested = true,
    callback = load_theme,
})

autocmd("ColorScheme", {
    group = group,
    callback = function(ev)
        vim.g.colors_name = ev.match
        save_theme(ev.match)
        set_picker_highlights()
        local ok, lualine = pcall(require, "lualine")
        if ok then lualine.refresh() end
    end,
})

autocmd("User", {
    group = group,
    pattern = "VeryLazy",
    callback = set_picker_highlights,
})

autocmd("FileType", {
    group = group,
    pattern = "markdown",
    callback = function()
        vim.opt_local.conceallevel = 2
    end,
})

autocmd("FileType", {
    group = group,
    pattern = { "c", "cpp" },
    callback = function()
        vim.opt_local.wrap = false
        vim.opt_local.expandtab = false
        vim.opt_local.shiftwidth = 4
        vim.opt_local.tabstop = 4
        vim.opt_local.softtabstop = 4
    end,
})

autocmd("FileType", {
    group = group,
    pattern = "cmake",
    callback = function()
        vim.lsp.start({
            name = "neocmake",
            cmd = { "neocmakelsp", "stdio" },
            root_dir = vim.fn.getcwd(),
            init_options = {
                format = { enable = true },
                lint = { enable = true },
                scan_cmake_in_package = true,
            },
        })
    end,
})

autocmd("LspAttach", {
    group = group,
    callback = function(ev)
        local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("<leader>vws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
        map("<leader>vd", vim.diagnostic.open_float, "Show diagnostic")
    end,
})

autocmd("TextYankPost", {
    group = group,
    desc = "Highlight when yanking (copying) text",
    callback = function()
        vim.hl.on_yank()
    end,
})
