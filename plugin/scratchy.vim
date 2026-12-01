vim9script
# scratchy.vim - catch the output of any :command or !shell command in a scratch buffer.
# Requires Vim 9.0+ (import autoload). See :help scratchy.

if exists('g:loaded_scratchy') || &compatible
  finish
endif
g:loaded_scratchy = 1

import autoload 'scratchy.vim' as sc

command! -nargs=* -bang -complete=command Scratchy sc.Main(<q-args>, <bang>0)
command! ScratchyMessages sc.Main('messages', false)
command! ScratchyRerun sc.Rerun()
command! ScratchyClear sc.Clear()
command! ScratchyHistory sc.History()
command! ScratchyAbout sc.About()

nnoremap <silent> <Plug>(scratchy-toggle) <Cmd>Scratchy<CR>
nnoremap <silent> <Plug>(scratchy-messages) <Cmd>ScratchyMessages<CR>
nnoremap <silent> <Plug>(scratchy-rerun) <Cmd>ScratchyRerun<CR>

if get(g:, 'scratchy_default_mappings', 0)
  nmap <leader>sc <Plug>(scratchy-toggle)
  nmap <leader>sm <Plug>(scratchy-messages)
  nmap <leader>sr <Plug>(scratchy-rerun)
endif
