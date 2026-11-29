return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
    "olimorris/neotest-rspec",
    "marilari88/neotest-vitest",
  },
  keys = {
    { "<leader>t", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run spec file" },
    { "<leader>s", function() require("neotest").run.run() end, desc = "Run nearest spec" },
    { "<leader>l", function() require("neotest").run.run_last() end, desc = "Run last spec" },
    -- Monorepo-aware: run the package containing the current buffer (nearest package.json),
    -- falling back to cwd. Adapters only claim directories that have their own package.json/Gemfile root.
    {
      "<leader>a",
      function()
        local root = vim.fs.root(0, { "package.json", "Gemfile" }) or vim.fn.getcwd()
        require("neotest").run.run(root)
      end,
      desc = "Run all specs (package root)",
    },
    { "<leader>R", function() require("neotest").output.open({ enter = true }) end, desc = "Spec output" },
    { "<leader>S", function() require("neotest").summary.toggle() end, desc = "Spec summary" },
  },
  config = function()
    require("neotest").setup({
      adapters = { require("neotest-rspec"), require("neotest-vitest") },
    })
  end,
}
