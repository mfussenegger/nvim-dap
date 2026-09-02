local server = require('spec.server')
local opts = {
  port = _G.DAP_PORT
}
io.stdout:setvbuf("no")
io.stderr:setvbuf("no")
local debug_adapter = server.spawn(opts)
io.stderr:write("Listening on port=" .. debug_adapter.adapter.port .. "\n")
local original_disconnect = debug_adapter.client.disconnect
local done = false
debug_adapter.client.disconnect = function(self, request)
  original_disconnect(self, request)
  done = true
  os.exit(true)
end
if vim.fn.has("nvim-0.13") == 1 then
  vim.wait(vim._maxint, function()
    return done
  end)
  vim.loop.walk(function (handle)
    if not handle:is_closing() then
      handle:close()
    end
  end)
else
  vim.loop.run()
  vim.loop.walk(vim.loop.close)
  vim.loop.run()
end
