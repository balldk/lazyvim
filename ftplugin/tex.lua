vim.wo.conceallevel = 0

-- F5 = compile
vim.keymap.set("n", "<F5>", function()
  vim.cmd("VimtexCompile")
end, { buffer = true, desc = "Compile LaTeX" })

-- F4 = toggle PDF view (forward sync) with VimTeX viewer
vim.keymap.set("n", "<F4>", function()
  vim.cmd("VimtexView")
end, { buffer = true, desc = "View PDF / Forward Sync" })

-- F3 = toggle conceallevel (0 <-> 2)
vim.keymap.set("n", "<F3>", function()
  local current = vim.wo.conceallevel
  vim.wo.conceallevel = (current == 2) and 0 or 2
  print("conceallevel = " .. vim.wo.conceallevel)
end, { buffer = true, desc = "Toggle conceal level" })
