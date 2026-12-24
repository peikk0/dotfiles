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
        \ l:edge, s:hl('MyBarSecondary'), s:hl('MyBarText'),
        \ s:hl('MyBarText'), s:hl('MyBarFileInfo'), l:edge)
  let l:map.airline_warning = s:hl('MyBarWarning')
  let l:map.airline_error = s:hl('MyBarError')
  let l:map.airline_term = s:hl('MyBarText')
  return l:map
endfunction

" airline calls this whenever it loads the theme, including on ColorScheme
function! airline#themes#flat#refresh() abort
  let g:airline#themes#flat#palette = {
        \ 'normal': s:mode('MyBarModeNormal'),
        \ 'insert': s:mode('MyBarModeInsert'),
        \ 'visual': s:mode('MyBarModeVisual'),
        \ 'replace': s:mode('MyBarModeReplace'),
        \ 'commandline': s:mode('MyBarModeCommand'),
        \ 'terminal': s:mode('MyBarModeTerminal'),
        \ }

  let l:grey = s:hl('MyBarInactive')
  let g:airline#themes#flat#palette.inactive =
        \ airline#themes#generate_color_map(l:grey, l:grey, l:grey)

  let g:airline#themes#flat#palette.accents = {'red': s:hl('MyBarError')}

  let l:tab = s:hl('MyTabLabelInactive')
  let l:modified = s:hl('MyTabLabelModified')
  let g:airline#themes#flat#palette.tabline = {
        \ 'airline_tab': l:tab,
        \ 'airline_tabsel': s:hl('MyTabLabelActive'),
        \ 'airline_tabmod': s:hl('MyTabLabelModifiedActive'),
        \ 'airline_tabmod_unsel': l:modified,
        \ 'airline_tabhid': l:tab,
        \ 'airline_tabfill': l:tab,
        \ 'airline_tabtype': l:tab,
        \ 'airline_tablabel': l:tab,
        \ 'airline_tab_right': l:tab,
        \ 'airline_tabsel_right': s:hl('MyBarText'),
        \ 'airline_tabmod_right': l:modified,
        \ 'airline_tabhid_right': l:tab,
        \ 'airline_tablabel_right': l:tab,
        \ }
endfunction
