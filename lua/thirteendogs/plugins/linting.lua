return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local lint = require("lint")

		-- Helper function to find local node_modules binary
		local function get_oxlint_cmd()
			-- Find package.json by searching upward from current buffer
			local current_file = vim.api.nvim_buf_get_name(0)
			local current_dir = vim.fn.fnamemodify(current_file, ":h")

			-- Search for package.json upward
			local package_json = vim.fn.findfile("package.json", current_dir .. ";")
			if package_json ~= "" then
				local root = vim.fn.fnamemodify(package_json, ":h")
				local local_bin = root .. "/node_modules/.bin/oxlint"
				if vim.fn.executable(local_bin) == 1 then
					return local_bin
				end
			end
			return "oxlint" -- fallback to global
		end

		-- Define custom oxlint linter
		lint.linters.oxlint = {
			cmd = get_oxlint_cmd,
			stdin = false,
			args = { "--format=unix" },
			stream = "stdout",
			ignore_exitcode = true,
			parser = require("lint.parser").from_pattern(
				"([^:]+):(%d+):(%d+): (.+) %[(.+)%]",
				{ "file", "lnum", "col", "message", "code" },
				nil,
				{ ["source"] = "oxlint", ["severity"] = vim.diagnostic.severity.WARN }
			),
		}

		lint.linters_by_ft = {
			javascript = { "oxlint" },
			typescript = { "oxlint" },
			javascriptreact = { "oxlint" },
			typescriptreact = { "oxlint" },
			vue = { "oxlint" },
			svelte = { "eslint_d" },
			python = { "pylint" },
		}

		local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = lint_augroup,
			callback = function()
				lint.try_lint()
			end,
		})

		vim.keymap.set("n", "<leader>l", function()
			lint.try_lint()
		end, { desc = "Trigger linting for current file" })
	end,
}
