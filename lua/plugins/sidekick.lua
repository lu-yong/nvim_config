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
          enabled = true,
        },
        win = {
          keys = {
            shift_cr = { "<S-cr>", function(self)
              if self:is_running() then
                vim.api.nvim_chan_send(self.job, "\x1b[13;2u")
              end
            end, mode = "t", desc = "csi-u shift+enter" },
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
