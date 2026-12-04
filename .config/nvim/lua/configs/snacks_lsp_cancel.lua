-- snacks keys its LSP requests by "client:id", so `#self.requests` is always 0 and R:cancel() never cancels anything
local lsp = require "snacks.picker.source.lsp"

local i = 1
while true do
  local name, R = debug.getupvalue(lsp.request, i)
  if not name then
    vim.notify("snacks_lsp_cancel: request class not found, patch skipped", vim.log.levels.WARN)
    return
  end
  if name == "R" then
    function R:cancel()
      for key, req in pairs(self.requests) do
        self.requests[key] = nil
        local client = not req.done and vim.lsp.get_client_by_id(req.client_id)
        if client then
          client:cancel_request(req.request_id)
        end
      end
    end
    return
  end
  i = i + 1
end
