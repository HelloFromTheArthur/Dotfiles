local sem2_dir = "/home/arthur/Projects/Sem-2"

local courses = {
  { file = "STA154_Basic_Statistics.md", credits = 3 },
  { file = "BIT153_OOP_CPP.md", credits = 3 },
  { file = "ECO155_Economics.md", credits = 3 },
  { file = "BIT152_Discrete_Structure.md", credits = 3 },
  { file = "BIT151_Microprocessor.md", credits = 3 },
}

local function make_bar(pct, width)
  local filled = math.floor((pct / 100) * width + 0.5)
  filled = math.max(0, math.min(width, filled))
  return string.rep("█", filled) .. string.rep("░", width - filled)
end

local function analyze_lines(lines)
  local units = {}
  local total_h, earned_h = 0.0, 0.0

  for idx, line in ipairs(lines) do
    local state, u_num, hrs = line:match("^##%s*%[([xX%s])%]%s*Unit%s+(%d+):.-%(([%d%.]+)%s*Hours%)")
    if state and u_num and hrs then
      local h = tonumber(hrs)
      local done = (state == "x" or state == "X")
      total_h = total_h + h
      if done then earned_h = earned_h + h end
      table.insert(units, { num = tonumber(u_num), hours = h, done = done, line = idx })
    end
  end

  local pct = total_h > 0 and ((earned_h / total_h) * 100.0) or 0.0
  return { units = units, total_hours = total_h, earned_hours = earned_h, pct = pct }
end

local function update_top_line(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local st = analyze_lines(lines)
  if st.total_hours == 0 then return nil end

  local bar_line = string.format(
    "Progress: [%s] %.1f%% (%.1f / %.1f hrs)",
    make_bar(st.pct, 20),
    st.pct,
    st.earned_hours,
    st.total_hours
  )

  if lines[1] and lines[1]:match("^Progress:") then
    vim.api.nvim_buf_set_lines(bufnr, 0, 1, false, { bar_line })
  else
    vim.api.nvim_buf_set_lines(bufnr, 0, 0, false, { bar_line, "" })
  end
  return st
end

local function sync_main()
  local grand_total, grand_earned = 0.0, 0.0
  local total_cr, earned_cr = 0.0, 0.0
  local rows = {}

  for _, c in ipairs(courses) do
    local p = sem2_dir .. "/" .. c.file
    local st = { total_hours = 45.0, earned_hours = 0.0, pct = 0.0 }
    if vim.fn.filereadable(p) == 1 then
      st = analyze_lines(vim.fn.readfile(p))
    end
    grand_total = grand_total + st.total_hours
    grand_earned = grand_earned + st.earned_hours
    total_cr = total_cr + c.credits
    earned_cr = earned_cr + (c.credits * (st.pct / 100.0))

    table.insert(
      rows,
      string.format(
        "| [%s](./%s) | `[%s]` %.1f%% | %.1f / %.1f hrs | %d Cr |",
        c.file,
        c.file,
        make_bar(st.pct, 12),
        st.pct,
        st.earned_hours,
        st.total_hours,
        c.credits
      )
    )
  end

  local pct = grand_total > 0 and ((grand_earned / grand_total) * 100.0) or 0.0
  local out = {
    string.format(
      "Progress: [%s] %.1f%% (%.1f / %.1f hrs | %.2f / %.2f Cr)",
      make_bar(pct, 20),
      pct,
      grand_earned,
      grand_total,
      earned_cr,
      total_cr
    ),
    "",
    "| Course | Progress | Hours | Credits |",
    "| :--- | :--- | :--- | :--- |",
  }
  for _, r in ipairs(rows) do table.insert(out, r) end

  local main_path = sem2_dir .. "/main.md"
  vim.fn.writefile(out, main_path)

  local main_buf = vim.fn.bufnr(main_path)
  if main_buf ~= -1 and vim.api.nvim_buf_is_loaded(main_buf) then
    vim.api.nvim_buf_set_lines(main_buf, 0, -1, false, out)
    vim.bo[main_buf].modified = false
  end
end

local function toggle_unit()
  local bufnr = vim.api.nvim_get_current_buf()
  local cursor_row = vim.api.nvim_win_get_cursor(0)[1]
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  local unit_row = nil
  for r = cursor_row, 1, -1 do
    if lines[r] and lines[r]:match("^##%s*%[[xX%s]%]%s*Unit%s+%d+:") then
      unit_row = r
      break
    end
  end

  if not unit_row then return end

  local line = lines[unit_row]
  local updated = nil
  if line:match("^##%s*%[%s%]") then
    updated = line:gsub("^(##%s*)%[%s%]", "%1[x]", 1)
  else
    updated = line:gsub("^(##%s*)%[[xX]%]", "%1[ ]", 1)
  end

  vim.api.nvim_buf_set_lines(bufnr, unit_row - 1, unit_row, false, { updated })
  update_top_line(bufnr)
  vim.cmd("silent! write")
  sync_main()
end

local grp = vim.api.nvim_create_augroup("Sem2CleanTracker", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
  group = grp,
  pattern = sem2_dir .. "/*.md",
  callback = function(args)
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.conceallevel = 2
    if args.event == "BufWritePost" and not args.file:match("main%.md$") then
      update_top_line(args.buf)
      sync_main()
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = grp,
  pattern = "markdown",
  callback = function(args)
    if not vim.api.nvim_buf_get_name(args.buf):find(sem2_dir, 1, true) then return end
    vim.keymap.set("n", "<leader>x", toggle_unit, { buffer = args.buf, desc = "Toggle Unit completion & weighted hours" })
    vim.keymap.set("n", "<leader>m", function()
      vim.cmd("edit " .. sem2_dir .. "/main.md")
    end, { buffer = args.buf, desc = "Back to main.md" })
  end,
})

return {}
