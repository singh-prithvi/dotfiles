return {
    "mfussenegger/nvim-dap",

    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
    },

    config = function()
        require("dapui").setup()

        local dap, dapui = require("dap"), require("dapui")

        -- codelldb adapter
        dap.adapters.codelldb = {
            type = "executable",
            command = "codelldb",
        }

        -- C / C++ debugger config
        dap.configurations.cpp = {
            {
                name = "Launch file",
                type = "codelldb",
                request = "launch",

                program = function()
                    local file = vim.fn.expand("%:p:r")
                    local exe = vim.fn.expand("~/temp/") .. vim.fn.expand("%:t:r")

                    vim.fn.mkdir(vim.fn.expand("~/temp"), "p")

                    local cmd = string.format("g++ -g '%s.cpp' -o '%s'", file, exe)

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

        dap.configurations.c = dap.configurations.cpp

        -- dap-ui auto open/close
        dap.listeners.before.attach.dapui_config = function()
            dapui.open()
        end

        dap.listeners.before.launch.dapui_config = function()
            dapui.open()
        end

        dap.listeners.before.event_terminated.dapui_config = function()
            dapui.close()
        end

        dap.listeners.before.event_exited.dapui_config = function()
            dapui.close()
        end

        -- keymaps
        vim.keymap.set("n", "<Leader>dt", ":DapToggleBreakpoint<CR>")
        vim.keymap.set("n", "<Leader>dc", ":DapContinue<CR>")
        vim.keymap.set("n", "<Leader>dx", ":DapTerminate<CR>")
        vim.keymap.set("n", "<Leader>do", ":DapStepOver<CR>")

        -- F6 = breakpoint + start debugger
        vim.keymap.set("n", "<F6>", function()
            dap.toggle_breakpoint()
            dap.continue()
        end, { desc = "Breakpoint + Start Debugging" })
    end,
}
