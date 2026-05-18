local M = {}

function M.setup()
  vim.api.nvim_create_user_command("Skel", function()
    require("mepasta.tools.skeleton").insert()
  end, {})
end

return M
