-- lua/plugins/projectionist.lua
return {
	"tpope/vim-projectionist",
	config = function()
		vim.g.projectionist_heuristics = {

			-- Go module project
			["go.mod"] = {
				["*.go"] = {
					alternate = "{}_test.go",
					type = "source",
				},
				["*_test.go"] = {
					alternate = "{}.go",
					type = "test",
				},
				["cmd/*/main.go"] = {
					type = "command",
				},
				["internal/*.go"] = {
					type = "internal",
				},
				["pkg/*.go"] = {
					type = "package",
				},
				["*"] = {
					make = "go test ./...",
				},
			},

			-- Composer/PHP project
			["composer.json"] = {
				["src/*.php"] = {
					alternate = "tests/{}Test.php",
					type = "source",
				},
				["tests/*Test.php"] = {
					alternate = "src/{}.php",
					type = "test",
				},
				["*"] = {
					make = "composer test",
				},
			},
		}

		vim.keymap.set("n", "<leader>a", ":A<CR>", { noremap = false })
	end,
}
