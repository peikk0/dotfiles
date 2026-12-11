" Tab title with the file type icon before the name
function! airline#extensions#tabline#formatters#flat#format(bufnr, buffers) abort
  let l:name = airline#extensions#tabline#formatters#default#format(a:bufnr, a:buffers)
  return WebDevIconsGetFileTypeSymbol(bufname(a:bufnr)) . ' ' . l:name
endfunction
