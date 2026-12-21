" vim: set foldmethod=marker: "


" Miscellaneous ----------------------------------------------------------- {{{

" Useful Optional Build-in Plugins
silent! packadd! editorconfig

" Using Termdebug plugin. Tip: You can add your own vimscript/stmt to control gdb
" on notebook. In future, you can send gdb command by typing :Go on the selected
" vimscript/stmt. For example: call TermDebugSendcommand("target remote | vgdb")
silent! packadd! termdebug
let g:termdebug_config = {'wide': 163, 'popup': 1}
" Bind debugging keys
nnoremap <F5> <Cmd>RunOrContinue<CR>
nnoremap <leader><F5> <Cmd>Stop<CR>
nnoremap <F8> <Cmd>Evaluate<CR>
vnoremap <F8> <Cmd>Evaluate<CR>
nnoremap <F9> <Cmd>ToggleBreak<CR>
nnoremap <F10> <Cmd>Over<CR>
nnoremap <leader><F10> <Cmd>Until<CR>
nnoremap <F11> <Cmd>Step<CR>
nnoremap <leader><F11> <Cmd>Finish<CR>

" Explore directory with netrw
silent! packadd! netrw
let g:netrw_liststyle=3
let g:netrw_keepdir=0
let g:netrw_winsize=20
let g:netrw_banner=0
let g:netrw_altfile=1
let g:netrw_browse_split=0


" Local Envs
"
" Coreutils for Windows: UNIX-style command-line utilities, see: https://learn.microsoft.com/en-us/windows/core-utils/overview
"
" Python: when Vim is built with dynamic linking to the Python interpreter, it needs the path to the Python
" interpreter shared library. The `&pythonthreedll` option is used for this purpose, while `&pythonthreehome`
" specifies the Python home directory for Python script library files.
"if exists('&pythonthreedll')
"  let &pythonthreedll=expand("$HOME/.conda/envs/py38/python3.dll")
"  let &pythonthreehome=expand("$HOME/.conda/envs/py38")
"endif
"
" Lsp: Clangd (path/to/clangd/bin) is a language server, see: https://github.com/clangd/clangd/releases
"let $PATH = g:my_toolbox.'/tools/clangd-windows-23.1.0/bin;'.$PATH


" 查词典
nnoremap <leader>di  :!start https://www.bing.com/dict/search?q=<cword><CR>
" 有时候内置的gx不好使，比如路径使用了path/to/file而不是path\to\file或path\\to\\file时候
vnoremap <leader>gx "vy:execute '!start' @v<CR>
" 有点用。但是好像完全可以: 在源窗口yank文本到register之后，直接用paste粘贴。后者思路通用且简单(按键多)。
tnoremap <C-L>r <Cmd>normal! gv"vy<CR><Cmd>call term_sendkeys('', getreg(v:register))<CR>
" 用OS默认工具打开目标
nnoremap <leader>S :!start<space><space>
" Show syntax/hightlight group
nnoremap <leader>hi :echomsg "hi<" . synIDattr(synID(line("."),col("."),1),"name") . "> trans<" . synIDattr(synID(line("."),col("."),0),"name") . "> lo<" . synIDattr(synIDtrans(synID(line("."),col("."),1)),"name") . ">"<CR>
" DiffOrig
"command DiffOrig vert new | set bt=nofile | r ++edit # | 0d_ | diffthis | wincmd p | diffthis

" }}}


" Config of vscode-neovim ------------------------------------------------- {{{

if has('nvim') && exists('g:vscode')

  unsilent echomsg 'Config of vscode-neovim'

lua << EOF
local vscode = require('vscode')

local function vscode_action(fn)
  return function()
    vscode.action(fn)
  end
end

local function search_workspace(query)
  vscode.action('workbench.action.findInFiles', {
    args = { query = query },
  })
end

local mappings = {
  -- Navigation & Workspace Search
  { 'n', '<leader>g', function() search_workspace(vim.fn.expand('<cword>')) end, 'Search workspace' },
  { 'n', '<leader>q', vscode_action('workbench.action.closeActiveEditor'), 'Close editor' },
  { 'n', '<leader>p', vscode_action('workbench.action.previousEditor'), 'Previous editor' },
  { 'n', '<leader>n', vscode_action('workbench.action.nextEditor'), 'Next editor' },
  { 'n', '<leader>o', vscode_action('workbench.action.openPreviousRecentlyUsedEditorInGroup'), 'Previous MRU editor' },
  { 'n', '<leader>L', vscode_action('workbench.action.showAllEditors'), 'Show all editors' },
  { { 'n', 'x' }, 'gf', vscode_action('editor.action.openLink'), 'Open file under cursor' },

  -- LSP Aligned Mappings
  { 'n', '<leader>O', vscode_action('C_Cpp.SwitchHeaderSource'), 'Switch header and source' },
  { { 'n', 'x' }, 'gd', vscode_action('editor.action.revealDefinition'), 'Go to definition' },
  { { 'n', 'x' }, 'gi', vscode_action('editor.action.goToImplementation'), 'Go to implementation' },
  { 'n', 'gs', vscode_action('workbench.action.gotoSymbol'), 'Document symbols' },
  { 'n', 'gS', vscode_action('workbench.action.showAllSymbols'), 'Workspace symbols' },
  { { 'n', 'x' }, 'gr', vscode_action('editor.action.referenceSearch.trigger'), 'Peek references' },
  { 'n', '[g', vscode_action('editor.action.marker.prevInFiles'), 'Previous diagnostic/error' },
  { 'n', ']g', vscode_action('editor.action.marker.nextInFiles'), 'Next diagnostic/error' },
  { 'n', 'K', vscode_action('editor.action.showHover'), 'Show hover information' },
  { 'n', '<leader>rn', vscode_action('editor.action.rename'), 'Rename symbol' },
  { { 'n', 'x' }, '<leader>ca', vscode_action('editor.action.quickFix'), 'Code actions' },
  { { 'n', 'x' }, '<leader>fm', vscode_action('editor.action.formatSelection'), 'Format document/selection' },
}

for _, mapping in ipairs(mappings) do
  vim.keymap.set(mapping[1], mapping[2], mapping[3], {
    silent = true,
    desc = mapping[4],
  })
end

EOF

endif

" }}}


" Config of neovim -------------------------------------------------------- {{{
if has('nvim') && !exists('g:vscode')
  let g:python3_host_prog = expand("$HOME/.conda/envs/py38/python.exe")
  unsilent echomsg 'Config of nvim'

lua << EOF
vim.lsp.config('rust_analyzer', {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  settings = {
    ['rust-analyzer'] = {}
  }
})
vim.lsp.enable('rust_analyzer')

local function switch_source_header(bufnr, client)
  local method_name = 'textDocument/switchSourceHeader'
  if not client or not client:supports_method(method_name) then
    return vim.notify(('method %s is not supported by any servers active on the current buffer'):format(method_name))
  end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  client:request(method_name, params, function(err, result)
    if err then
      error(tostring(err))
    end
    if not result then
      vim.notify('corresponding file cannot be determined')
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

local function symbol_info(bufnr, client)
  local method_name = 'textDocument/symbolInfo'
  if not client or not client:supports_method(method_name) then
    return vim.notify('Clangd client not found or method unsupported', vim.log.levels.ERROR)
  end
  local win = vim.api.nvim_get_current_win()
  local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
  client:request(method_name, params, function(err, res)
    if err or not res or #res == 0 then
      -- Clangd always returns an error, there is no reason to parse it
      return
    end
    local container = string.format('container: %s', res[1].containerName or 'NONE') ---@type string
    local name = string.format('name: %s', res[1].name) ---@type string
    vim.lsp.util.open_floating_preview({ name, container }, '', {
      height = 2,
      width = math.max(string.len(name), string.len(container)),
      focusable = false,
      focus = false,
      title = 'Symbol Info',
    })
  end, bufnr)
end

local function get_root_dir()
  if vim.fn.exists('*ProjectDir') == 1 then
    return vim.fn.ProjectDir()
  end
  return vim.fn.getcwd()
end

---@type vim.lsp.Config
vim.lsp.config('clangd', {
  cmd = { 'clangd', '--background-index', '--clang-tidy', '--header-insertion=never', '--completion-style=detailed',
          '--pch-storage=disk', '--limit-references=500', '--limit-results=100', '-j=4',
  },
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda', 'proto' },
  root_dir = get_root_dir(),
  capabilities = {
    textDocument = {
      completion = {
        editsNearCursor = true,
      },
    },
    offsetEncoding = { 'utf-8', 'utf-16', 'utf-32' },
  },
  on_init = function(client, init_result)
    if init_result.offsetEncoding then
      client.offset_encoding = init_result.offsetEncoding
    end
  end,
  on_attach = function(client, bufnr)
    vim.lsp.completion.enable(true, client.id, bufnr, {
      autotrigger = true,
      convert = function(item)
        return { abbr = item.label:gsub('%b()', '') }
      end,
    })
    local opts = {noremap=true, silent=true, buffer=bufnr}
    vim.keymap.set('n', '<leader>O', function() switch_source_header(bufnr, client) end, {noremap=true, silent=true, buffer=bufnr, desc='clangd: textDocument/switchSourceHeader'})
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', 'gt', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', 'gs', vim.lsp.buf.document_symbol, opts)
    vim.keymap.set('n', 'gS', function() symbol_info(bufnr, client) end, {noremap=true, silent=true, buffer=bufnr, desc='clangd: textDocument/symbolInfo'})
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', '[g', function() vim.diagnostic.goto_prev({ float = true }) end, opts)
    vim.keymap.set('n', ']g', function() vim.diagnostic.goto_next({ float = true }) end, opts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('v', '<leader>fm', vim.lsp.buf.format, opts)
  end,
})
vim.lsp.enable('clangd')

EOF
endif

" }}}


" Let junegunn/vim-plug handle plugins ------------------------------------ {{{

" Check junegunn/vim-plug
if !filereadable(PackHome().'/plug.vim')

  finish

  " Run following command to download it
  exec '!curl -vLs -o '.PackHome().'/plug.vim' 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

else
  exec 'source '.PackHome().'/plug.vim'
  call plug#begin(PackHome())
  "
  " List of plugins
  Plug 'tpope/vim-fugitive'
  Plug 'yegappan/lsp'
  Plug 'tomasiser/vim-code-dark'
  Plug 'libinwa/vim-code-light'
  "Plug 'puremourning/vimspector'
  call plug#end()
endif

" }}}


" Colorscheme from plugins ------------------------------------------------ {{{

set termguicolors
" fixing: Highlight groups's performance is different in termguicolor for some groups. :h xterm-true-color
let &t_8u="\<Esc>[58:2::%lu:%lu:%lum"
"colo quietlight    " green less, cold *
"colo codelight
colo codedark

" }}}


" Settings of 'yegappan/lsp' ---------------------------------------------- {{{

if isdirectory(PackHome().'/lsp')
  let lspServers = []
  if executable('clangd')
    let lspServers += [#{
          \  name: 'clang',
          \  filetype: [ 'c', 'cpp', 'objc', 'objcpp', 'cuda', 'proto' ],
          \  path: 'clangd',
          \  args: ['--background-index', '--clang-tidy', '--header-insertion=never', '--completion-style=detailed',
          \         '--pch-storage=disk', '--limit-references=500', '--limit-results=100', '-j=4'],
          \  initializationOptions: #{
          \    completion: #{
          \      detailedLabel: v:true,
          \      placeholder: v:false
          \    },
          \    diagnostics: #{
          \      unusedIncludes: v:true
          \    }
          \  }
          \}]
  endif
  if executable('rust-analyzer')
    let lspServers += [#{
          \  name: 'rustanalyzer',
          \  filetype: ['rust'],
          \  path: 'rust-analyzer',
          \  args: [],
          \  syncInit: v:true,
          \  initializationOptions: #{
          \    inlayHints: #{
          \      typeHints: #{
          \        enable: v:true
          \      },
          \      parameterHints: #{
          \        enable: v:true
          \      }
          \    },
          \  }
          \}]
  endif

  let lspOpts = #{
    \ autoHighlightDiags: v:true
  \}

  function! OnLspAttached()
    setlocal formatexpr=lsp#lsp#FormatExpr()
    " To jump to the symbol definition using the vim tag-commands Ctrl-]
    if exists('+tagfunc') | setlocal tagfunc=lsp#lsp#TagFunc | endif
    "Switch between source and header files.
    nnoremap <buffer> <leader>O :LspSwitchSourceHeader<CR>
    nnoremap <buffer> gD :LspGotoDeclaration<CR>
    nnoremap <buffer> gd :LspGotoDefinition<CR>
    nnoremap <buffer> gi :LspGotoImpl<CR>
    nnoremap <buffer> gt :LspGotoTypeDef<CR>
    nnoremap <buffer> gs :LspDocumentSymbol<CR>
    nnoremap <buffer> gS :LspSymbolSearch<CR>
    nnoremap <buffer> gr :LspPeekReferences<CR>
    nnoremap <buffer> [g :LspDiagPrev<CR>
    nnoremap <buffer> ]g :LspDiagNext<CR>
    nnoremap <buffer> K  :LspHover<CR>
    nnoremap <buffer> <leader>rn :LspRename<CR>
    nnoremap <buffer> <leader>ca :LspCodeAction<CR>
    vnoremap <buffer> <leader>fm :LspFormat<CR>
  endfunction


  augroup lsp_config
    au!
    autocmd User LspSetup call LspOptionsSet(lspOpts)
    autocmd User LspSetup call LspAddServer(lspServers)
    autocmd User LspAttached call OnLspAttached()
  augroup END
endif

" }}}


" Finish: ----------------------------------------------------------------- {{{

finish

" }}}





---

## Vim Practice Notes

0. jk                          : Escape from Insert Mode
1. <leader>w                   : 敲CTRL-W太费指头, mapping for wincmd is nice. 例如敲 <leader>wL 就能 Move window right
2. Launch .                    : Windows Explorer中打开当前工作目录（linux也适用）
3. Launch %或!start %          : 用Windows上默认应用程序（!start /B %）打开当前文件；Visual Mode下选中目标文件敲 gx 打开 (linux也适用gx)
4. :cd %:h                     : 切到当前文件所在目录，用<leader>cd更容易；CD %:h切换ProiectDir为当前文件目录；
5. :CD!                        : Seek ProjectDir that contains current file; CD切换当前目录到ProjectDir；
6. :on                         : Command would close all windows but the current one, see ":h only"
7. :q或<leader>wq              : 关闭当前window.
8. winid+<leader>ww            : 敲winid(显示在状态栏右下角)再敲<leader>ww可以快速跳到目标window
9. <F2>/<leader><F2>           : 敲 <F2> 保存当前会话到磁盘，可先敲 <leader><F2> 命名会话。
10. :Find/Find!/Finda          : search target file
11. :Grep/Grep!/Grepa          : search target content; 'Grep content %' searchs content from current file
12. :Go                        : Going to run vimscript of line ranges.
13. <space><enter>             : Execute the visual selection (Visual Mode) as a shell command
14. <leader>ai                 : 呼出AIChat, nnoremap <leader>ai :AIChat <space> <space>和vnoremap <leader>ai :AIChat<space><space>
15. :edit <C-R><C-F>           : 编辑或新建文件；文件fullpath可以来自<C-R><C-F>（光标下textobject）给出的文件路径；<C-R><C-F>也可以获取netrw中光标下路径
16. gf 或 gF                   : go to file under the cursor (file name is checked with &isfname option)
17. :Red ol 或 :Recent         : Red重定向Command输出到窗口；组合Red ol列出recent files之后进一步搜索目标文件，敲入gf就可以打开；
18. <leader>gb                 : 根据光标下 <cWORD>（使用 `<leader>L` 列出的已打开 buffer 列表）切换 buffer 到当前window；
19. <Tab>f                     : to get a completation of file name under Insert Mode
20. g; 或 g,                   : jump to [count] older/newer position in change 1ist, which is different of CTRL-O/CTRL-i.
21. :marks                     : show all marks. Jumping with marks ('A and 'a; uppercase marks are valid between files; lowercase marks are valid within one file)
22. "<reg><leader>mm           : MACRO Recorder，把寄存器中的宏转换成一个给寄存器赋值的语句，以实现持久化保存该宏。
23. :earlier 1m or 5m          : undo, to the old text state about 1or5 minute before.
24. :Git stash push <cfile>    : to stash the file under cursor, based on plugin 'tpope/vim-fugitive'
25. :Fmt %#X                   : format text based on format string like printf style.
26. <C-E>                      : under Insert Mode, eval expr in register (@") and put result at cursor position
27. gv"vy                      : yank previous selection (previous area in Visual Mode) with register v.
28. :r !tree %:h               : 引用命令输出；外部命令tree输出当前文件所在目录下子目录（树形结构）
29. :g或:global                : 对于满足pattern的行执行命令cmd，`:g/{pattern}/{cmd}`, 例如： :g/pattern/normal! nQ
30. <leader>df                 : 反转当前窗口的差异对比状态，即切换  :diffthis / :diffoff
31. M/H/L                      : 快速移动光标到窗口所显示内容的中部/头部/底部
32. <leader>e或e %:h或:Explore : 浏览当前文件所在目录。tip: 敲击命令 :e %:p 之后敲 <tab> 键可以自动扩展 %:p 到完整目录
33. <leader>r或:Rexplore       : (netrw) 支持回到目录Explore窗口或从netrw的Explore窗口返回之前buffer。tip: Neovim可用 CTRL-^ 像切换 alternate-file 一样返回。
34. <leader>l或直接敲:Lexplore : (netrw) 支持Toggle左侧Explore窗口；敲I隐藏banner,小i变换显示方式,小r是排序,小o新窗口打开文件,大O是Obtain远端文件,回车也是打开文件。
35. MOVE MOVE                  : 使用 hijk 或 count +p（空行隔开的段落）或 w（单词）以及 E/e/B/b 移动光标靠近目标 Text Object
36. MOVE FAST  : f/F/t/T +目标字符或附近的容易字符快速到达目标或附近，然后hijk移动到目标；如果有重复字符导致f/F/t/T还没有靠近目标，则使用;/,重复上一次f/F/t/T以快速靠近目标。
37. y.         : yank full path of file in current buffer, and full path of file under the cursor in netrw window
38. <leader>yl : yank file relative path with line number of cursor
39. za         : 常规模式下敲zi键来开关光标行所在行的折叠（注：zR 展开所有折叠，zM 关闭所有折叠）


**Regexp in Vim:**
Vim 有自己独特的正则语法风格，既不是 POSIX，也不是 PCRE。但它支持两种正则模式:

- “Magic” 模式（默认）：需要给很多字符加反斜杠（如 \+，\?和\(）；比较繁琐，历史遗留风格。
- “Very Magic” 模式（\v）：更接近 PCRE 风格。无需给大多数元字符加反斜杠（比如直接写+，?，|，(，)）

所以说，Vim 的正则是自成一派的，但开启 \v 后可写出更接近现代风格的表达式。所以，如果熟悉python或Javascript的正则，则推荐开启 Very Magic 模式。


**PlantUml: generate diagram with plantuml.jar?**

```vim
command! -range Puml exec 'normal! gv"vy' | bo new | setl bt=nofile bh=wipe nobl nowrap nospell nolist nu | exec 'normal! "vP' |
          \ exec '%!java -jar '.'/path/to/tools/plantuml.jar -v -tsvg -pipe > #<-diagram.svg'
```

**Jump with CTRL-o/CTRL-i**
This jump is based on jumplist (see :jumps). `CTRL-o` jump to an older position, and `CTRL-i`(or <tab>) brings you
to a newer position. The mnemonic would be O = OUT, I = IN => Ctrl-O brings you out, Ctrl-I brings you in. If every
jump likes going through a door, that is. NOTE: set jumpoptions+=stack to use stack-based jumps is better than classic one.


**Using `:cdo` in Quickfix**
When you want to execute command on every item in the quickfix list, you can use `:cdo s/{pattern}/{replacement} | update`
for replacing and saving.


**spell: Misspellings**

- Navigate between spelling mistakes with ]s and [s in Normal Mode.
- To fix a misspelling, put your cursor over the word and type z= to see a list of suggested replacements

Select the First Suggestion
You may as well try `1z=` to select the first suggestion.

How to repeat fixes? By repeating "z="?
If you made a good fix with z=, you can repeat that replacement for all matches of the replaced word in the
current window: `:spellrepall` or `:spellr`

- Teach Vim Words it Doesn’t Know! Put cursor over the word and type zg.

To undo this action use zw, which comments out the line in the dictionary file. You can
also remove the entry by hand from the spell file (defined by :set spf?). Good practice:

```vim
if &spell
  let &spf = 'path/to/spell.'.&encoding.'.add'
  " Easy to open the word list file
  nnoremap <leader>vz :exec 'vs' &spf<CR>
endif
```



## Useful Plugins


**Fuzzy Find toolkit**

 - Plug 'junegunn/fzf'
 - Plug 'junegunn/fzf.vim'

Settings of [fzf](https://github.com/junegunn/fzf)

```vim
if isdirectory(PackHome().'/fzf')
  let g:fzf_command_prefix = 'Fz'
  command! -bang FzDiffs call fzf#vim#files(ProjectDir(), {'sink': 'diffsplit'}, <bang>0)
  if has('popupwin')
      let g:fzf_layout={'window':{'width':0.9, 'height':0.6, 'border':'rounded', 'highlight':'Question'}}
  endif
  if executable('fzf') && !exists('g:loaded_fzf')
      let fzf_script_needed = expand($HOME).'/.fzf/plugin/fzf.vim'
      if filereadable(fzf_script_needed)
          exec 'source '.fzf_script_needed
      endif
  endif
  command! -bang Fd  call fzf#vim#files(ProjectDir(), fzf#vim#with_preview({'source':'rg --files                      --follow'}), <bang>0)
  command! -bang Fda call fzf#vim#files(ProjectDir(), fzf#vim#with_preview({'source':'rg --files --no-ignore --hidden --follow'}), <bang>0)
  command! -nargs=? -bang Rg  CD | call fzf#vim#grep('rg      --column --line-number --no-heading --color=always --smart-case -- '.fzf#shellescape(<q-args>), fzf#vim#with_preview(), <bang>0)
  command! -nargs=? -bang Rga CD | call fzf#vim#grep('rg -uuu --column --line-number --no-heading --color=always --smart-case -- '.fzf#shellescape(<q-args>), fzf#vim#with_preview(), <bang>0)
  command! -bang Fb FzBuffers
  nmap <leader><tab> <plug>(fzf-maps-n)
  xmap <leader><tab> <plug>(fzf-maps-x)
  omap <leader><tab> <plug>(fzf-maps-o)
endif
```

**Jumping with Tags**

Tags are entities that appear in "tags" files. And "tags" file should be generated by tagging system.
The following plugins integrated the tagging system of "gtags" or "cscope" can be easy to use the system.

 - Plug 'ludovicchabant/vim-gutentags'
 - Plug 'skywind3000/gutentags_plus'

Settings of plugins are as following:

```vim
if isdirectory(PackHome().'/vim-gutentags')
  let g:gutentags_project_root = g:this_project.markers
  let g:gutentags_add_default_project_roots = 0
  let g:gutentags_modules = []
  if executable('ctags')
      let g:gutentags_modules += ['ctags']
  endif
  if executable('gtags') && executable('gtags-cscope')
      let g:gutentags_modules += ['gtags_cscope']
  endif
  let g:gutentags_ctags_tagfile = '.cache/.tags'
  let g:gutentags_gtags_dbpath = '.cache/tags'
  let g:gutentags_ctags_extra_args = ['--fields=+niazS', '--extra=+q']
  let g:gutentags_ctags_extra_args += ['--c-kinds=+px']
  let g:gutentags_ctags_extra_args += ['--c++-kinds=+px']
  let g:gutentags_ctags_extra_args += ['--output-format=e-ctags']
  let g:gutentags_auto_add_gtags_cscope = 0
  let g:gutentags_define_advanced_commands = 1
  let g:gutentags_plus_switch = 1
endif
```


## Trouble shooting

1. Which one is making vim slow?

Startup slowly? Trace the log with `vim --startuptime vim-startup.log`
For specific slow action, trace with:

  ```vim
  :profile start profile.log
  :profile func *
  :profile file *
  " At this point do slow actions
  :profile pause
  :noautocmd qall!
  ```
Ref:
  * [vimscript debugging](https://stackoverflow.com/questions/12213597/how-to-see-which-plugins-are-making-vim-slow)


2. Performance of a function calling?

Easy performance testing with reltime() of vimscript

```vim
CD
let g:time_start = reltime()
call Tst_BarMethod()
echomsg "Elapsed time: " reltimefloat(reltime(g:time_start)) "seconds."
```


3. Why does vim expand wildcards? I want disable it!

Example, searching content of "%lu", use `:Grep %lu ./` instead of `:Grep %lu`

4. How can I insert invisible keys into the MACRO key sequence?

Press CTRL-V and then press invisible keys to input.
Try press: CTRL-V and Enter
You would get  of <CR>, and it is a \r in C string.

5. How can I switch header file and cpp implementation file quickly?

```vim
:e %<.cpp
:e %<.h
:e %:r.h
:e %:r.cpp
```

**special modifiers**
for example:
:e %:p:h

- % 当前完整的文件名
- %:h 文件名的头部，即文件目录。例如 ../path/test.c 就会为 ../path
- %:t 文件名的尾部。例如 ../path/test.c 就会为 test.c
- %:r 无扩展名的文件名。例如 ../path/test 就会成为 test
- %:e 扩展名

6. job_start / jobstart 应该“多次回调/及时回调”？Or 持续缓冲直到 Job 完成一次性回调？

看场景：因为 Job 最终一次回调的方法不能及时呈现命令的输出信息。
job_start / jobstart 的持续“多次回调”输出7万行到buffer需要53s。
而后者 nvim 不足1s！因为 nvim 的 jobstart 进行“多次回调”时也会使用缓冲机制。

```vim
" Tsting
call QuickfixJob('Tsting', 'git --no-pager log -L1,'.line('$').':'.expand('%:p:.'), getcwd(), {'efm': '%m'})
```

实验和比对实现代码，根本原因是vim的channel是按行调用回调函数，nvim的channel是遇到eof或临时缓存满时调用一次回调函数。
所以，实验发现同样的业务逻辑和回调数据量，vim中的回调的被调用了7万次，而nvim中被回调7次。
```txt
vim repo: src\channel.c (2707)
static void invoke_one_time_callback( channel_T   *channel, cbq_T          *cbhead, cbq_T             *item, typval_T    *argv)
nvim repo: src\nvim\channel.c (730)
void channel_reader_callbacks(Channel *chan, CallbackReader *reader)
```

