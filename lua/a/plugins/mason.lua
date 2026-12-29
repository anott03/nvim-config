return {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    config = function()
        require("mason").setup()

        local sdk_dir = vim.fn.stdpath("data") .. "/typescript-sdk"
        if vim.fn.filereadable(sdk_dir .. "/node_modules/typescript/lib/tsserver.js") == 0 then
            vim.system({
                "npm", "install", "--prefix", sdk_dir,
                "--save-exact", "--no-audit", "--no-fund", "typescript@5.9.3",
            }, { text = true }, function(result)
                vim.schedule(function()
                    if result.code ~= 0 then
                        vim.notify("TypeScript SDK installation failed: " .. result.stderr, vim.log.levels.ERROR)
                    else
                        vim.notify("TypeScript SDK installed. Restart Neovim to attach language servers.")
                    end
                end)
            end)
        end

        local registry = require("mason-registry")
        local packages = {
            "typescript-language-server",
            "astro-language-server",
            "tailwindcss-language-server",
            "svelte-language-server",
        }
        local missing = vim.tbl_filter(function(name)
            return not registry.is_installed(name)
        end, packages)
        if #missing == 0 then
            return
        end

        registry.refresh(function()
            for _, name in ipairs(missing) do
                local package = registry.get_package(name)
                if not package:is_installed() and not package:is_installing() then
                    package:install()
                end
            end
        end)
    end
}
