vim.pack.add({
  "https://github.com/folke/snacks.nvim"
})

require('snacks').setup({
  bigfile = {},
  indent = { animate = { enabled = false }},
  lazygit = {
    config = {
      os = {
        -- Hide the lazygit float first (synchronously, via --remote-expr), then
        -- open the file in the window that was active before lazygit.
        edit = [[nvim --server "$NVIM" --remote-expr "v:lua.LazygitHide()" >/dev/null; nvim --server "$NVIM" --remote {{filename}}]],
        editAtLine = [[nvim --server "$NVIM" --remote-expr "v:lua.LazygitHide()" >/dev/null; nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-expr "cursor({{line}}, 1)" >/dev/null]],
        openDirInEditor = [[nvim --server "$NVIM" --remote-expr "v:lua.LazygitHide()" >/dev/null; nvim --server "$NVIM" --remote {{dir}}]],
        suspendOnEdit = false,
      },
    },
  },
  rename = {},
  zen = {}
})

-- Called from lazygit (see `os.edit` above): hide lazygit floats so the
-- edited file opens in a regular window. lazygit keeps running in the background.
function _G.LazygitHide()
  for _, term in ipairs(Snacks.terminal.list()) do
    local cmd = type(term.cmd) == "table" and term.cmd[1] or term.cmd
    if term:win_valid() and type(cmd) == "string" and cmd:match("^lazygit") then
      term:hide()
    end
  end
  return 0
end

vim.keymap.set("n", "<leader>lg", function() Snacks.lazygit.open() end, { desc = "Lazygit" })
vim.keymap.set("n", "<leader>z", function() Snacks.zen.zoom() end, { desc = "Toggle zoom" })
vim.keymap.set("n", "<leader>fR", function() Snacks.rename.rename_file() end, { desc = "Rename file" })
