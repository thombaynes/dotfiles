-- Images: opening a PNG/JPG/etc. (`nvim x.png`, `:e`, neo-tree, fzf) hands it to macOS `open` (Preview)
-- instead of loading the bytes into a buffer, then returns to the previous buffer (or a scratch one at startup).
local group = vim.api.nvim_create_augroup("config_images", { clear = true })

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = group,
  pattern = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.bmp", "*.ico", "*.tiff", "*.pdf" },
  desc = "Open images in Preview",
  callback = function(args)
    vim.system({ "open", vim.fn.fnamemodify(args.file, ":p") })
    vim.bo[args.buf].buftype = "nofile"
    vim.bo[args.buf].bufhidden = "wipe"
    vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, { "Opened in Preview: " .. args.file })
    vim.bo[args.buf].modifiable = false
  end,
})
