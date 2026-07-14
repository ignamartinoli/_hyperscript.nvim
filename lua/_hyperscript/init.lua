local M = {}

function M.setup(opts)
  opts = opts or {}

  vim.treesitter.language.register("hyperscript", { "hyperscript" })

  local ok, parsers = pcall(require, "nvim-treesitter.parsers")
  if not ok then
    vim.notify("[_hyperscript] nvim-treesitter not found", vim.log.levels.WARN)
    return
  end

	---@diagnostic disable-next-line: missing-fields
  parsers.hyperscript = {
    tier = 2,
    install_info = {
      url = "https://github.com/ignamartinoli/tree-sitter-hyperscript",
      revision = opts.revision,
    },
    filetype = "hyperscript",
  }

  local ts = require("nvim-treesitter")
  ts.install("hyperscript")

  vim.api.nvim_create_autocmd("FileType", {
    pattern = "hyperscript",
    callback = function(args)
      pcall(vim.treesitter.start, args.buf, "hyperscript")
    end,
  })

  local ok_lsp, lsp = pcall(require, "_hyperscript.lsp")
  if ok_lsp then
    lsp.setup()
  end
end

return M
