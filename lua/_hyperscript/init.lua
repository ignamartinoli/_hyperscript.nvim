local M = {}

local function parser_path()
  -- Find the compiled parser on the runtimepath (plugin's parser/ dir).
  return vim.api.nvim_get_runtime_file("parser/hyperscript.so", false)[1]
end

function M.setup(opts)
  opts = opts or {}

  local so = parser_path()
  if not so then
    vim.notify(
      "[_hyperscript] parser not built — run `make` in the plugin dir "
        .. "(lazy.nvim: `:Lazy build _hyperscript.nvim`)",
      vim.log.levels.WARN
    )
    return
  end

  -- Load the bundled parser as language "hyperscript". Core Neovim, no nvim-treesitter.
  local ok, err = pcall(vim.treesitter.language.add, "hyperscript", { path = so })
  if not ok then
    vim.notify("[_hyperscript] failed to load parser: " .. tostring(err), vim.log.levels.ERROR)
    return
  end

  vim.treesitter.language.register("hyperscript", { "hyperscript" })

  -- Enable highlighting for hyperscript buffers (core doesn't auto-start it).
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "hyperscript",
    callback = function(args)
      pcall(vim.treesitter.start, args.buf, "hyperscript")
    end,
  })

  -- Optional: html LSP custom-data hook, if you kept lsp.lua.
  local ok_lsp, lsp = pcall(require, "_hyperscript.lsp")
  if ok_lsp then
    pcall(lsp.setup)
  end
end

return M
