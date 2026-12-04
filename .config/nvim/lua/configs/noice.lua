require('noice').setup({
  lsp = {
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
    },
    -- noice replaces vim.lsp.buf.hover with a per-client one, so lemminx notifies on every hover.
    hover = { enabled = false },
    -- signature = { enabled = false}
  },
  presets = {
    lsp_doc_border = true,
  }
})
