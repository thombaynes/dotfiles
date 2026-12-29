-- Databases in nvim: browse tables and run queries, on the databases of the project you are in.
-- lua/config/databases.lua works out which those are. dadbod runs each database's own CLI (psql, sqlite3, redis-cli).
local function db(name, ...)
  local args = { ... }
  return function() require("config.databases")[name](unpack(args)) end
end

return {
  "kristijanhusak/vim-dadbod-ui",
  dependencies = {
    "tpope/vim-dadbod",
    -- Table and column names in blink.cmp (see blink.lua)
    "kristijanhusak/vim-dadbod-completion",
  },
  cmd = { "DB", "DBUI", "DBUIToggle", "DBUIAddConnection" },
  keys = {
    { "<leader>Dd", db("toggle"), desc = "Database for this project / back to code" },
    { "<leader>Dp", db("pick"), desc = "Pick a database" },
    { "<leader>Dr", db("run_paragraph"), desc = "Run SQL under the cursor" },
    { "<leader>Dr", db("run_selection"), mode = "x", desc = "Run selected SQL" },
    { "<leader>Da", db("run_buffer"), desc = "Run all SQL in the file" },
    { "<leader>Dw", db("plug", "DBUI_SaveQuery"), desc = "Save the query for this database" },
    { "<leader>De", db("plug", "DBUI_EditBindParameters"), desc = "Edit query parameters" },
  },
  init = function()
    vim.g.db_ui_use_nerd_fonts = 1
    -- Queries only run when asked, never just because the file was saved
    vim.g.db_ui_execute_on_save = 0
    -- Picking List, Columns, Indexes... under a table shows the result straight away
    vim.g.db_ui_auto_execute_table_helpers = 1
    -- Its query keys clash with neotest's <leader>S. The ones above replace them
    vim.g.db_ui_disable_mappings_sql = 1
    vim.g.db_ui_disable_mappings_javascript = 1
    -- nvim's own SQL mappings make <C-c> in insert mode wait for another key
    vim.g.omni_sql_no_default_maps = 1
  end,
  config = function() require("config.databases").find_psql() end,
}
