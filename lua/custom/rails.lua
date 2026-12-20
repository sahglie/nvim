local M = {}

local function edit(file)
  vim.cmd.edit(vim.fn.fnameescape(file))
end

local function current_action()
  local lnum = vim.fn.search([[^\s*def\s\+\w\+]], "bcnW")
  return lnum > 0 and vim.fn.getline(lnum):match("def%s+([%w_]+)") or nil
end

local function open_view(root, controller)
  local action = current_action()
  if not action then
    return vim.notify("Put the cursor inside an action")
  end

  local pattern = ("%s/app/views/%s/%s.*"):format(root, controller, action)
  local views = vim.fn.glob(pattern, false, true)

  if #views == 0 then
    vim.notify("No view for " .. action)
  elseif #views == 1 then
    edit(views[1])
  else
    vim.ui.select(views, { prompt = "View" }, function(view)
      if view then
        edit(view)
      end
    end)
  end
end

local function open_action(root, dir, filename)
  local controller = ("%s/app/controllers/%s_controller.rb"):format(root, dir)
  if vim.fn.filereadable(controller) == 0 then
    return vim.notify("No controller at " .. controller)
  end

  edit(controller)
  vim.fn.cursor(1, 1)
  vim.fn.search([[^\s*def\s\+]] .. filename:match("^[^.]+") .. [[\>]], "cW")
end

function M.toggle_view_action()
  local path = vim.fn.expand("%:p")

  local root, controller = path:match("^(.-)/app/controllers/(.+)_controller%.rb$")
  if root then
    return open_view(root, controller)
  end

  local view_root, dir, filename = path:match("^(.-)/app/views/(.+)/([^/]+)$")
  if view_root then
    return open_action(view_root, dir, filename)
  end

  vim.notify("Not a Rails controller or view")
end

return M
