" options and maps -----------------------------------------------------

set nowrap
set signcolumn=yes

inoremap <buffer> < <-
inoremap <buffer> << <
inoremap <buffer> > \|>
inoremap <buffer> >> >
nnoremap <buffer> K :call SendCode(['help(<c-r><c-w>)'])<cr>

" inspect objects ------------------------------------------------------

" <localleader>r{key}{motion} runs an r function on the text
function! DoWithObject(command, type = '') abort
    if a:type == ''
        let &operatorfunc = function('DoWithObject', [a:command])
        return 'g@'
    endif
    let selection = {
                \ 'line': "'[V']",
                \ 'char': "`[v`]",
                \ 'block': "`[\<C-V>`]",
                \ }[a:type]
    execute printf('silent normal! %s"ry',
                \ selection)
    let object = split(@r, "\n")
                \ ->map({_, v -> substitute(v, '\s*#.*', '', '')})
                \ ->map({_, v -> substitute(v, '\s\+', ' ', '')})
    let code = printf('%s({%s})',
                \ a:command,
                \ object->join(''))
    call SendCode([code])
endfunction
let keymaps = [
            \ ['c', 'ncol'],
            \ ['g', 'glimpse'],
            \ ['h', 'head'],
            \ ['p', ''],
            \ ['l', 'length'],
            \ ['n', 'names'],
            \ ['r', 'nrow'],
            \ ['s', 'str'],
            \ ['V', 'View'],
            \ ]
for keymap in keymaps
    execute printf(
            \ 'nnoremap <expr> <localleader>r%s DoWithObject("%s", "")',
            \ keymap[0],
            \ keymap[1],
        \)
    execute printf(
            \ 'xnoremap <expr> <localleader>r%s DoWithObject("%s", "")',
            \ keymap[0],
            \ keymap[1],
        \)
    execute printf(
            \ 'nnoremap <expr> <localleader>r%s%s DoWithObject("%s", "") .. "_"',
            \ keymap[0],
            \ keymap[0],
            \ keymap[1],
        \)
endfor

" write object to csv and open it
function! ViewObject(type = '') abort
    if a:type == ''
        let &operatorfunc = 'ViewObject'
        return 'g@'
    endif
    let selection = {
                \ 'line': "'[V']",
                \ 'char': "`[v`]",
                \ 'block': "`[\<C-V>`]",
                \ }[a:type]
    execute printf('silent normal! %s"ry',
                \ selection)
    let object = split(@r, "\n")
                \ ->map({_, v -> substitute(v, '\s*#.*', '', '')})
                \ ->map({_, v -> substitute(v, '\s\+', ' ', '')})
    let file_name = printf('%s/.%s-%s.csv',
                \ expand('%:p:h'),
                \ object->get(0)->substitute('\W\+', '', 'g'),
                \ rand())
    " msys path to windows path
    if executable('cygpath')
        let file_name = file_name->substitute("^/c", "c:", "")
    endif
    let code = printf('readr::write_csv({%s}, "%s", na = "")',
                \ object->join(''),
                \ file_name)
    call SendCode([code])
    while 1
        if filereadable(file_name)
            execute printf('call system(''open-file "%s"'')',
                        \ file_name)
            execute printf('autocmd VimLeavePre * call delete("%s")',
                        \ file_name)
            return
        endif
        sleep 1
    endwhile
endfunction
nnoremap <expr> <localleader>rv ViewObject()
xnoremap <expr> <localleader>rv ViewObject()
nnoremap <expr> <localleader>rvv ViewObject() .. '_'

" pipe -----------------------------------------------------------------

" add or remove |> at the end of the line
function! TogglePipe()
    let line = getline('.')
    if line =~ '|>'
        let new_line = substitute(line, '\s\?|>', '', '')
    elseif line =~ '#'
        let new_line = substitute(line, '#', '|> #', '')
    else
        let new_line = printf('%s |>', line)
    endif
    call setline('.', new_line)
endfunction
nnoremap <buffer> <localleader>> :call TogglePipe()<cr>
