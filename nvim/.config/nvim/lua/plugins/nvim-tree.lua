---@type LazySpec
---File explorer sidebar
---Browse and manage project files with git integration

return {
  "nvim-tree/nvim-tree.lua",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<leader>e",  "<cmd>NvimTreeToggle<cr>",   desc = "Toggle file tree" },
    { "<leader>ef", "<cmd>NvimTreeFindFile<cr>", desc = "Find current file in tree" },
  },
  opts = {
    view = {
      width = 35,
      side = "left",
    },
    renderer = {
      group_empty = true,
      icons = {
        show = {
          file = true,
          folder = true,
          folder_arrow = true,
          git = true,
        },
      },
    },
    filters = {
      dotfiles = false,
    },
    git = {
      enable = true,
      ignore = false,
    },
    actions = {
      open_file = {
        quit_on_open = false,
      },
    },
  },
}