return {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        win = { position = "bottom", size = 10 },
        auto_open = false,
        auto_close = false,
        auto_preview = true,
        multiline = true,
        indent_guides = true,
        keys = {
            ["<tab>"] = "jump",
            ["<c-x>"] = "jump_split",
            j = "next",
            k = "prev",
            K = "preview",
        },
        modes = {
            workspace_diagnostics = { mode = "diagnostics" },
            document_diagnostics = { mode = "diagnostics", filter = { buf = 0 } },
            lsp_definitions = { auto_jump = true },
        },
    },
}
