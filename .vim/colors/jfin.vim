"/usr/share/vim/vim90/colors/README.txt
" help group-name highlight-groups cterm-colors
let colors_name = 'jfin'
set t_Co=16

" set attributes of all groups to none{{{
" redir => hloutput
" silent highlight
" redir END
" for line in split(hloutput, "\n")
"     if line =~# 'links to'  " Skip lines that define highlight links
"         continue
"     endif
"     let group = matchstr(line, '^\S\+')
"     if !empty(group)
"         execute 'hi ' . group . ' ctermfg=none ctermbg=none cterm=none'
"     endif
" endfor
"}}}

" colors named by function
let string = 'cyan'
let visual   = 'brown' " bg
let bg    = 'black' " bg
let default = 'none'
let comment   = 'gray'

" assign colors{{{
" ['group', fg, bg, style]
let attributes_list = [
            \ ['comment', comment, default], 
            \ ['constant', string, default],
            \ ['string', string, default],
            \ ['character', string, default],
            \ ['number', string, default],
            \ ['boolean', string, default],
            \ ['float', string, default],
            \ ['identifier', default, default],
            \ ['function', default, default],
            \ ['statement', default, default],
            \ ['conditional', default, default],
            \ ['repeat', default, default],
            \ ['label', default, default],
            \ ['operator', default, default],
            \ ['keyword', default, default],
            \ ['exception', default, default],
            \ ['preproc', default, default],
            \ ['include', default, default],
            \ ['define', default, default],
            \ ['macro', default, default],
            \ ['precondit', default, default],
            \ ['type', default, default],
            \ ['storageclass', default, default],
            \ ['structure', default, default],
            \ ['typedef', default, default],
            \ ['special', default, default],
            \ ['specialchar', default, default],
            \ ['tag', default, default],
            \ ['delimiter', default, default],
            \ ['specialcomment', default, default],
            \ ['debug', default, default],
            \ ['underlined', string, default],
            \ ['bold', string, default],
            \ ['italic', string, default],
            \ ['bolditalic', string, default],
            \ ['ignore', default, default],
            \ ['error', default, visual],
            \ ['todo', default, visual],
            \ ['added', default, visual],
            \ ['changed', default, visual],
            \ ['removed', comment, default],
            \ ['colorcolumn', default, default],
            \ ['conceal', comment, default],
            \ ['cursor', default, default],
            \ ['lcursor', default, default],
            \ ['cursorim', default, default],
            \ ['cursorcolumn', default, default],
            \ ['cursorline', default, visual],
            \ ['directory', default, default],
            \ ['diffadd', default, visual],
            \ ['diffchange', default, default],
            \ ['diffdelete', comment, default], 
            \ ['difftext', default, visual],
            \ ['difftextadd', default, default],
            \ ['endofbuffer', comment, default], 
            \ ['errormsg', default, default],
            \ ['vertsplit', default, bg],
            \ ['folded', comment, default],
            \ ['foldcolumn', default, default],
            \ ['signcolumn', default, default],
            \ ['incsearch', default, visual],
            \ ['linenr', comment, default],
            \ ['linenrabove', default, default],
            \ ['linenrbelow', default, default],
            \ ['cursorlinenr', default, default],
            \ ['cursorlinefold', default, default],
            \ ['cursorlinesign', default, default],
            \ ['matchparen', default, visual],
            \ ['messagewindow', default, default],
            \ ['modemsg', default, default],
            \ ['msgarea', default, default],
            \ ['moremsg', default, default],
            \ ['nontext', comment, default],
            \ ['normal', default, default],
            \ ['pmenu', default, bg],
            \ ['pmenusel', default, visual],
            \ ['pmenukind', default, bg],
            \ ['pmenukindsel', default, visual],
            \ ['pmenuextra', default, bg],
            \ ['pmenuextrasel', default, visual],
            \ ['pmenusbar', default, bg],
            \ ['pmenuthumb', default, visual],
            \ ['pmenumatch', default, bg],
            \ ['pmenumatchsel', default, visual],
            \ ['pmenubg', default, default],
            \ ['pmenushadow', default, default],
            \ ['complmatchins', default, default],
            \ ['preinsert', default, default],
            \ ['popupvisual', default, default],
            \ ['popupnotification', default, bg],
            \ ['question', default, default],
            \ ['quickfixline', default, default],
            \ ['search', default, visual],
            \ ['cursearch', default, visual],
            \ ['specialkey', comment, default],
            \ ['spellbad', default, visual],
            \ ['spellcap', default, visual],
            \ ['spelllocal', default, visual],
            \ ['spellrare', default, visual],
            \ ['statusline', comment, bg],
            \ ['statuslinenc', bg, bg],
            \ ['statuslineterm', comment, bg],
            \ ['statuslinetermnc', bg, bg],
            \ ['tabline', bg, bg],
            \ ['tablinefill', bg, bg],
            \ ['tablinesel', comment, bg],
            \ ['tabpanel', default, default],
            \ ['tabpanelfill', default, default],
            \ ['tabpanelsel', default, default],
            \ ['terminal', default, default],
            \ ['title', default, default],
            \ ['titlebar', default, default],
            \ ['titlebarnc', default, default],
            \ ['visual', default, visual],
            \ ['visualnos', default, visual],
            \ ['warningmsg', default, default],
            \ ['wildmenu', default, visual],
            \ ]
"}}}

"set highligh group attributes                                         
for attributes in attributes_list                                      
    let command = printf('highlight %s ctermfg=%s ctermbg=%s cterm=%s',  
                \ attributes->get(0),                                    
                \ attributes->get(1, default),                           
                \ attributes->get(2, default),                           
                \ attributes->get(3, default))                           
    execute command                                                   
endfor                                                               


