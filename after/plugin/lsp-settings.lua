if vim.g.vscode then
    return
end

local api = vim.api
local fn = vim.fn
local lsp = vim.lsp

local lsp_hover = function ()
    vim.lsp.buf.hover({ border="single" })
end

local lsp_diagnostics = function ()
    vim.diagnostic.open_float({ border="single" })
end

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('LspKeymaps', { clear = true }),
    callback = function(args)
        local map = function(lhs, rhs)
            vim.keymap.set('n', lhs, rhs, { buffer = args.buf, silent = true })
        end

        map("gd", vim.lsp.buf.definition)
        map("gi", vim.lsp.buf.implementation)
        map("K", lsp_hover)
        map("<leader>K", lsp_diagnostics)
        map("<leader>w", vim.diagnostic.setloclist)
        map("<leader>rr", function() LSP_RENAME() end)
        map("gr", function() require("trouble").toggle("lsp_references") end)
    end,
})

vim.diagnostic.config({
    virtual_text = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
        },
    },
})

vim.lsp.config("*", {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

-- typescript {{{
local astro_package = vim.fn.stdpath("data") .. "/mason/packages/astro-language-server/node_modules"
local function typescript_sdk(root_dir)
    local tsdk = require("lspconfig.util").get_typescript_server_path(root_dir)
    if vim.fn.filereadable(tsdk .. "/typescript.js") == 1 then
        return tsdk
    end
    return vim.fn.stdpath("data") .. "/typescript-sdk/node_modules/typescript/lib"
end

vim.lsp.config("ts_ls", {
    before_init = function(_, config)
        config.init_options.tsserver = { path = typescript_sdk(config.root_dir) .. "/tsserver.js" }
    end,
    init_options = {
        plugins = {
            {
                name = "@astrojs/ts-plugin",
                location = astro_package .. "/@astrojs/ts-plugin",
                languages = { "javascript", "typescript" },
            },
        },
    },
})
vim.lsp.enable("ts_ls")
-- }}}
-- tailwind {{{
vim.lsp.config("tailwindcss", {
    root_dir = function(bufnr, on_dir)
        local marker = vim.fs.find(function(name, path)
            if name:match("^tailwind%.config%.[cm]?[jt]s$") then
                return true
            end
            if name ~= "package.json" then
                return false
            end
            local ok, package = pcall(function()
                return vim.json.decode(table.concat(vim.fn.readfile(path .. "/" .. name), "\n"))
            end)
            if not ok or type(package) ~= "table" then
                return false
            end
            return (package.dependencies or {}).tailwindcss ~= nil
                or (package.devDependencies or {}).tailwindcss ~= nil
        end, {
            path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
            upward = true,
            type = "file",
        })[1]
        if marker then
            on_dir(vim.fs.dirname(marker))
        end
    end,
})
vim.lsp.enable("tailwindcss")
-- }}}
-- svelte {{{
vim.lsp.enable("svelte")
-- }}}
-- astro {{{
vim.lsp.config("astro", {
    before_init = function(_, config)
        config.init_options.typescript.tsdk = typescript_sdk(config.root_dir)
    end,
})
vim.lsp.enable("astro")
-- }}}

-- clang {{{
vim.lsp.config("clangd", {
    cmd={
        "clangd",
        "--background-index",
        "--log=verbose"
    }
})
vim.lsp.enable("clangd")
-- }}}
-- rust {{{
vim.g.rustaceanvim = {
    -- Plugin configuration
    tools = { },
    -- LSP configuration
    server = {},
}
-- }}}
-- zig {{{
vim.lsp.enable("zls")
-- }}}
-- arduino {{{
-- vim.lsp.config("arduino_language_server", {
--     root_markers = { ".git", vim.fn.getcwd() },
-- })
-- vim.lsp.enable("arduino_language_server")
-- }}}
-- golang {{{
vim.lsp.config("gopls", {
    cmd = { "gopls", "serve" },
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
        },
    },
})
vim.lsp.enable("gopls")
-- vim.cmd([[autocmd BufWritePre *.go lua vim.lsp.buf.formatting_sync(nil, 1000)]])
-- }}}
-- gleam {{{
vim.lsp.enable("gleam")
-- }}}

-- ocaml {{{
vim.lsp.config("ocamllsp", {
    cmd={"/Users/amitavnott/.opam/default/bin/ocamllsp"}
})
vim.lsp.enable("ocamllsp")

vim.lsp.config("millet", {
    cmd={"millet-ls"},
    filetypes={"sml", "cm", "mlb" },
    root_markers = { ".git", vim.fn.getcwd() },
})
vim.lsp.enable("millet")
-- }}}
-- elixir {{{
vim.lsp.config("elixirls", {
    cmd = {"elixir-ls"}
});
vim.lsp.enable("elixirls")
-- }}}
-- erlang {{{
vim.lsp.enable("erlangls")
-- }}}
-- haskell {{{
vim.lsp.config("hls", {
    filetypes = { 'haskell', 'lhaskell', 'cabal' }
})
vim.lsp.enable("hls")
-- }}}
-- scala {{{
vim.lsp.enable("metals")
-- }}}

-- vhdl {{{
vim.lsp.enable("vhdl_ls")
-- }}}

-- python {{{
vim.lsp.enable("pylsp")
-- }}}
-- lua {{{
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = {
                globals = {
                    'vim',
                    'describe',
                    'it'
                },
            },
        }
    }
})
vim.lsp.enable("lua_ls")
-- }}}

-- latex {{{
vim.lsp.enable("ltex")
-- }}}
-- typst {{{
vim.lsp.enable("tinymist")
-- }}}

vim.lsp.config("blood", {
    cmd = { "blood", "lsp" },
    filetypes = { "blood" },
    root_dir = function(bufnr, on_dir)
        local name = vim.api.nvim_buf_get_name(bufnr)
        local root = vim.fs.root(name, "workspace.blood")
            or vim.fs.root(name, "package.blood")
            or vim.fs.root(name, ".git")
        if root then
            on_dir(root)
        end
    end,
})
vim.lsp.enable("blood")

vim.cmd([[set completeopt=menuone,noinsert,noselect]])

local function lsp_rename()
    local current_word = fn.expand("<cword>")

    local popup = require('popup')
    local bufnr = api.nvim_create_buf(false, false)

    local width = 60
    local height = 10
    local borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" }

    local _, win = popup.create(bufnr, {
        title = "Rename Token",
        highlight = "Normal",
        line = math.floor(((vim.o.lines - height) / 2) - 1),
        col = math.floor((vim.o.columns - width) / 2),
        minwidth = width,
        minheight = height,
        borderchars = borderchars,
    })

    api.nvim_set_option_value(
        "winhl",
        "Normal:HarpoonBorder",
        { win = win.border.win_id }
    )

    api.nvim_set_option_value('buftype', 'prompt', { buf = bufnr })
    api.nvim_buf_set_keymap(bufnr, 'i', '<esc>', '<cmd>q!<cr><esc>', { noremap = true })
    api.nvim_buf_set_keymap(bufnr, 'n', '<esc>', '<cmd>q!<cr><esc>', { noremap = true })

    vim.cmd [[ :startinsert ]]

    fn.prompt_setprompt(bufnr, string.format('rename %s to > ', current_word))
    fn.prompt_setcallback(bufnr, function(new_name)
        vim.cmd([[ q! ]])
        vim.schedule(function()
            lsp.buf.rename(new_name)
        end)
    end)
end

local lsp_code_actions = function()
    vim.lsp.buf.code_action()
end

LSP_RENAME = lsp_rename
LSP_CODE_ACTIONS = lsp_code_actions
