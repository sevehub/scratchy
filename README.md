# scratchy

Catch the output of any `:command` (or `!shell` command) in a scratch buffer.
Mascot: the cat.

    :Scratchy messages     replace buffer with :messages
    :Scratchy! registers   append
    :Scratchy !dir         shell output
    :Scratchy              toggle window (mascot splash when empty)

Needs Vim 9.0+.


### Install with [vim9-plum](https://github.com/sevehub/vim9-plum)

Add `scratchy` to your `~/.vimplugins` file:

```vim
vim9script
g:plum_plugins = [
  {url: 'sevehub/scratchy'},
]
```

Then run Vim and install the listed plugin:

```vim
:PlumInstall
```

Restart Vim after installation to load the plugin. This assumes vim9-plum is already installed and configured.



then `:helptags ALL`. See `:help scratchy`.
