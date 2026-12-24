" Flat theme for airline: no section backgrounds.
" Mode and position take the mode colour, the other sections keep their own.
" Colours are highlight groups, set by the colorscheme config in vimrc.

let g:airline#themes#flat#palette = {}

function! s:hl(group) abort
  return airline#themes#get_highlight(a:group)
endfunction

function! s:mode(group) abort
  let l:edge = s:hl(a:group)
  let l:map = airline#themes#generate_color_map(
        \ l:edge, s:hl('BarSecondary'), s:hl('BarText'),
        \ s:hl('BarText'), s:hl('BarFileInfo'), l:edge)
  let l:map.airline_warning = s:hl('BarWarning')
  let l:map.airline_error = s:hl('BarError')
  let l:map.airline_term = s:hl('BarText')
  return l:map
endfunction

" airline calls this whenever it loads the theme, including on ColorScheme
function! airline#themes#flat#refresh() abort
  let g:airline#themes#flat#palette = {
        \ 'normal': s:mode('BarModeNormal'),
        \ 'insert': s:mode('BarModeInsert'),
        \ 'visual': s:mode('BarModeVisual'),
        \ 'replace': s:mode('BarModeReplace'),
        \ 'commandline': s:mode('BarModeCommand'),
        \ 'terminal': s:mode('BarModeTerminal'),
        \ }

  let l:grey = s:hl('BarInactive')
  let g:airline#themes#flat#palette.inactive =
        \ airline#themes#generate_color_map(l:grey, l:grey, l:grey)

  let g:airline#themes#flat#palette.accents = {'red': s:hl('BarError')}

  let l:tab = s:hl('TabLabelInactive')
  let l:modified = s:hl('TabLabelModified')
  let g:airline#themes#flat#palette.tabline = {
        \ 'airline_tab': l:tab,
        \ 'airline_tabsel': s:hl('TabLabelActive'),
        \ 'airline_tabmod': s:hl('TabLabelModifiedActive'),
        \ 'airline_tabmod_unsel': l:modified,
        \ 'airline_tabhid': l:tab,
        \ 'airline_tabfill': l:tab,
        \ 'airline_tabtype': l:tab,
        \ 'airline_tablabel': l:tab,
        \ 'airline_tab_right': l:tab,
        \ 'airline_tabsel_right': s:hl('BarText'),
        \ 'airline_tabmod_right': l:modified,
        \ 'airline_tabhid_right': l:tab,
        \ 'airline_tablabel_right': l:tab,
        \ }
endfunction
