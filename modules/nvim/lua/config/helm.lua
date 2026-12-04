-- Helm: `<leader>rh` in a yaml file inside a Helm chart renders it with `helm template` into a split.
-- In templates/ it renders just that template; anywhere else in the chart (e.g. values.yaml) it renders the whole chart.
-- If the chart has per-env `values-*.yaml` next to Chart.yaml, it is passed with -f (you are prompted when there are several).
-- Layered layout (platform-foundations): <root>/charts/<name>, <root>/images/images.yaml, <root>/values/<env>/<region>/{region,<name>}.yaml.
-- There it passes images.yaml + region.yaml + <name>.yaml, prompting for env/region. From a values/<env>/<region>/<name>.yaml
-- buffer the chart, env and region are inferred, so no prompt.
local group = vim.api.nvim_create_augroup("config_helm", { clear = true })

-- nvim has no Helm filetype detection of its own. Inside a chart (a folder with Chart.yaml):
--   templates/*.yaml, *.yml, *.tpl, *.txt -> helm (Go template over yaml), values*.yaml next to Chart.yaml -> yaml.helm-values.
-- A .tpl anywhere else is a plain Go template (nvim would call it smarty).
local function in_chart(path)
  return vim.fs.root(path, "Chart.yaml") ~= nil
end
local function helm_template(path) return in_chart(path) and "helm" or nil end
vim.filetype.add({
  extension = {
    tpl = function(path) return in_chart(path) and "helm" or "gotmpl" end,
  },
  pattern = {
    [".*/templates/.*%.ya?ml"] = { helm_template, { priority = 10 } },
    [".*/templates/.*%.txt"] = { helm_template, { priority = 10 } },
    [".*/values[^/]*%.ya?ml"] = {
      function(path)
        return vim.uv.fs_stat(vim.fs.dirname(path) .. "/Chart.yaml") and "yaml.helm-values" or nil
      end,
      { priority = 10 },
    },
  },
})

local function show(result)
  local out = result.code == 0 and result.stdout or (result.stderr ~= "" and result.stderr or result.stdout)
  vim.cmd("botright vnew")
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(out, "\n", { trimempty = false }))
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = result.code == 0 and "yaml" or "text"
  vim.bo[buf].modifiable = false
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, desc = "Close helm render" })
end

local function exists(path) return vim.uv.fs_stat(path) ~= nil end

-- Layered layout root for a chart dir (<root>/charts/<name>), or nil.
local function layered_root(chart)
  local root = vim.fs.dirname(vim.fs.dirname(chart))
  if vim.fs.basename(vim.fs.dirname(chart)) == "charts"
    and exists(root .. "/images/images.yaml") and exists(root .. "/values") then
    return root
  end
end

-- Layered files for chart `name` in env/region.
local function layered_files(root, name, env_region)
  local dir = root .. "/values/" .. env_region
  local files = { root .. "/images/images.yaml" }
  for _, f in ipairs({ dir .. "/region.yaml", dir .. "/" .. name .. ".yaml" }) do
    if exists(f) then table.insert(files, f) end
  end
  return files
end

local function helm_cmd(name, chart, files, show_only)
  local cmd = { "helm", "template", name, chart }
  if show_only then vim.list_extend(cmd, { "--show-only", show_only }) end
  for _, f in ipairs(files) do vim.list_extend(cmd, { "-f", f }) end
  return cmd
end

local function run(cmd)
  show(vim.system(cmd, { text = true }):wait())
end

local function select_one(items, prompt, on_choice, format_item)
  if #items == 1 then return on_choice(items[1]) end
  vim.ui.select(items, { prompt = prompt, format_item = format_item }, function(choice)
    if choice then on_choice(choice) end
  end)
end

local function render()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.fn.executable("helm") == 0 then
    vim.notify("helm is not installed", vim.log.levels.ERROR)
    return
  end

  -- Case 1: a values file in a layered tree (<root>/values/<env>/<region>/<name>.yaml) -> infer everything.
  local vroot, env_region, vname = file:match("^(.*)/values/([^/]+/[^/]+)/([^/]+)%.ya?ml$")
  if vroot and vname ~= "region" and exists(vroot .. "/charts/" .. vname .. "/Chart.yaml") then
    local chart = vroot .. "/charts/" .. vname
    return run(helm_cmd(vname, chart, layered_files(vroot, vname, env_region)))
  end

  local chart_file = vim.fs.find("Chart.yaml", { upward = true, path = vim.fs.dirname(file) })[1]
  if not chart_file then
    vim.notify("Not inside a Helm chart (no Chart.yaml found)", vim.log.levels.WARN)
    return
  end
  local chart = vim.fs.dirname(chart_file)
  local rel = file:sub(#chart + 2)
  local show_only = rel:match("^templates/") and rel or nil

  -- Case 2: inside a chart of a layered tree -> prompt for env/region.
  local root = layered_root(chart)
  if root then
    local name = vim.fs.basename(chart)
    local choices = {}
    for _, f in ipairs(vim.fn.glob(root .. "/values/*/*/" .. name .. ".yaml", false, true)) do
      table.insert(choices, f:match("/values/([^/]+/[^/]+)/[^/]+$"))
    end
    if #choices == 0 then
      vim.notify("No values/<env>/<region>/" .. name .. ".yaml found under " .. root, vim.log.levels.WARN)
      return
    end
    return select_one(choices, "Env/region:", function(er)
      run(helm_cmd(name, chart, layered_files(root, name, er), show_only))
    end)
  end

  -- Case 3: standalone chart; optional values-*.yaml beside Chart.yaml.
  local values = vim.fn.glob(chart .. "/values-*.yaml", false, true)
  if #values == 0 then
    return run(helm_cmd("release", chart, {}, show_only))
  end
  select_one(values, "Helm values file:", function(v)
    run(helm_cmd("release", chart, { v }, show_only))
  end, vim.fs.basename)
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "yaml", "helm", "yaml.helm-values" },
  desc = "Helm render keymap",
  callback = function(args)
    vim.keymap.set("n", "<leader>rh", render, { buffer = args.buf, desc = "Helm template render" })
  end,
})
