vim9script
# scratchy core: buffer handling, command capture, splash.

import autoload 'scratchy/mascot.vim'

highlight default link ScratchyArt String

const BUFNAME = '[Scratchy]'
var bufnr_ = -1
var last_cmd = ''
var history: list<string> = []
var tall = false   # window was enlarged for splash/about

def Opt(name: string, default: any): any
  return get(g:, 'scratchy_' .. name, default)
enddef

def EnsureBuf(): number
  if bufnr_ > 0 && bufexists(bufnr_)
    return bufnr_
  endif
  bufnr_ = bufadd(BUFNAME)
  bufload(bufnr_)
  setbufvar(bufnr_, '&buftype', 'nofile')
  setbufvar(bufnr_, '&bufhidden', 'hide')
  setbufvar(bufnr_, '&swapfile', 0)
  if empty(prop_type_get('scratchy_art'))
    prop_type_add('scratchy_art', {highlight: 'ScratchyArt'})
  endif
  return bufnr_
enddef

def IsEmpty(bnr: number): bool
  var cur = getbufline(bnr, 1, '$')
  return len(cur) == 1 && cur[0] == ''
enddef

def Status(wid: number)
  var face = Opt('mascot', '=^..^=')
  var label = empty(last_cmd) ? '' : ': ' .. substitute(last_cmd, '%', '%%', 'g')
  setwinvar(wid, '&statusline', ' ' .. face .. ' scratchy' .. label .. '%=%l/%L ')
enddef

def OpenWin(focus: bool): number
  var bnr = EnsureBuf()
  var wid = bufwinid(bnr)
  if wid == -1
    var prev = win_getid()
    execute 'botright :' .. Opt('height', 12) .. 'split'
    execute 'buffer ' .. bnr
    wid = win_getid()
    win_execute(wid, 'setlocal nonumber norelativenumber nowrap nofoldenable signcolumn=no')
    win_execute(wid, 'setlocal filetype=scratchy')
    win_execute(wid, 'nnoremap <buffer> <silent> q <Cmd>close<CR>')
    win_execute(wid, 'nnoremap <buffer> <silent> r <Cmd>ScratchyRerun<CR>')
    win_execute(wid, 'nnoremap <buffer> <silent> gh <Cmd>ScratchyHistory<CR>')
    tall = false
    if !focus
      win_gotoid(prev)
    endif
  endif
  return wid
enddef

def Fit(wid: number, normal: bool)
  if normal && tall
    win_execute(wid, 'resize ' .. Opt('height', 12))
    tall = false
  elseif !normal
    var n = min([getbufinfo(bufnr_)[0].linecount + 1, &lines / 2])
    win_execute(wid, 'resize ' .. n)
    tall = true
  endif
enddef

def Put(lines: list<string>, append: bool)
  var bnr = EnsureBuf()
  if append && !IsEmpty(bnr)
    appendbufline(bnr, '$', lines)
  else
    deletebufline(bnr, 1, '$')
    setbufline(bnr, 1, lines)
  endif
  setbufvar(bnr, '&modified', 0)
enddef

def Art(lines: list<string>, first: number, n: number)
  for i in range(n)
    var l = lines[i]
    if !empty(l)
      prop_add(first + i, 1, {bufnr: bufnr_, type: 'scratchy_art', length: strlen(l)})
    endif
  endfor
enddef

def Splash()
  var art = mascot.Small()
  var text = [
    '',
    ' scratchy - the :command output catcher',
    ' :Scratchy {cmd}   replace   |   :Scratchy! {cmd}   append',
    ' :Scratchy !{shell} for shell output   |   q close   r rerun',
  ]
  Put(art + text, false)
  Art(art, 1, len(art))
enddef

def Run(cmd: string, append: bool)
  var lines: list<string>
  try
    if cmd[0] == '!'
      lines = systemlist(cmd[1 :])
    else
      lines = split(execute(cmd, 'silent'), "\n", true)
      if !empty(lines) && lines[0] == ''
        remove(lines, 0)
      endif
    endif
  catch
    lines = ['E: ' .. v:exception]
  endtry
  if empty(lines)
    lines = ['(no output)']
  endif
  last_cmd = cmd
  add(history, cmd)
  var keep = Opt('history', 50)
  if len(history) > keep
    history = history[len(history) - keep :]
  endif
  var bnr = EnsureBuf()
  var onsplash = !empty(prop_list(1, {bufnr: bnr}))
  if append && !onsplash
    lines = ['--- :' .. cmd .. ' ---'] + lines
  endif
  Put(lines, append && !onsplash)
  var wid = OpenWin(Opt('focus', 0) != 0)
  Fit(wid, true)
  Status(wid)
  win_execute(wid, 'normal! G')
enddef

export def Main(args: string, bang: bool)
  var cmd = trim(args)
  if !empty(cmd)
    Run(cmd, bang)
    return
  endif
  var bnr = EnsureBuf()
  var wid = bufwinid(bnr)
  if wid != -1
    win_execute(wid, 'close')
    return
  endif
  if IsEmpty(bnr) && Opt('splash', 1) != 0
    Splash()
    wid = OpenWin(true)
    Fit(wid, false)
  else
    wid = OpenWin(true)
  endif
  Status(wid)
enddef

export def Rerun()
  if empty(last_cmd)
    echo 'scratchy: nothing to rerun'
    return
  endif
  Run(last_cmd, false)
enddef

export def Clear()
  Put([''], false)
enddef

export def History()
  Put(empty(history) ? ['(no history)'] : reverse(copy(history)), false)
  var wid = OpenWin(true)
  Fit(wid, true)
  Status(wid)
enddef

export def About()
  var art = mascot.Big()
  Put(art + ['', ' scratchy - Itchy & Scratchy would approve. Output goes here, not into your way.'], false)
  Art(art, 1, len(art))
  var wid = OpenWin(true)
  Fit(wid, false)
  Status(wid)
  win_execute(wid, 'normal! gg')
enddef
