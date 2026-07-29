return {
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>a", group = "ai(Sidekick)", icon = " ", mode = { "n", "v" } },
      },
    },
  },
  {
    "folke/sidekick.nvim",
    opts = {
      cli = {
        mux = {
          backend = "zellij",
          enabled = true,
        },
        win = {
          keys = {
            buffers       = { "<A-b>", "buffers"   , mode = "nt", desc = "open buffer picker" },
            files         = { "<A-f>", "files"     , mode = "nt", desc = "open file picker" },
          },
          split = {
            width = 0.45,
          },
        },
      },
    },
    keys = {
      { "<tab>", LazyVim.cmp.map({ "ai_nes" }, "<tab>"), mode = { "n", "v" }, expr = true },
    },
  },
}
