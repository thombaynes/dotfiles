-- Finds the databases of the project you are in, for the database tab and picker (keys and plugins: plugins/dadbod.lua).
--
-- Sources, from the current file's git repo:
--   Rails   config/database.yml, evaluated with a small Ruby script (ERB and .env files included, Rails is not booted)
--   Node    .env files (NestJS has no config file of its own): any database URL, or DB_HOST / DB_NAME style parts
--   Local   every other database on the local Postgres server
-- Only development and test are read. Production is left out on purpose.
--
-- Everything that spawns a process is async, so the editor never waits.
local M = {}

local ENVS = { "development", "test" }
-- Later files win. Rails (dotenv) and Vite style names, plus the `.development.env` style in the NestJS docs
local ENV_FILES = {
  development = { ".env", ".env.dev", ".env.development", ".development.env", ".env.local", ".env.development.local" },
  test = { ".env", ".env.test", ".test.env", ".env.test.local" },
}
local SPEC_PATTERNS = { "_spec%.rb$", "_test%.rb$", "%.spec%.[jt]sx?$", "%.test%.[jt]sx?$", "%.e2e%-spec%.[jt]s$" }

-- URL scheme or Rails adapter -> dadbod scheme
local SCHEMES = {
  postgres = "postgresql", postgresql = "postgresql", postgis = "postgresql",
  mysql = "mysql", mysql2 = "mysql", trilogy = "mysql", mariadb = "mysql",
  sqlite = "sqlite", sqlite3 = "sqlite", file = "sqlite",
  mongodb = "mongodb", ["mongodb+srv"] = "mongodb+srv",
  redis = "redis", rediss = "rediss",
}
local SQL = { postgresql = true, mysql = true, sqlite = true }

-- Prints the databases of one environment (RAILS_ENV) as JSON. Works on the Ruby 2.6 that macOS ships.
-- Missing ENV values and credentials become blank, so an unrelated production entry can't break development.
local RAILS_SCRIPT = [==[
require "yaml"; require "erb"; require "json"; require "pathname"
class Blank
  def method_missing(*) self end
  def respond_to_missing?(*) false end
  def [](*) self end
  def to_s; "" end
end
class EnvName < String
  def method_missing(name, *) name.to_s == self + "?" end
  def respond_to_missing?(*) true end
end
module Rails
  def self.env; EnvName.new(ENV["RAILS_ENV"]) end
  def self.root; Pathname.new(Dir.pwd) end
  def self.application; Blank.new end
end
def ENV.fetch(key, *default)
  return self[key] if key?(key)
  block_given? ? yield(key) : default.empty? ? "" : default[0]
end
yaml = ERB.new(File.read("config/database.yml")).result
config = (YAML.safe_load(yaml, permitted_classes: [Symbol], aliases: true) || {})[ENV["RAILS_ENV"]] || {}
config = { "primary" => config } unless config.any? && config.values.all? { |v| v.is_a?(Hash) }
puts JSON.generate(config.map { |name, c|
  url = ENV[name == "primary" ? "DATABASE_URL" : "#{name.upcase}_DATABASE_URL"]
  c.merge("name" => name).merge(url.to_s.empty? ? {} : { "url" => url })
})
]==]

local function exists(path) return vim.uv.fs_stat(path) ~= nil end

local function encode(s)
  return (tostring(s):gsub("[^%w%-%._~]", function(c) return ("%%%02X"):format(c:byte()) end))
end

local function present(v) return v ~= nil and v ~= vim.NIL and v ~= "" end

local function build_url(c)
  local host, query = present(c.host) and c.host or "", ""
  -- A socket folder is not a valid host in a URL, so it goes in the query
  if host:sub(1, 1) == "/" then host, query = "", "?host=" .. encode(host) end
  local auth = ""
  if present(c.user) then
    auth = encode(c.user) .. (present(c.password) and ":" .. encode(c.password) or "") .. "@"
  elseif present(c.password) then
    auth = ":" .. encode(c.password) .. "@"
  end
  if host == "" and (auth ~= "" or present(c.port)) and query == "" then host = "localhost" end
  local port = present(c.port) and host ~= "" and ":" .. c.port or ""
  return ("%s://%s%s%s/%s%s"):format(c.scheme, auth, host, port, encode(c.database or ""), query)
end

-- Relative SQLite paths: Rails counts from the project, Prisma from its prisma/ folder
local function sqlite_url(path, dir)
  path = path:gsub("^//", ""):gsub("%?.*$", "")
  if path:sub(1, 1) ~= "/" then
    path = path:gsub("^%./", "")
    local prisma = dir .. "/prisma/" .. path
    path = exists(prisma) and prisma or dir .. "/" .. path
  end
  return "sqlite:" .. path, not exists(path)
end

-- Returns a URL dadbod can use, and whether it is a SQLite file that doesn't exist yet. nil if it's not a database URL.
local function normalise(url, dir)
  local scheme, rest = url:match("^([%a][%w+]*):(.+)$")
  scheme = scheme and SCHEMES[scheme:lower()]
  if not scheme then return nil end
  if scheme == "sqlite" then
    if rest:find(":memory:", 1, true) then return nil end
    return sqlite_url(rest, dir)
  end
  if rest:sub(1, 2) ~= "//" then return nil end
  if scheme == "postgresql" then
    -- psql refuses parameters it doesn't know, such as Prisma's ?schema=public or Rails' ?pool=5
    local base, query = rest:match("^([^?]*)%?(.*)$")
    if base then
      local keep = vim.tbl_filter(function(p)
        local key = p:match("^[^=]*")
        return key:match("^ssl") or vim.tbl_contains({ "host", "port", "user", "password", "options", "connect_timeout" }, key)
      end, vim.split(query, "&"))
      rest = base .. (#keep > 0 and "?" .. table.concat(keep, "&") or "")
    end
  end
  return scheme .. ":" .. rest, false
end

local function read_env_file(path, env)
  local file = io.open(path)
  if not file then return end
  for line in file:lines() do
    local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
    if not key then key, value = line:match("^%s*export%s+([%w_]+)%s*=%s*(.-)%s*$") end
    if key then
      local single = value:match("^'([^']*)'")
      value = single or value:match('^"([^"]*)"') or value:gsub("%s+#.*$", "")
      if not single then
        value = value:gsub("%${([%w_]+)}", function(name) return env[name] or vim.env[name] or "" end)
      end
      env[key] = value
    end
  end
  file:close()
end

-- The .env values for a folder. Parent folders up to the repo root count too, as in an Nx monorepo.
local function load_env(root, dir, name)
  local dirs = { dir }
  while dirs[1] ~= root and vim.startswith(dirs[1], root .. "/") do
    table.insert(dirs, 1, vim.fs.dirname(dirs[1]))
  end
  local env = {}
  for _, d in ipairs(dirs) do
    for _, file in ipairs(ENV_FILES[name]) do read_env_file(d .. "/" .. file, env) end
  end
  return env
end

-- Databases described by .env values: { label, url }
local function from_env(env)
  local found = {}
  local function first(prefix, names)
    for _, n in ipairs(names) do
      if present(env[prefix .. n]) then return env[prefix .. n] end
    end
  end
  for key, value in vim.spairs(env) do
    if value:match("^[%a][%w+]*:") then
      table.insert(found, { label = key:lower():gsub("_?ur[il]$", ""):gsub("^database$", ""), url = value })
    end
    for _, suffix in ipairs({ "NAME", "DATABASE", "DB" }) do
      local prefix = key:match("^(.+)" .. suffix .. "$")
      if prefix and value ~= "" and (prefix:match("DB_$") or prefix:match("DATABASE_$") or prefix:match("SQL_$")
        or prefix:match("POSTGRES_$") or prefix:match("TYPEORM_$") or prefix == "PG") then
        local port = first(prefix, { "PORT" })
        local kind = first(prefix, { "TYPE", "DIALECT", "CONNECTION", "CLIENT", "DRIVER" })
        local scheme = SCHEMES[(kind or ""):lower()] or ((prefix:match("MYSQL") or port == "3306") and "mysql") or "postgresql"
        table.insert(found, {
          label = prefix:lower():gsub("_$", ""):gsub("^db$", ""):gsub("^database$", ""),
          url = scheme == "sqlite" and "sqlite:" .. value or build_url({
            scheme = scheme, database = value, port = port,
            host = first(prefix, { "HOST", "HOSTNAME" }) or "localhost",
            user = first(prefix, { "USER", "USERNAME" }),
            password = first(prefix, { "PASSWORD", "PASS" }),
          }),
        })
        break
      end
    end
  end
  if present(env.REDIS_HOST) then
    table.insert(found, { label = "redis", url = build_url({
      scheme = "redis", host = env.REDIS_HOST, port = env.REDIS_PORT, password = env.REDIS_PASSWORD, database = env.REDIS_DB,
    }) })
  end
  return found
end

-- The git repo and folder that decide which databases to show. The database tab keeps the context it was opened from.
function M.context()
  if vim.t.databases then return vim.t.databases end
  local file = vim.api.nvim_buf_get_name(0)
  local dir = vim.bo.buftype == "" and file ~= "" and vim.fs.dirname(vim.fs.normalize(file)) or vim.fn.getcwd()
  if not exists(dir) then dir = vim.fn.getcwd() end
  dir = vim.uv.fs_realpath(dir) or dir
  local spec = vim.iter(SPEC_PATTERNS):any(function(p) return file:match(p) end)
  return { root = vim.fs.root(dir, ".git") or dir, dir = dir, env = spec and "test" or "development" }
end

-- Calls `done(databases, errors)`. Each database: { name, url, env, dir, source, missing }, nearest project first.
function M.find(ctx, done)
  local pending, finished = 1, false
  local projects, rails, local_dbs, errors = {}, {}, {}, {}

  local function collect()
    local list, names, urls = {}, {}, {}
    local function add(db)
      if not db.url or urls[db.url] then return end
      urls[db.url] = true
      local name, parent, n = db.name, vim.fs.basename(vim.fs.dirname(db.dir or "")), 2
      if names[name] and parent ~= "" then name = parent .. "-" .. name end
      local base = name
      while names[name] do name, n = base .. "-" .. n, n + 1 end
      names[name], db.name = true, name
      table.insert(list, db)
    end

    -- The project holding the current file first (the deepest, in a monorepo), then the rest by path
    local dirs = vim.tbl_keys(projects)
    local function depth(dir) return (ctx.dir == dir or vim.startswith(ctx.dir, dir .. "/")) and #dir or 0 end
    table.sort(dirs, function(a, b)
      if depth(a) ~= depth(b) then return depth(a) > depth(b) end
      return a < b
    end)

    for _, dir in ipairs(dirs) do
      local files = projects[dir]
      for _, env in ipairs(ENVS) do
        local found = {}
        local function push(label, url, source)
          local clean, missing = normalise(url, dir)
          if not clean then return end
          local name = table.concat({ vim.fs.basename(dir), env, label ~= "" and label or nil }, "-")
          table.insert(found, { name = name, url = clean, missing = missing, env = env, dir = dir, source = source })
        end
        for _, c in ipairs((rails[dir] or {})[env] or {}) do
          local scheme = SCHEMES[c.adapter or ""]
          local url = present(c.url) and c.url
          if not url and scheme and present(c.database) then
            url = scheme == "sqlite" and "sqlite:" .. c.database or build_url({
              scheme = scheme, database = c.database, port = c.port, user = c.username, password = c.password,
              host = present(c.host) and c.host or c.socket,
            })
          end
          if url then push(c.name == "primary" and "" or c.name, url, "config/database.yml") end
        end
        -- A test entry needs a test file of its own, or it would only repeat development
        local own = vim.iter(ENV_FILES[env]):any(function(f) return files[f] and (env ~= "test" or f ~= ".env") end)
        if own then
          for _, e in ipairs(from_env(load_env(ctx.root, dir, env))) do
            -- In a Rails app database.yml has the SQL databases, so only take the others from .env
            local scheme = SCHEMES[(e.url:match("^[^:]+") or ""):lower()]
            if not (files["database.yml"] and SQL[scheme]) then push(e.label, e.url, ".env") end
          end
        end
        -- SQL first, so opening a project never lands on its Redis
        for _, sql in ipairs({ true, false }) do
          for _, db in ipairs(found) do
            if (SQL[db.url:match("^[^:]+")] or false) == sql then add(db) end
          end
        end
      end
    end

    -- Leave out local databases the project already lists under another form of URL
    local listed = {}
    for _, db in ipairs(list) do
      local authority, path = db.url:match("^postgresql://([^/]*)/([^?]*)")
      local host = authority and authority:gsub("^.*@", ""):gsub(":5432$", "")
      if host == "" or host == "localhost" or host == "127.0.0.1" then listed[path] = true end
    end
    for _, name in ipairs(local_dbs) do
      if not listed[encode(name)] then
        add({ name = "local-" .. name, url = "postgresql:///" .. encode(name), source = "local server" })
      end
    end
    done(list, errors)
  end

  local function finish()
    pending = pending - 1
    if pending == 0 and not finished then
      finished = true
      vim.schedule(collect)
    end
  end

  local function spawn(cmd, opts, on_exit)
    pending = pending + 1
    opts = vim.tbl_extend("force", { text = true, timeout = 10000 }, opts)
    local ok = pcall(vim.system, cmd, opts, vim.schedule_wrap(function(result)
      on_exit(result)
      finish()
    end))
    if not ok then
      on_exit({ code = 127, stdout = "", stderr = cmd[1] .. " could not be started" })
      finish()
    end
  end

  local function read_rails(dir, env)
    local vars = load_env(ctx.root, dir, env)
    vars.RAILS_ENV = env
    local function run(ruby, retry)
      spawn({ ruby, "-e", RAILS_SCRIPT }, { cwd = dir, env = vars }, function(result)
        local ok, decoded = pcall(vim.json.decode, result.stdout or "")
        if result.code == 0 and ok then
          rails[dir] = rails[dir] or {}
          rails[dir][env] = decoded
        elseif retry then
          -- The project's Ruby may not be installed. macOS has one that is good enough
          run("/usr/bin/ruby", false)
        else
          local reason = vim.split(vim.trim(result.stderr or ""), "\n")[1]
          table.insert(errors, ("%s/config/database.yml (%s): %s"):format(vim.fs.basename(dir), env, reason))
        end
      end)
    end
    run("ruby", exists("/usr/bin/ruby"))
  end

  local function scan(root, depth)
    local cmd = { "rg", "--files", "--hidden", "--no-ignore", "--no-messages", "-g", "**/config/database.yml", "-g", ".env*", "-g", ".*.env" }
    for _, skip in ipairs({ "node_modules", ".git", ".claude", "vendor", "dist", "build", "tmp", "log", "coverage" }) do
      vim.list_extend(cmd, { "-g", "!**/" .. skip .. "/**" })
    end
    if depth then vim.list_extend(cmd, { "--max-depth", tostring(depth) }) end
    spawn(cmd, { cwd = root }, function(result)
      local wanted = {}
      for _, env in ipairs(ENVS) do
        for _, f in ipairs(ENV_FILES[env]) do wanted[f] = true end
      end
      for path in vim.gsplit(result.stdout or "", "\n", { trimempty = true }) do
        local file = vim.fs.basename(path)
        local dir = vim.fs.dirname(root .. "/" .. path)
        if file == "database.yml" then dir = vim.fs.dirname(dir) end
        if file == "database.yml" or wanted[file] then
          projects[dir] = projects[dir] or {}
          projects[dir][file] = true
        end
      end
      for dir, files in pairs(projects) do
        if files["database.yml"] then
          for _, env in ipairs(ENVS) do read_rails(dir, env) end
        end
      end
    end)
  end

  -- Outside a git repo only look nearby, and never crawl the home folder
  if exists(ctx.root .. "/.git") then
    scan(ctx.root)
  elseif ctx.root ~= vim.uv.os_homedir() and ctx.root ~= "/" then
    scan(ctx.root, 3)
  end
  if vim.fn.executable("psql") == 1 then
    spawn({ "psql", "-w", "-X", "-qtA", "-d", "postgres", "-c",
      "select datname from pg_database where not datistemplate and datname <> 'postgres' order by 1" },
      { env = { PGCONNECT_TIMEOUT = "2" } },
      function(result)
        if result.code == 0 then local_dbs = vim.split(result.stdout, "\n", { trimempty = true }) end
      end)
  end
  finish()
end

-- The database for where you are: the nearest project's test one from a spec file, else its development one.
-- nil when it's not clear which project is meant.
function M.default(ctx, list)
  local dirs, near = {}, nil
  for _, db in ipairs(list) do
    if db.dir then
      dirs[db.dir] = true
      if not near and (ctx.dir == db.dir or vim.startswith(ctx.dir, db.dir .. "/")) then near = db.dir end
    end
  end
  near = near or (vim.tbl_count(dirs) == 1 and next(dirs)) or nil
  local fallback
  for _, db in ipairs(list) do
    if near and db.dir == near then
      if db.env == ctx.env then return db end
      fallback = fallback or db
    end
  end
  return fallback
end

-- Never shows the password
local function describe(db)
  if db.missing then return "not created yet" end
  return (db.url:gsub("//[^/@]*@", "//"):gsub("%?.*$", ""):gsub("^sqlite:.*/", "sqlite:"))
end

local function report(errors)
  if #errors > 0 then vim.notify("Could not read " .. table.concat(errors, "\n"), vim.log.levels.WARN) end
end

local function pick(ctx, list, prompt, on_choice)
  if #list == 0 then
    vim.notify("No databases found for " .. vim.fs.basename(ctx.root), vim.log.levels.WARN)
    return
  end
  local width, by_name, lines = 0, {}, {}
  for _, db in ipairs(list) do width = math.max(width, #db.name) end
  for _, db in ipairs(list) do
    by_name[db.name] = db
    -- The part before the tab is hidden and says which one was picked
    table.insert(lines, ("%s\t%-" .. width .. "s  %s  (%s)"):format(db.name, db.name, describe(db), db.source))
  end
  require("fzf-lua").fzf_exec(lines, {
    prompt = prompt,
    winopts = { height = 0.5, width = 0.8, title = " Databases: " .. vim.fs.basename(ctx.root) .. " " },
    fzf_opts = { ["--delimiter"] = "\t", ["--with-nth"] = "2..", ["--tiebreak"] = "index", ["--no-multi"] = true },
    actions = {
      ["default"] = function(selected)
        if selected and selected[1] then on_choice(by_name[selected[1]:match("^[^\t]+")]) end
      end,
    },
  })
end

local function usable(db)
  if db.missing then
    vim.notify(db.name .. " has not been created yet: " .. db.url:gsub("^sqlite:", ""), vim.log.levels.WARN)
  end
  return not db.missing
end

-- Show the database tab with `db` open and an empty query ready. The tree lists every database in the context.
local function open(ctx, list, db)
  if not usable(db) then return end
  vim.g.dbs = vim.iter(list):filter(function(d) return not d.missing end)
    :map(function(d) return { name = d.name, url = d.url } end):totable()
  local tab = M.tab()
  if tab then vim.api.nvim_set_current_tabpage(tab) end
  vim.fn["databases#open"](db.name)
  local default = M.default(ctx, list)
  vim.t.databases = vim.tbl_extend("force", ctx, { default = default and default.name })
end

function M.tab()
  return vim.iter(vim.api.nvim_list_tabpages()):find(function(t)
    return pcall(vim.api.nvim_tabpage_get_var, t, "databases")
  end)
end

-- Browse every database in the context
function M.pick()
  local ctx = M.context()
  M.find(ctx, function(list, errors)
    report(errors)
    pick(ctx, list, "Open> ", function(db) open(ctx, list, db) end)
  end)
end

-- Go to the database for where you are, or back to the code from the database tab. Coming back from the same project
-- leaves the tab as it was, even if another database was picked in it.
function M.toggle()
  if vim.t.databases then
    local last = vim.fn.tabpagenr("#")
    if last > 0 then vim.cmd.tabnext(last) else vim.cmd.tabprevious() end
    return
  end
  local ctx = M.context()
  M.find(ctx, function(list, errors)
    report(errors)
    local db = M.default(ctx, list)
    local tab = M.tab()
    local shown = tab and vim.api.nvim_tabpage_get_var(tab, "databases")
    if shown and shown.root == ctx.root and shown.default == (db and db.name) then
      return vim.api.nvim_set_current_tabpage(tab)
    end
    if db then return open(ctx, list, db) end
    pick(ctx, list, "Open> ", function(choice) open(ctx, list, choice) end)
  end)
end

-- Run lines of the buffer as SQL. A buffer not opened from the database tab asks which database once, then remembers.
local function run(first, last)
  local buf = vim.api.nvim_get_current_buf()
  local function execute()
    if vim.b[buf].dbui_db_key_name then
      -- Through dadbod-ui, which also prompts for :name style parameters
      vim.api.nvim_win_set_cursor(0, { first, 0 })
      vim.cmd.normal({ "V" .. last .. "G" .. vim.keycode("<Plug>(DBUI_ExecuteQuery)") })
    else
      vim.cmd(("%d,%dDB"):format(first, last))
    end
  end
  if vim.b[buf].db then return execute() end
  local ctx = M.context()
  M.find(ctx, function(list, errors)
    report(errors)
    list = vim.tbl_filter(function(d) return SQL[d.url:match("^[^:]+")] end, list)
    pick(ctx, list, "Run on> ", function(db)
      if not usable(db) or vim.api.nvim_get_current_buf() ~= buf then return end
      vim.b[buf].db, vim.b[buf].database = db.url, db.name
      execute()
    end)
  end)
end

function M.run_paragraph()
  local line = vim.fn.line(".")
  if vim.fn.getline(line):match("^%s*$") then return vim.notify("No SQL under the cursor", vim.log.levels.WARN) end
  local first, last, count = line, line, vim.fn.line("$")
  while first > 1 and not vim.fn.getline(first - 1):match("^%s*$") do first = first - 1 end
  while last < count and not vim.fn.getline(last + 1):match("^%s*$") do last = last + 1 end
  run(first, last)
end

function M.run_selection()
  local first, last = vim.fn.line("v"), vim.fn.line(".")
  vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
  run(math.min(first, last), math.max(first, last))
end

function M.run_buffer() run(1, vim.fn.line("$")) end

-- dadbod-ui only maps these in its own query buffers, so check first: typed as plain keys they would edit the text
function M.plug(name)
  local plug = "<Plug>(" .. name .. ")"
  if vim.fn.maparg(plug, "n") == "" then
    return vim.notify("Only works in a query opened from the database tab", vim.log.levels.WARN)
  end
  vim.cmd.normal({ vim.keycode(plug) })
end

-- Name of the database this buffer runs against, for the statusline
function M.label()
  local key = vim.b.dbui_db_key_name
  local name = key and key:gsub("_g:dbs$", "") or vim.b.database
  return name and "󰆼 " .. name or ""
end

-- Homebrew and MacPorts keep a versioned Postgres off the PATH, so add the newest one
function M.find_psql()
  if vim.fn.executable("psql") == 1 then return end
  local newest, dir = -1, nil
  for _, pattern in ipairs({ "/opt/homebrew/opt/postgresql@*", "/usr/local/opt/postgresql@*", "/opt/local/lib/postgresql*" }) do
    for _, path in ipairs(vim.fn.glob(pattern, true, true)) do
      local version = tonumber(path:match("(%d+)$")) or 0
      if version > newest and vim.fn.executable(path .. "/bin/psql") == 1 then newest, dir = version, path .. "/bin" end
    end
  end
  if dir then vim.env.PATH = vim.env.PATH .. ":" .. dir end
end

return M
