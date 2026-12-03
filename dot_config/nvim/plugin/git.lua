vim.pack.add({
  'https://github.com/NeogitOrg/neogit',
  'https://github.com/nvim-lua/plenary.nvim'  -- dependency
})
require('neogit').setup({
  disable_commit_confirmation = true,
  mappings = {
    popup = {
      ["F"] = "PullPopup",
      ["p"] = "PushPopup"
    }
  },
})

vim.pack.add({'https://github.com/lewis6991/gitsigns.nvim'})
require('gitsigns').setup()

vim.keymap.set('n', "<leader>gg", function() require('neogit').open() end, {desc = "Neogit"})
vim.keymap.set('n', "]h", function() require('gitsigns').nav_hunk("next") end, {desc = "Next hunk"})
vim.keymap.set('n', "[h", function() require('gitsigns').nav_hunk("prev") end, {desc = "Previous hunk"})
vim.keymap.set('n', "<leader>hh", function() require('gitsigns').preview_hunk() end, {desc = "Preview hunk"})
vim.keymap.set('n', "<leader>hs", function() require('gitsigns').stage_hunk() end, {desc = "Stage hunk"})
vim.keymap.set('n', "<leader>hx", function() require('gitsigns').reset_hunk() end, {desc = "Reset hunk"})
vim.keymap.set('n', "<leader>hz", function() require('gitsigns').undo_stage_hunk() end, {desc = "Undo stage hunk"})
local function visual_range() return {vim.fn.line('.'), vim.fn.line('v')} end
vim.keymap.set('x', "<leader>hs", function() require('gitsigns').stage_hunk(visual_range()) end, {desc = "Stage selected lines"})
vim.keymap.set('x', "<leader>hx", function() require('gitsigns').reset_hunk(visual_range()) end, {desc = "Reset selected lines"})
-- stage_hunk on already-staged lines unstages them
vim.keymap.set('x', "<leader>hz", function() require('gitsigns').stage_hunk(visual_range()) end, {desc = "Unstage selected lines"})
vim.keymap.set('n', "<leader>hb", function() require('gitsigns').blame_line() end, {desc = "Blame line"})

vim.pack.add({'https://github.com/sindrets/diffview.nvim'})
require('diffview').setup({
  keymaps = {
    view = {
      { "n", "q", function() require('diffview').close() end, { desc = "Close diffview" } }
    },
    file_panel = {
      { "n", "q", function() require('diffview').close() end, { desc = "Close diffview" } }
    }
  }
})
