-- Neovim config: a light IDE in the Nord colors, see the README for the keys

-- Set by .zshrc on the text console of the machine (/dev/tty1 etc., not SSH), which can
-- not show a Nerd Font: leave the icons out there
local plain = (vim.env.STARSHIP_CONFIG or ''):find('starship-plain', 1, true) ~= nil

-- Before the plugins: the leader key, and no netrw because nvim-tree replaces it
vim.g.mapleader = ' '
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

---------------------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------------------
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.signcolumn = 'yes'
vim.o.colorcolumn = '120'
vim.o.scrolloff = 10
vim.o.showbreak = plain and '> ' or '↪ '
vim.o.list = true
vim.o.listchars = 'tab:  ,trail:·,nbsp:+'
vim.o.mouse = 'a'
vim.o.termguicolors = true
vim.o.winborder = plain and 'single' or 'rounded'
vim.o.laststatus = 3   -- one status bar for all windows
vim.o.showmode = false -- the status bar shows it
vim.o.updatetime = 300

-- 4 spaces, .editorconfig files can change it per project
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undofile = true

-- Completion while typing: language server, then words from the open files
vim.o.autocomplete = true
vim.o.complete = 'o,.,w,b'
vim.o.completeopt = 'menuone,noselect,popup'
vim.o.pumheight = 12

---------------------------------------------------------------------------------------
-- Plugins, the versions are in nvim-pack-lock.json. Update with :packupdate
---------------------------------------------------------------------------------------
vim.pack.add({
    'https://github.com/gbprod/nord.nvim',
    'https://github.com/nvim-tree/nvim-web-devicons',
    'https://github.com/nvim-tree/nvim-tree.lua',
    'https://github.com/nvim-lualine/lualine.nvim',
    'https://github.com/lewis6991/gitsigns.nvim',
    'https://github.com/ibhagwan/fzf-lua',
}, { confirm = false })

-- Nord palette, same as starship.toml
local nord = {
    polar0 = '#2e3440', polar1 = '#3b4252', polar2 = '#434c5e', polar3 = '#4c566a',
    snow0 = '#d8dee9', frost1 = '#88c0d0', frost3 = '#5e81ac',
    red = '#bf616a', yellow = '#ebcb8b', green = '#a3be8c', purple = '#b48ead',
}

require('nord').setup({
    on_highlights = function(hl)
        -- borders like the tmux panes
        hl.WinSeparator = { fg = nord.polar3, bg = nord.polar0 }
        hl.NvimTreeWinSeparator = hl.WinSeparator
        hl.Whitespace = { fg = nord.yellow } -- spaces at the end of a line
    end,
})
vim.cmd.colorscheme('nord')

require('gitsigns').setup()

require('fzf-lua').setup({
    defaults = { file_icons = not plain, git_icons = false },
    winopts = { border = vim.o.winborder, preview = { border = vim.o.winborder } },
})

-- File tree
require('nvim-tree').setup({
    hijack_directories = { enable = false },
    view = { width = 32 },
    filters = { git_ignored = false },
    renderer = {
        root_folder_label = ':t',
        icons = {
            show = { file = not plain, folder = not plain, folder_arrow = true },
            glyphs = {
                folder = plain and { arrow_closed = '+', arrow_open = '-' } or {},
                git = {
                    unstaged = '*', staged = '+', untracked = '?', renamed = '>',
                    deleted = '-', unmerged = '!', ignored = '',
                },
            },
        },
    },
})

-- `nvim some/directory` opens the tree there
vim.api.nvim_create_autocmd('VimEnter', {
    callback = function(ev)
        if vim.fn.isdirectory(ev.file) == 1 then
            vim.cmd.cd(vim.fn.fnameescape(ev.file))
            vim.cmd.enew()
            vim.cmd.bwipeout(ev.buf)
            require('nvim-tree.api').tree.open()
        end
    end,
})

---------------------------------------------------------------------------------------
-- Status bar and open files, in the style of the tmux status bar and starship prompt:
-- segments are split by a dark (polar0) chevron
---------------------------------------------------------------------------------------
local icon = function(char) return plain and '' or char end
local arrow_right, arrow_left = icon('\u{e0b0}'), icon('\u{e0b2}')
local round_left, round_right = icon('\u{e0b6}'), icon('\u{e0b4}')

-- One separator character, colors may be a function
local sep = function(char, fg, bg, cond)
    return {
        function() return char end,
        padding = 0,
        cond = cond,
        color = function()
            return { fg = type(fg) == 'function' and fg() or fg, bg = bg }
        end,
    }
end

local mode_color = function()
    local colors = {
        i = nord.green, t = nord.green, R = nord.red, c = nord.yellow,
        v = nord.purple, V = nord.purple, ['\22'] = nord.purple,
    }
    return colors[vim.fn.mode():sub(1, 1)] or nord.frost3
end

local in_git = function() return (vim.b.gitsigns_head or '') ~= '' end
local dark = function(bg) return { fg = nord.polar0, bg = bg, gui = 'bold' } end
local bar = { fg = nord.snow0, bg = nord.polar1 }

require('lualine').setup({
    options = {
        theme = { normal = { a = bar, b = bar, c = bar } },
        icons_enabled = not plain,
        section_separators = '',
        component_separators = '',
        globalstatus = true,
    },
    sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {
            { 'mode', color = function() return dark(mode_color()) end },
            sep(arrow_right, mode_color, nord.polar0),
            sep(arrow_right, nord.polar0, nord.polar2, in_git),
            {
                function() return icon('\u{e0a0} ') .. vim.b.gitsigns_head end,
                cond = in_git,
                color = { fg = nord.green, bg = nord.polar2, gui = 'bold' },
            },
            sep(arrow_right, nord.polar2, nord.polar0, in_git),
            sep(arrow_right, nord.polar0, nord.frost1),
            {
                'filename',
                path = 1,
                symbols = { modified = '*', readonly = '[read only]', unnamed = '[new]' },
                fmt = function(name)
                    -- the file tree and the search window have no file: show the directory
                    local special = vim.bo.filetype == 'NvimTree' or vim.bo.filetype == 'fzf'
                    return special and vim.fn.fnamemodify(vim.fn.getcwd(), ':~') or name
                end,
                color = dark(nord.frost1),
            },
            sep(arrow_right, nord.frost1, nord.polar0),
            sep(arrow_right, nord.polar0, nord.polar1),
        },
        lualine_x = {
            {
                'diagnostics',
                symbols = plain and { error = 'E', warn = 'W', info = 'I', hint = 'H' } or nil,
            },
            sep(round_left, nord.frost3, nord.polar1),
            {
                function() return vim.bo.filetype ~= '' and vim.bo.filetype or 'text' end,
                color = dark(nord.frost3),
            },
            sep(arrow_left, nord.polar0, nord.frost3),
            sep(arrow_left, nord.frost1, nord.polar0),
            { 'location', color = dark(nord.frost1) },
            { 'progress', color = dark(nord.frost1) },
            sep(round_right, nord.frost1, nord.polar1),
        },
        lualine_y = {},
        lualine_z = {},
    },
    tabline = {
        lualine_c = {
            {
                'buffers',
                section_separators = { left = arrow_right, right = arrow_right },
                symbols = { modified = ' *', alternate_file = '', directory = '' },
                filetype_names = { NvimTree = 'Files', fzf = 'Search' }, -- while these have the focus
                buffers_color = { active = dark(nord.frost1), inactive = bar },
                max_length = function() return vim.o.columns end,
            },
        },
    },
})

---------------------------------------------------------------------------------------
-- Language servers: each one starts only if it is installed
---------------------------------------------------------------------------------------
local servers = {
    clangd = {
        cmd = { 'clangd' },
        filetypes = { 'c', 'cpp' },
        root_markers = { '.clangd', 'compile_commands.json', '.git' },
    },
    pylsp = {
        cmd = { 'pylsp' },
        filetypes = { 'python' },
        root_markers = { 'pyproject.toml', 'setup.py', 'requirements.txt', '.git' },
    },
    dart = {
        cmd = { 'dart', 'language-server', '--protocol=lsp' },
        filetypes = { 'dart' },
        root_markers = { 'pubspec.yaml', '.git' },
    },
}
for name, config in pairs(servers) do
    if vim.fn.executable(config.cmd[1]) == 1 then
        vim.lsp.config(name, config)
        vim.lsp.enable(name)
    end
end

vim.diagnostic.config({ virtual_text = true, severity_sort = true })

---------------------------------------------------------------------------------------
-- Keys
---------------------------------------------------------------------------------------
local map = function(mode, key, action, desc, opts)
    vim.keymap.set(mode, key, action, vim.tbl_extend('force', { desc = desc }, opts or {}))
end

-- Close the file but keep the window, asks about unsaved changes
local close_file = function()
    local buf = vim.api.nvim_get_current_buf()
    if not vim.bo[buf].buflisted then return end
    vim.cmd.bprevious()
    if vim.api.nvim_get_current_buf() == buf then vim.cmd.enew() end
    pcall(vim.cmd, 'confirm bdelete ' .. buf)
    if vim.bo[buf].buflisted then vim.cmd.buffer(buf) end -- cancelled
end

map('n', '<C-n>', '<Cmd>NvimTreeToggle<CR>', 'Toggle the file tree')
map('n', '<leader>e', '<Cmd>NvimTreeFindFile!<CR>', 'Show this file in the tree')
map('n', '<C-p>', '<Cmd>FzfLua files<CR>', 'Find a file')
map('n', '<leader>/', '<Cmd>FzfLua live_grep<CR>', 'Search text in the project')
map('n', '<S-h>', '<Cmd>bprevious<CR>', 'Previous open file')
map('n', '<S-l>', '<Cmd>bnext<CR>', 'Next open file')
map('n', '<leader>x', close_file, 'Close the file')
map('n', '[g', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'Previous problem')
map('n', ']g', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'Next problem')

-- Completion menu: Tab moves, Enter accepts the selected item
map('i', '<Tab>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>' end, 'Next item', { expr = true })
map('i', '<S-Tab>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' end, 'Previous item', { expr = true })
map('i', '<CR>', function()
    return vim.fn.complete_info({ 'selected' }).selected >= 0 and '<C-y>' or '<CR>'
end, 'Accept the item', { expr = true })

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        vim.lsp.completion.enable(true, ev.data.client_id, ev.buf)
        -- nowait: do not wait for the longer default keys, such as grn
        local lsp = function(mode, key, action, desc)
            map(mode, key, action, desc, { buffer = ev.buf, nowait = true })
        end
        lsp('n', 'gd', vim.lsp.buf.definition, 'Definition')
        lsp('n', 'gr', vim.lsp.buf.references, 'References')
        lsp('n', 'gi', vim.lsp.buf.implementation, 'Implementation')
        lsp('n', 'gy', vim.lsp.buf.type_definition, 'Type definition')
        lsp('n', '<leader>r', vim.lsp.buf.rename, 'Rename')
        lsp({ 'n', 'x' }, '<leader>a', vim.lsp.buf.code_action, 'Code action')
        lsp({ 'n', 'x' }, '<leader>f', vim.lsp.buf.format, 'Format')
    end,
})
