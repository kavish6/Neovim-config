return {
	{
		"tpope/vim-fugitive",
		lazy = false,
		keys = {
			{ "<leader>gg", "<cmd>G<CR>", desc = "Git status" },
			{ "<leader>gb", "<cmd>Git blame<CR>", desc = "Git blame" },
			{ "<leader>gd", "<cmd>Gdiffsplit<CR>", desc = "Git diff split" },
			{ "<leader>gp", "<cmd>Git push<CR>", desc = "Git push" },
			{ "<leader>gP", "<cmd>Git pull<CR>", desc = "Git pull" },
			{ "<leader>gc", "<cmd>Git commit<CR>", desc = "Git commit" },
			{ "<leader>gs", "<cmd>Gwrite<CR>", desc = "Stage file" },
			{ "<leader>gu", "<cmd>Gread<CR>", desc = "Checkout file" },
			{ "<leader>go", "<cmd>GBrowse<CR>", desc = "Open in browser" },
			{ "<leader>gm", "<cmd>Gdiffsplit main:%<CR>", desc = "Diff against main" },
		},
	},
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
			signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
			numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
			linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
			word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
			watch_gitdir = {
				follow_files = true,
			},
			attach_to_untracked = true,
			current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
				delay = 1000,
				ignore_whitespace = false,
			},
			current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
			sign_priority = 6,
			update_debounce = 100,
			status_formatter = nil, -- Use default
			max_file_length = 40000,
			preview_config = {
				border = "rounded",
				style = "minimal",
				relative = "cursor",
				row = 0,
				col = 1,
			},
		},
		keys = {
			-- Navigation
			{ "]h", "<cmd>Gitsigns next_hunk<cr>", desc = "Next hunk" },
			{ "[h", "<cmd>Gitsigns prev_hunk<cr>", desc = "Previous hunk" },

			-- Actions
			{ "<leader>gs", "<cmd>Gitsigns stage_hunk<cr>", desc = "Stage hunk", mode = { "n", "v" } },
			{ "<leader>gr", "<cmd>Gitsigns reset_hunk<cr>", desc = "Reset hunk", mode = { "n", "v" } },
			{ "<leader>gS", "<cmd>Gitsigns stage_buffer<cr>", desc = "Stage buffer" },
			{ "<leader>gu", "<cmd>Gitsigns undo_stage_hunk<cr>", desc = "Undo stage hunk" },
			{ "<leader>gR", "<cmd>Gitsigns reset_buffer<cr>", desc = "Reset buffer" },
			{ "<leader>gp", "<cmd>Gitsigns preview_hunk<cr>", desc = "Preview hunk" },
			{
				"<leader>gb",
				function()
					require("gitsigns").blame_line({ full = true })
				end,
				desc = "Blame line",
			},

			-- Toggles
			{ "<leader>gt", "<cmd>Gitsigns toggle_current_line_blame<cr>", desc = "Toggle git blame" },
			{ "<leader>gtd", "<cmd>Gitsigns toggle_deleted<cr>", desc = "Toggle deleted" },

			-- Text object
			{ "ih", ":<C-U>Gitsigns select_hunk<CR>", desc = "Select hunk", mode = { "o", "x" } },
		},
	},
	{
		"sindrets/diffview.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		config = function()
			require("diffview").setup({
				enhanced_diff_hl = true,

				view = {
					default = {
						layout = "diff2_horizontal",
					},
				},

				file_panel = {
					listing_style = "tree",
					win_config = {
						position = "left",
						width = 35,
					},
				},
			})

			-- PR diff against target branch
			vim.api.nvim_create_user_command("PRDiff", function(opts)
				local base = opts.args ~= "" and opts.args or "origin/main"

				vim.cmd("DiffviewOpen " .. base .. "...HEAD --imply-local")
			end, {
				nargs = "?",
				desc = "Open PR diff",
			})

			-- List changed PR files in quickfix
			vim.api.nvim_create_user_command("PRFiles", function(opts)
				local base = opts.args ~= "" and opts.args or "origin/main"

				local output = vim.fn.systemlist({
					"git",
					"diff",
					"--name-only",
					base .. "...HEAD",
				})

				if vim.v.shell_error ~= 0 then
					vim.notify("Failed to get PR files", vim.log.levels.ERROR)
					return
				end

				local items = {}

				for _, file in ipairs(output) do
					table.insert(items, {
						filename = file,
						lnum = 1,
						col = 1,
						text = "PR changed file",
					})
				end

				vim.fn.setqflist({}, " ", {
					title = "PR Files: " .. base .. "...HEAD",
					items = items,
				})

				vim.cmd("copen")
			end, {
				nargs = "?",
				desc = "List PR changed files",
			})

			-- PR diff statistics
			vim.api.nvim_create_user_command("PRStat", function(opts)
				local base = opts.args ~= "" and opts.args or "origin/main"

				vim.cmd("Git diff --stat " .. base .. "...HEAD")
			end, {
				nargs = "?",
				desc = "Show PR diff statistics",
			})

			-- Keymaps
			vim.keymap.set("n", "<leader>pd", "<cmd>PRDiff<CR>", {
				desc = "Review PR diff",
			})

			vim.keymap.set("n", "<leader>pf", "<cmd>PRFiles<CR>", {
				desc = "List PR files",
			})

			vim.keymap.set("n", "<leader>ps", "<cmd>PRStat<CR>", {
				desc = "PR diff statistics",
			})
		end,
	},
}
