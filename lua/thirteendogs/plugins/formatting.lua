return {
	"stevearc/conform.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local conform = require("conform")

		conform.setup({
			formatters_by_ft = {
				javascript = { "oxfmt" },
				typescript = { "oxfmt" },
				javascriptreact = { "oxfmt" },
				typescriptreact = { "oxfmt" },
				svelte = { "prettier" },
				vue = { "prettier" }, -- oxfmt doesn't support Vue SFCs yet
				css = { "prettier" },
				html = { "prettier" },
				json = { "prettier" },
				yaml = { "prettier" },
				markdown = { "prettier" },
				graphql = { "prettier" },
				liquid = { "prettier" },
				lua = { "stylua" },
				python = { "isort", "black" },
			},
			formatters = {
				oxfmt = function(bufnr)
					-- Find package.json by searching upward
					local current_file = vim.api.nvim_buf_get_name(bufnr)
					local current_dir = vim.fn.fnamemodify(current_file, ":h")
					local package_json = vim.fn.findfile("package.json", current_dir .. ";")

					local cmd = "oxfmt"
					if package_json ~= "" then
						local root = vim.fn.fnamemodify(package_json, ":h")
						local local_bin = root .. "/node_modules/.bin/oxfmt"
						if vim.fn.executable(local_bin) == 1 then
							cmd = local_bin
						end
					end

					-- Get file extension to preserve it in temp file
					local ext = vim.fn.fnamemodify(current_file, ":e")

					return {
						command = cmd,
						args = { "$FILENAME" },
						stdin = false,
						-- Preserve file extension so oxfmt recognizes the file type
						tmpfile_format = ".$FILENAME." .. ext,
					}
				end,
			},
			format_on_save = {
				lsp_fallback = true,
				async = false,
				timeout_ms = 1000,
			},
		})

		vim.keymap.set({ "n", "v" }, "<leader>mp", function()
			conform.format({
				lsp_fallback = true,
				async = false,
				timeout_ms = 1000,
			})
		end, { desc = "Format file or range (in visual mode)" })
	end,
}
