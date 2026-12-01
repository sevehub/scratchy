# scratchy

Catch the output of any `:command` (or `!shell` command) in a scratch buffer.
Mascot: the cat.

    :Scratchy messages     replace buffer with :messages
    :Scratchy! registers   append
    :Scratchy !dir         shell output
    :Scratchy              toggle window (mascot splash when empty)

Needs Vim 9.0+. Install by copying the directory into `~/.vim/pack/x/start/scratchy`,
then `:helptags ALL`. See `:help scratchy`.
