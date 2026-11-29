-- Lean 4 support via lean.nvim. The Lean toolchain and language server come
-- from elan (`lake serve`), so Mason does not install anything here.
--
-- lean.nvim has no `setup()`: it reads `vim.g.lean_config` when it loads. Do
-- not pass `opts` here, or lazy.nvim calls `require("lean").setup()` and fails.
return {
  {
    "Julian/lean.nvim",
    event = { "BufReadPre *.lean", "BufNewFile *.lean" },
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    init = function()
      -- elan only adds ~/.elan/bin to PATH in ~/.zprofile, so nvim started from
      -- a non-login shell cannot spawn `lake serve`. Add it here.
      local elan_bin = vim.fn.expand("~/.elan/bin")
      if vim.fn.isdirectory(elan_bin) == 1 and not vim.env.PATH:find(elan_bin, 1, true) then
        vim.env.PATH = elan_bin .. ":" .. vim.env.PATH
      end

      ---@type lean.Config
      vim.g.lean_config = {
        -- Default <LocalLeader> (\) mappings, e.g. \i toggles the infoview.
        mappings = true,
        infoview = {
          autoopen = true,
        },
      }
    end,
  },
}
