-- A table, not a function: NvChad's :TSInstallAll only reads ensure_installed from a table spec.
return {
  ensure_installed = {
    -- defaults
    "vim",
    "lua",
    "vimdoc",
    "luadoc",

    -- web dev
    "html",
    "css",
    "javascript",
    "typescript",
    "tsx",
    "json",
    "rst",
    -- "vue", "svelte",

    -- low level
    "xml",
    "c",
    "python",
    "cpp",
    "bash",
    "markdown",
    "sql",
  },
}
