" Flat Catppuccin Mocha theme for airline: no section backgrounds.
" Mode and position take the mode colour, the other sections keep their own.

" [gui colour, cterm colour]
let s:blue     = ['#89b4fa', 111]
let s:green    = ['#a6e3a1', 151]
let s:mauve    = ['#cba6f7', 183]
let s:red      = ['#f38ba8', 211]
let s:peach    = ['#fab387', 216]
let s:sapphire = ['#74c7ec', 74]
let s:sky      = ['#89dceb', 117]
let s:teal     = ['#94e2d5', 116]
let s:lavender = ['#b4befe', 147]
let s:overlay1 = ['#7f849c', 102]
let s:mantle   = ['#181825', 234]

function! s:hl(colour, ...) abort
  return [a:colour[0], s:mantle[0], a:colour[1], s:mantle[1], a:0 ? a:1 : '']
endfunction

function! s:mode(colour) abort
  let l:edge = s:hl(a:colour, 'bold')
  let l:map = airline#themes#generate_color_map(
        \ l:edge, s:hl(s:sapphire), s:hl(s:sky),
        \ s:hl(s:sky), s:hl(s:teal), l:edge)
  let l:map.airline_warning = s:hl(s:peach)
  let l:map.airline_error = s:hl(s:red)
  let l:map.airline_term = s:hl(s:sky)
  return l:map
endfunction

let g:airline#themes#flat#palette = {
      \ 'normal': s:mode(s:blue),
      \ 'insert': s:mode(s:green),
      \ 'visual': s:mode(s:mauve),
      \ 'replace': s:mode(s:red),
      \ 'commandline': s:mode(s:peach),
      \ 'terminal': s:mode(s:green),
      \ }

let s:grey = s:hl(s:overlay1)
let g:airline#themes#flat#palette.inactive =
      \ airline#themes#generate_color_map(s:grey, s:grey, s:grey)

let g:airline#themes#flat#palette.accents = {'red': s:hl(s:red)}

let s:active = s:hl(s:lavender, 'bold')
let g:airline#themes#flat#palette.tabline = {
      \ 'airline_tab': s:grey,
      \ 'airline_tabsel': s:active,
      \ 'airline_tabmod': s:hl(s:peach, 'bold'),
      \ 'airline_tabmod_unsel': s:hl(s:peach),
      \ 'airline_tabhid': s:grey,
      \ 'airline_tabfill': s:grey,
      \ 'airline_tabtype': s:grey,
      \ 'airline_tablabel': s:grey,
      \ 'airline_tab_right': s:grey,
      \ 'airline_tabsel_right': s:hl(s:sky),
      \ 'airline_tabmod_right': s:hl(s:peach),
      \ 'airline_tabhid_right': s:grey,
      \ 'airline_tablabel_right': s:grey,
      \ }
