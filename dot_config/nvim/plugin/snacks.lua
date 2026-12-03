vim.pack.add({
  "https://github.com/folke/snacks.nvim"
})

require('snacks').setup({
  bigfile = {},
  indent = { animate = { enabled = false }},
  lazygit = {}, -- extra lazygit config lives in ../config/lazygit.yml
  rename = {},
  zen = {}
})

-- Called from lazygit (see config/lazygit.yml): hide lazygit floats so the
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

-- Add nvim-specific lazygit config (q = hide, Q = quit) on top of the user's
-- default lazygit config. Snacks appends its theme file to this list.
local function lazygit_open()
  local extra = vim.fn.stdpath("config") .. "/config/lazygit.yml"
  local files = vim.tbl_filter(function(v) return v:match("%S") end,
    vim.split(vim.env.LG_CONFIG_FILE or "", ",", { plain = true }))
  if not vim.tbl_contains(files, extra) then
    if #files == 0 then
      local dir = vim.split(vim.fn.system({ "lazygit", "-cd" }), "\n")[1]
      if vim.v.shell_error == 0 and vim.uv.fs_stat(dir .. "/config.yml") then
        files[1] = dir .. "/config.yml"
      end
    end
    table.insert(files, extra)
    vim.env.LG_CONFIG_FILE = table.concat(files, ",")
  end
  Snacks.lazygit.open()
end

vim.keymap.set("n", "<leader>lg", lazygit_open, { desc = "Lazygit" })
vim.keymap.set("n", "<leader>z", function() Snacks.zen.zoom() end, { desc = "Toggle zoom" })
vim.keymap.set("n", "<leader>fR", function() Snacks.rename.rename_file() end, { desc = "Rename file" })
