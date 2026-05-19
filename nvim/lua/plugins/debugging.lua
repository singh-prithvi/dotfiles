return {
    "mfussenegger/nvim-dap",

    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
    },

    config = function()
        require("dapui").setup()

        local dap, dapui = require("dap"), require("dapui")

        -- ─── codelldb adapter ──────────────────────────────────────────────
        -- codelldb is installed by Mason (see lsp.lua ensure_installed).
        -- Mason path: ~/.local/share/nvim/mason/bin/codelldb
        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = {
                command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
                args = { "--port", "${port}" },
            },
        }

        -- ─── C / C++ debugger config ───────────────────────────────────────
        dap.configurations.cpp = {
            {
                name = "Launch file",
                type = "codelldb",
                request = "launch",

                program = function()
                    -- Compiles to ~/temp/<filename> (same dir nvim F5 runner uses)
                    local file = vim.fn.expand("%:p:r")
                    local exe = vim.fn.expand("~/temp/") .. vim.fn.expand("%:t:r")

                    vim.fn.mkdir(vim.fn.expand("~/temp"), "p")

                    local cmd = string.format("g++ -std=c++20 -g '%s.cpp' -o '%s'", file, exe)

                    print("Compiling...")
                    vim.fn.system(cmd)

                    if vim.v.shell_error ~= 0 then
                        print("Compilation failed")
                        return nil
                    end

                    print("Compilation successful")
                    return exe
                end,

                cwd = "${workspaceFolder}",
                stopOnEntry = false,
            },
        }

        -- C shares C++ config
        dap.configurations.c = dap.configurations.cpp

        -- ─── dap-ui auto open/close ────────────────────────────────────────
        dap.listeners.before.attach.dapui_config    = function() dapui.open() end
        dap.listeners.before.launch.dapui_config    = function() dapui.open() end
        dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
        dap.listeners.before.event_exited.dapui_config     = function() dapui.close() end

        -- ─── Keymaps ──────────────────────────────────────────────────────
        vim.keymap.set("n", "<Leader>dt", ":DapToggleBreakpoint<CR>",  { desc = "Toggle breakpoint" })
        vim.keymap.set("n", "<Leader>dc", ":DapContinue<CR>",          { desc = "Continue" })
        vim.keymap.set("n", "<Leader>dx", ":DapTerminate<CR>",         { desc = "Terminate session" })
        vim.keymap.set("n", "<Leader>do", ":DapStepOver<CR>",          { desc = "Step over" })
        vim.keymap.set("n", "<Leader>di", ":DapStepInto<CR>",          { desc = "Step into" })
        vim.keymap.set("n", "<Leader>dO", ":DapStepOut<CR>",           { desc = "Step out" })

        -- F6 = toggle breakpoint + start debugger
        vim.keymap.set("n", "<F6>", function()
            dap.toggle_breakpoint()
            dap.continue()
        end, { desc = "Breakpoint + Start Debugging" })
    end,
}
