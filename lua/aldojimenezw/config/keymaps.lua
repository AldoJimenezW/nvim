local map = vim.keymap.set

-- Registers
map("n", "x", '"_x', { desc = "Delete char without copying" })
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without copying" })
map({ "n", "x" }, "<leader>c", '"_c', { desc = "Change without copying" })
map("x", "<leader>p", "P", { desc = "Paste over selection, keep register" })
map("n", "dw", 'vb"_d', { desc = "Delete word backwards without copying" })

-- Editing
map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })
map("n", "<leader>o", "o<Esc>^Da", { desc = "Open line below, no comment" })
map("n", "<leader>O", "O<Esc>^Da", { desc = "Open line above, no comment" })

-- Tabs
map("n", "te", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<Tab>", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Windows
map("n", "ss", "<cmd>split<CR>", { desc = "Split below" })
map("n", "sv", "<cmd>vsplit<CR>", { desc = "Split right" })
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window down" })
map("n", "sk", "<C-w>k", { desc = "Window up" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

-- Jumplist: <Tab> is taken by tabs, so <C-m> jumps forward instead.
map("n", "<C-m>", "<C-i>", { desc = "Jump forward" })

-- Buffers
map("n", "<leader>bd", aldojimenezw.editor.close_hidden_buffers, { desc = "Close hidden buffers" })

-- Paths for agents
map("n", "<leader>yf", function()
	aldojimenezw.editor.copy_path()
end, { desc = "Copy relative path with line" })
map("n", "<leader>yp", function()
	aldojimenezw.editor.copy_path(true)
end, { desc = "Copy absolute path with line" })

-- Helpers
map("x", "<leader>cc", function()
	aldojimenezw.editor.copy_code_block()
end, { desc = "Copy selection as code block" })
map("n", "<leader>j", function()
	aldojimenezw.editor.open_package_json()
end, { desc = "Open package.json" })
