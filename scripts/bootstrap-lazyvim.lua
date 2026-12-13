if vim.v.errmsg ~= "" or vim.fn.exists(":Lazy") ~= 2 then
  vim.cmd("cquit")
end

local success, error_message = pcall(vim.cmd, "Lazy! restore")
if not success then
  vim.api.nvim_err_writeln(error_message)
  vim.cmd("cquit")
end

for name, plugin in pairs(require("lazy.core.config").plugins) do
  if not plugin._.installed then
    vim.api.nvim_err_writeln("Plugin is not installed: " .. name)
    vim.cmd("cquit")
  end
  for _, task in ipairs(plugin._.tasks or {}) do
    if task:has_errors() then
      vim.api.nvim_err_writeln("Plugin bootstrap failed: " .. name)
      vim.cmd("cquit")
    end
  end
end
