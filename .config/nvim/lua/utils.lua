local M = {}

-- Open current file/line in GitHub
function M.open_in_github(blame)
  blame = blame or false
  local file_path = vim.fn.expand "%:p"
  local line_num = vim.api.nvim_win_get_cursor(0)[1]

  if file_path == "" then
    print "No file is currently open"
    return
  end

  local file_dir = vim.fn.fnamemodify(file_path, ":h")
  local original_cwd = vim.uv.cwd()
  vim.fn.chdir(file_dir)

  local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
  if not git_root or git_root == "" then
    print "Not a git repository"
    vim.fn.chdir(original_cwd)
    return
  end

  local branch_name = vim.fn.systemlist("git rev-parse --abbrev-ref HEAD")[1]
  local first_remote = branch_name:find "-andg" and "dev" or "origin"
  local second_remote = first_remote == "dev" and "origin" or "dev"

  local origin_url = vim.fn.systemlist("git config --get remote." .. first_remote .. ".url")[1]
  if not origin_url or origin_url == "" then
    origin_url = vim.fn.systemlist("git config --get remote." .. second_remote .. ".url")[1]
  end

  if not origin_url or origin_url == "" then
    print "No remote found"
    vim.fn.chdir(original_cwd)
    return
  end

  local repo_url = origin_url:gsub("git@github.com[^:]*:", "https://github.com/"):gsub("%.git$", "")
  local relative_path = file_path:sub(#git_root + 2)
  local url_page = blame and "/blame/" or "/blob/"
  local github_url = string.format("%s%s%s/%s#L%d", repo_url, url_page, branch_name, relative_path, line_num)

  vim.ui.open(github_url)
  vim.fn.chdir(original_cwd)
  print("Opened GitHub: " .. github_url)
end

-- Generate DnD Session String
function M.generate_dnd_string()
  local template = "----------------Session X: Y----------------"
  local lip = require "LIP"
  local ini_path = vim.fn.expand "~" .. "/Dev/test.ini"

  -- Ensure directory exists for the ini file
  vim.fn.mkdir(vim.fn.fnamemodify(ini_path, ":h"), "p")

  local ini_data = {}
  if vim.uv.fs_stat(ini_path) then
    ini_data = lip.load(ini_path)
  end

  ini_data.SessionInfo = ini_data.SessionInfo or {}
  local filename = vim.fn.expand "%:t:r"
  local number = ini_data.SessionInfo[filename] or 0

  ini_data.SessionInfo[filename] = number + 1
  lip.save(ini_path, ini_data)

  local res = template:gsub("Y", os.date "%Y-%m-%d"):gsub("X", number)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  vim.api.nvim_buf_set_lines(0, row, row, true, { res, "" })
end

--- Warn (never touch git) when lazy-lock.json is uncommitted, unpushed, or older than upstream.
--- `fetch` refreshes origin first; offline or a locked ssh key just compares the last-fetched refs.
function M.lockfile_check(fetch)
  local dir = vim.uv.fs_realpath(vim.fn.stdpath "config")
  if not dir then
    return
  end
  -- BatchMode: a key needing a passphrase fails fast instead of hanging on a hidden prompt.
  local env = { GIT_TERMINAL_PROMPT = "0", GIT_SSH_COMMAND = "ssh -o BatchMode=yes -o ConnectTimeout=5" }
  local function git(args, cb)
    vim.system(vim.list_extend({ "git", "-C", dir }, args), { text = true, env = env, timeout = 15000 }, function(r)
      vim.schedule(function() cb(r) end)
    end)
  end
  local function warn(msg)
    vim.notify("dotfiles: " .. msg, vim.log.levels.WARN, { title = "lazy-lock.json" })
  end
  local function count(r)
    return r.code == 0 and (tonumber(r.stdout) or 0) or 0
  end
  local function compare()
    git({ "status", "--porcelain", "--", "lazy-lock.json" }, function(r)
      if r.code == 0 and r.stdout ~= "" then
        warn "lockfile has uncommitted changes: commit + push it"
      end
    end)
    git({ "rev-list", "--count", "@{u}..HEAD", "--", "lazy-lock.json" }, function(r)
      if count(r) > 0 then
        warn "lockfile commit not pushed yet"
      end
    end)
    git({ "rev-list", "--count", "HEAD..@{u}", "--", "lazy-lock.json" }, function(r)
      if count(r) > 0 then
        warn "newer lockfile upstream: git pull, then :Lazy restore"
      end
    end)
  end
  if fetch then
    git({ "fetch", "-q", "origin" }, compare)
  else
    compare()
  end
end

return M
