" Plugins
call plug#begin()
Plug 'neoclide/coc.nvim', {'branch': 'master', 'do': 'npm ci'}
Plug 'morhetz/gruvbox', {'branch': 'master'}
Plug 'vim-airline/vim-airline', {'branch': 'master'}
Plug 'preservim/nerdtree', {'branch': 'master'}
Plug 'Yggdroot/indentLine', {'branch': 'master'}
call plug#end()

" Core
let mapleader = "\<Space>"

filetype plugin indent on
syntax enable

set encoding=UTF-8
set wildoptions=pum
set cmdheight=1
set tabstop=2
set expandtab
set shiftwidth=2
set mouse=a
set ttymouse=xterm2
set number relativenumber

" Search
set hlsearch       " 搜索时高亮所有匹配
set incsearch      " 输入搜索内容时实时匹配
set ignorecase     " 搜索忽略大小写
set smartcase      " 如果搜索包含大写字母，则区分大小写

" Appearance
set t_Co=256
set termguicolors
set background=dark
colorscheme gruvbox
set fillchars+=vert:│
set cursorline
let g:gruvbox_italic = 1
let g:gruvbox_bold = 1

" Files
set backupdir=/home/ihexon/.cache/.vim_backup
set directory=/home/ihexon/.cache/.vim_backup

" Plugin options
let g:indentLine_char_list = ['|', '¦', '┆', '┊']
let g:vim_json_conceal = 0
let g:markdown_syntax_conceal=0

" Airline tabline
set showtabline=2
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#show_tabs = 1
let g:airline#extensions#tabline#show_buffers = 0
let g:airline#extensions#tabline#show_tab_nr = 1
let g:airline#extensions#tabline#tab_nr_type = 1
let g:airline#extensions#tabline#formatter = 'short_path_improved'

" Coc commands
command! -nargs=0 Format call CocActionAsync('format')

" Keymaps
" <Leader> is <Space>.
"
" Search and symbols:
"   <Space>s  Search workspace symbols.
"   <Space>o  Show outline of symbols in the current file.
"   <Space>/  Search project text with Coc grep.
nnoremap <silent><nowait> <Leader>s :CocList symbols<CR>
nnoremap <silent><nowait> <Leader>o :CocList outline<CR>
nnoremap <silent><nowait> <Leader>/ :CocList grep<CR>

" LSP navigation:
"   gd         Go to definition in a vertical split.
"   gD         Go to declaration in a vertical split.
"   gy         Go to type definition in a vertical split.
"   gi         Go to implementation in a vertical split.
"   gr         List references in a vertical split.
"   <Space>rn  Rename symbol.
"   <Space>a   Code action.
nnoremap <silent> gd :call CocActionAsync('jumpDefinition', 'vsplit')<CR>
nnoremap <silent> gD :call CocActionAsync('jumpDeclaration', 'vsplit')<CR>
nnoremap <silent> gy :call CocActionAsync('jumpTypeDefinition', 'vsplit')<CR>
nnoremap <silent> gi :call CocActionAsync('jumpImplementation', 'vsplit')<CR>
nnoremap <silent> gr :call CocActionAsync('jumpReferences', 'vsplit')<CR>
nnoremap <silent> <Leader>rn :call CocActionAsync('rename')<CR>
nnoremap <silent> <Leader>a :CocAction<CR>

" Hover and formatting:
"   K          Show hover documentation for the symbol under cursor.
"   <Esc>      Close Coc float windows.
"   <Space>f   Format the current buffer.
nnoremap <silent> K :call CocActionAsync('doHover')<CR>
nnoremap <silent> <Esc> :call coc#float#close_all()<CR>
nnoremap <silent> <Leader>f :Format<CR>

" Vim windows and tabs:
"   <C-w>T     Move the focused split window into a new tab.
"   gt         Go to the next tab.
"   gT         Go to the previous tab.

" Coc float windows:
"   <C-j>      Scroll a Coc float window down when one is scrollable.
"   <C-k>      Scroll a Coc float window up when one is scrollable.
nnoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-j>"
nnoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-k>"
inoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(1)\<cr>" : "\<Right>"
inoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(0)\<cr>" : "\<Left>"
vnoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-j>"
vnoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-k>"

" Coc completion:
"   <CR>       Confirm the selected completion item.
"   <C-n>      Select the next completion item.
"   <C-p>      Select the previous completion item.
"   <Esc>      Cancel completion.
"   <C-x><C-o> Trigger completion manually.
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm()
      \: "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"
inoremap <silent><expr> <C-x><C-o> coc#refresh()

" Clipboard
" Sync default Vim yanks into the tmux paste buffer when tmux is available.
function! s:CanUseTmuxClipboard() abort
  return executable('tmux') && !empty($TMUX)
endfunction

function! s:TmuxLoadBuffer(text) abort
  call system('tmux load-buffer -', a:text)
  if v:shell_error
    echohl ErrorMsg
    echo 'tmux load-buffer failed'
    echohl None
    return 0
  endif

  return 1
endfunction

function! s:SyncYankToTmux() abort
  if s:CanUseTmuxClipboard()
        \ && v:event.operator ==# 'y'
        \ && v:event.regname ==# ''
    call s:TmuxLoadBuffer(join(v:event.regcontents, "\n"))
  endif
endfunction

augroup tmux_clipboard
  autocmd!
  autocmd TextYankPost * call <SID>SyncYankToTmux()
augroup END
