return {
    "Pocco81/HighStr.nvim",
    config = function()
        vim.g.HSHighlightGroups = {
            "FireHighlight",
        }

        vim.api.nvim_set_hl(0, "FireHighlight", {
            bg = "#ff5a36",
            fg = "#ffffff",
        })
    end,
}
