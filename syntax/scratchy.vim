if exists('b:current_syntax')
  finish
endif
syntax match ScratchySeparator /^--- :.* ---$/
syntax match ScratchyError /^E: .*$/
syntax match ScratchyError /\<E\d\+:.*$/
highlight default link ScratchySeparator Title
highlight default link ScratchyError ErrorMsg
highlight default link ScratchyArt String
let b:current_syntax = 'scratchy'
