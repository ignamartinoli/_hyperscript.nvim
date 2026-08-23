local M = {}

local function parser_path()
  -- Find the compiled parser on the runtimepath (plugin's parser/ dir).
  return vim.api.nvim_get_runtime_file("parser/hyperscript.so", false)[1]
end

local function is_hyperscript_attr(bufnr, diagnostic)
  if diagnostic.code ~= "invalid_attr" then
    return false
  end

  if diagnostic.source ~= "html parser" then
    return false
  end

  local range = diagnostic.range
  if not range then
    return false
  end

  local line = vim.api.nvim_buf_get_lines(
    bufnr,
    range.start.line,
    range.start.line + 1,
    false
  )[1]

  if not line then
    return false
  end

  local text = line:sub(
    range.start.character + 1,
    range["end"].character
  )

  return text == "_"
end

local function setup_diagnostic_filter()
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client then
        return
      end

      if client._hyperscript_diagnostics_wrapped then
        return
      end

      local original =
        client.handlers["textDocument/publishDiagnostics"]
        or vim.lsp.handlers["textDocument/publishDiagnostics"]

      client.handlers["textDocument/publishDiagnostics"] = function(err, result, ctx, config)
        if result and result.diagnostics and result.uri then
          local bufnr = vim.uri_to_bufnr(result.uri)

          result.diagnostics = vim.tbl_filter(function(diagnostic)
            return not is_hyperscript_attr(bufnr, diagnostic)
          end, result.diagnostics)
        end

        return original(err, result, ctx, config)
      end

      client._hyperscript_diagnostics_wrapped = true
    end,
  })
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

  setup_diagnostic_filter()

  -- Optional: html LSP custom-data hook, if you kept lsp.lua.
  local ok_lsp, lsp = pcall(require, "_hyperscript.lsp")
  if ok_lsp then
    pcall(lsp.setup)
  end
end

return M
