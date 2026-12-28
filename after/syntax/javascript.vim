" Neovim groups `async` with `import` and `const`. Split it out so themes can color it.
" Other JavaScript syntax plugins don't use this group, so leave them alone.
if hlexists('javaScriptReserved') && execute('syntax list javaScriptReserved') =~# '\<async\>'
  syn keyword javaScriptAsync async
  hi def link javaScriptAsync javaScriptReserved
endif
