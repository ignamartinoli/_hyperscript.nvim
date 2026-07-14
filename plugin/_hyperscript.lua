if vim.g.loaded_hyperscript then
	return
end
vim.g.loaded_hyperscript = true

vim.schedule(function()
	require '_hyperscript'.setup()
end)
