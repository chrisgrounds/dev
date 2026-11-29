return {
  {
    "folke/snacks.nvim",
    opts = {
      notifier = {
        width = { min = 40, max = 0.6 },
      },
      styles = {
        -- Wrap long notifications instead of truncating them with "…".
        notification = {
          wo = { wrap = true },
        },
      },
      picker = {
        sources = {
          -- Dotfiles such as .env can also be Git-ignored, so enable both,
          -- while still excluding Rust build artifacts in target/.
          files = { hidden = true, ignored = true, exclude = { "target" } },
          explorer = { hidden = true, ignored = true, exclude = { "target" } },
        },
      },
    },
  },
}
