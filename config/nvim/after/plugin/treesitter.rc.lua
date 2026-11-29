-- VS Code provides syntax highlighting and indentation.
if vim.g.vscode then
  -- Built-in filetype plugins can start Treesitter independently.
  vim.treesitter.start = function() end

  -- The extension also parses on editor events, even without highlighting.
  vim.api.nvim_create_autocmd('VimEnter', {
    once = true,
    callback = function()
      pcall(vim.api.nvim_clear_autocmds, { group = 'vscode.treesitter' })
    end,
  })
  return
end

local status, ts = pcall(require, "nvim-treesitter.configs")
if (not status) then return end

ts.setup {
  highlight = {
    enable = true,
    disable = {},
  },
  indent = {
    enable = true,
    disable = {},
  },
  ensure_installed = {
    "tsx",
    "toml",
    "fish",
    "php",
    "json",
    "yaml",
    "css",
    "html",
    "lua"
  },
}

local parser_config = require "nvim-treesitter.parsers".get_parser_configs()
parser_config.tsx.filetype_to_parsername = { "javascript", "typescript.tsx" }
