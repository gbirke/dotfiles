return {
	"kana/vim-textobj-user",
	config = function()
		-- A custom text object to select text between pipes (including the pipes with "ir")
		vim.fn["textobj#user#plugin"]("pipecell", {
			pipe = {
				pattern = { [[\%(|\)\zs]], [[\ze\%(|\)]] },
				["select-i"] = "ir",
				["select-a"] = "ar",
			},
		})
	end,
}
