-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
local error_color = "#ff3333"
-- local warn_color = "#dbc074" -- muted yellow
-- local warn_color = "#e5c07b"
local warn_color = "#f1c40f"

-- All groups that show diagnostic text or signs
local error_groups = {
  "DiagnosticError",
  "DiagnosticVirtualTextError",
  "DiagnosticSignError",
  "DiagnosticUnderlineError",
  "DiagnosticFloatingError",
}

local warn_groups = {
  "DiagnosticWarn",
  "DiagnosticVirtualTextWarn",
  "DiagnosticSignWarn",
  "DiagnosticUnderlineWarn",
  "DiagnosticFloatingWarn",
}
-- Error groups: plain, no underline, no bold
for _, group in ipairs(error_groups) do
  vim.api.nvim_set_hl(0, group, { fg = error_color, undercurl = false, bold = false })
end

-- Warning groups: same, but with muted yellow
for _, group in ipairs(warn_groups) do
  vim.api.nvim_set_hl(0, group, { fg = warn_color, undercurl = false, bold = false })
end

-- Command-line messages (optional)
vim.api.nvim_set_hl(0, "ErrorMsg", { fg = error_color, bold = false })
vim.api.nvim_set_hl(0, "WarningMsg", { fg = warn_color, bold = false })

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4

vim.lsp.enable("gleam")

vim.api.nvim_create_autocmd("User", {
  pattern = "LazyVimStarted",
  once = true,
  callback = function()
    -- Disable velvet features that cause server errors (register BEFORE enable)
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("VelvetDisableFeatures", { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "velvet" then
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
          client.server_capabilities.inlayHintProvider = false
        end
      end,
    })

    -- Velvet LSP server definition (Neovim 0.13 built-in)
    vim.lsp.config("velvet", {
      cmd = { vim.fn.expand("velvet"), "--stdio" },
      filetypes = { "v", "vsh", "vv" },
      root_markers = { "v.mod", ".git" },
      exit_timeout = true,
    })
    vim.lsp.enable("velvet")

    -- Custom run commands from the Velvet LSP
    vim.lsp.commands["velvet.runWorkspace"] = function(cmd, ctx)
      local args = cmd.arguments or {}
      if #args > 0 then
        local dir = vim.fn.fnamemodify(args[1], ":h")
        vim.cmd("split | terminal v run " .. vim.fn.shellescape(dir))
      end
    end

    vim.lsp.commands["velvet.runFile"] = function(cmd, ctx)
      local args = cmd.arguments or {}
      if #args > 0 then
        vim.cmd("split | terminal v run " .. vim.fn.shellescape(args[1]))
      end
    end

    vim.lsp.commands["velvet.runTests"] = function(cmd, ctx)
      local args = cmd.arguments or {}
      local path = args[1]
      local name = args[2]
      if path then
        if name then
          vim.cmd("split | terminal v test -run " .. vim.fn.shellescape(name) .. " " .. vim.fn.shellescape(path))
        else
          vim.cmd("split | terminal v test " .. vim.fn.shellescape(path))
        end
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "vantablack",
      group = vim.api.nvim_create_augroup("VantablackOverrides", { clear = true }),
      callback = function()
        vim.api.nvim_set_hl(0, "Comment", { fg = "#7a7a7a", italic = true })
        vim.api.nvim_set_hl(0, "String", { fg = "#9a9a9a" })
        vim.api.nvim_set_hl(0, "@comment", { fg = "#7a7a7a", italic = true })
        vim.api.nvim_set_hl(0, "@string", { fg = "#9a9a9a" })
      end,
    })
  end,
})

require("dap").set_log_level("TRACE")
local dap = require("dap")
dap.adapters.mix_task = {
  type = "executable",
  command = vim.fn.expand("~/.local/share/nvim/mason/packages/elixir-ls/debug_adapter.sh"),
  args = {},
  env = {
    PATH = vim.fn.getenv("PATH"),
    HOME = vim.fn.getenv("HOME"),
  },
}

dap.configurations.elixir = {
  {
    type = "mix_task",
    name = "mix tasks.DebugRun",
    task = "debug_run",
    taskArgs = {},
    request = "launch",
    startApps = true,
    projectDir = "${workspaceFolder}",
  },
}
