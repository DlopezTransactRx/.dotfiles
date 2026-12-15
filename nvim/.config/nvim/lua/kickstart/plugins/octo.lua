-- octo.nvim: review GitHub pull requests inside Neovim.
-- Uses the `gh` CLI for auth, so run `gh auth status` if it can't reach GitHub.
-- Docs: https://github.com/pwntester/octo.nvim  (or `:help octo`)
return {
  'pwntester/octo.nvim',
  cmd = 'Octo',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope.nvim',
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    -- octo's buffers are GitHub pages, not files, so a swap file only produces
    -- E325 "swap file already exists" errors when the same PR is open in two nvims.
    -- octo creates them unnamed + unlisted, then renames them (octo://..., octo/null),
    -- and the rename is when the swap clash fires. So disable swap at creation.
    vim.api.nvim_create_autocmd('BufNew', {
      callback = function(args)
        local name = vim.api.nvim_buf_get_name(args.buf)
        if name:match '^octo://' or (name == '' and not vim.bo[args.buf].buflisted) then
          vim.bo[args.buf].swapfile = false
        end
      end,
    })
    require('octo').setup {
      picker = 'telescope',
      enable_builtin = true, -- `:Octo` with no args opens a picker of every octo command
      -- Default <localleader>ca/sa collide with LSP code action (<leader>ca), so
      -- move review comment keys under the <leader>G group.
      mappings = {
        review_diff = {
          add_review_comment = { lhs = '<leader>Ga', desc = 'GitHub: [a]dd review comment', mode = { 'n', 'x' } },
          add_review_suggestion = { lhs = '<leader>GS', desc = 'GitHub: add [S]uggestion', mode = { 'n', 'x' } },
        },
      },
    }
    -- Drop the shaded background octo puts behind editable comment blocks.
    vim.cmd [[hi OctoEditable guibg=none]]
  end,
  keys = {
    { '<leader>Go', '<cmd>Octo<cr>', desc = 'GitHub: [o]cto command menu' },
    { '<leader>Gl', '<cmd>Octo pr list<cr>', desc = 'GitHub: [l]ist PRs' },
    { '<leader>Gs', '<cmd>Octo search is:pr is:open review-requested:@me<cr>', desc = 'GitHub: PRs needing my review' },
    { '<leader>Gr', '<cmd>Octo review start<cr>', desc = 'GitHub: start [r]eview' },
    { '<leader>Gc', '<cmd>Octo review resume<cr>', desc = 'GitHub: [c]ontinue review' },
    { '<leader>Gu', '<cmd>Octo review submit<cr>', desc = 'GitHub: s[u]bmit review' },
    { '<leader>Gd', '<cmd>Octo review discard<cr>', desc = 'GitHub: [d]iscard review' },
  },
}
