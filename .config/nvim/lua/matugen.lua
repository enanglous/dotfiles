 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#1a110c',
    base01 = '#271e17',
    base02 = '#322821',
    base03 = '#a48c7e',
    base04 = '#dcc1b2',
    base05 = '#f2dfd5',
    base06 = '#f2dfd5',
    base07 = '#f2dfd5',
    base08 = '#ffb4ab',
    base09 = '#c4cf48',
    base0A = '#f8b990',
    base0B = '#ffb688',
    base0C = '#c4cf48',
    base0D = '#ffb688',
    base0E = '#f8b990',
    base0F = '#ffdbc7',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#f2dfd5',          bg = '#1a110c' })
  hi('TelescopeBorder',         { fg = '#a48c7e',             bg = '#1a110c' })
  hi('TelescopePromptNormal',   { fg = '#f2dfd5',          bg = '#1a110c' })
  hi('TelescopePromptBorder',   { fg = '#a48c7e',             bg = '#1a110c' })
  hi('TelescopePromptPrefix',   { fg = '#ffb688',             bg = '#1a110c' })
  hi('TelescopePromptCounter',  { fg = '#dcc1b2',  bg = '#1a110c' })
  hi('TelescopePromptTitle',    { fg = '#1a110c',             bg = '#ffb688' })
  hi('TelescopePreviewTitle',   { fg = '#1a110c',             bg = '#f8b990' })
  hi('TelescopeResultsTitle',   { fg = '#1a110c',             bg = '#c4cf48' })
  hi('TelescopeSelection',      { fg = '#f2dfd5',          bg = '#322821' })
  hi('TelescopeSelectionCaret', { fg = '#ffb688',             bg = '#322821' })
  hi('TelescopeMatching',       { fg = '#ffb688',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#f2dfd5',          bg = '#1a110c' })
  hi('MiniPickBorder',         { fg = '#a48c7e',             bg = '#1a110c' })
  hi('MiniPickPrompt',   { fg = '#f2dfd5',          bg = '#1a110c' })
  hi('MiniPickPromptPrefix',   { fg = '#ffb688',             bg = '#1a110c' })
  hi('MiniPickBorderText',    { fg = '#1a110c',             bg = '#ffb688' })
  hi('MiniPickMatchCurrent',      { fg = '#f2dfd5',          bg = '#322821' })
  hi('MiniPickPromptCaret', { fg = '#ffb688',             bg = '#322821' })
  hi('MiniPickMatchRanges',       { fg = '#ffb688',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
