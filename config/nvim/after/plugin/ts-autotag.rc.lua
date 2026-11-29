-- VS Code provides highlighting, indentation, and tag completion.
if vim.g.vscode then return end

local status, autotag = pcall(require, 'nvim-ts-autotag')
if (not status) then return end

autotag.setup()
