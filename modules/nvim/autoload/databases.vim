" Drives dadbod-ui's tree, for lua/config/databases.lua. Vimscript because its objects lose their methods in Lua.

" Row of the first line in the tree of this type for this database, or 0
function! s:row(drawer, key, type) abort
  return indexof(a:drawer.content, {_, line -> line.type ==# a:type && line.dbui_db_key_name ==# a:key}) + 1
endfunction

" Open the tree with this database (a name in g:dbs) expanded, and a query window for it
function! databases#open(name) abort
  let key = a:name . '_g:dbs'
  let drawer = db_ui#drawer#get()
  if !empty(drawer)
    " g:dbs is only read at startup, so read it again. Queries already open are kept
    call drawer.dbui.populate_dbs()
  endif
  if exists('t:databases')
    call db_ui#open('')
  else
    call db_ui#open('tab')
    let t:databases = {}
  endif
  let drawer = db_ui#drawer#get()
  call drawer.render()

  let row = s:row(drawer, key, 'db')
  if row == 0
    return
  endif
  call cursor(row, 1)
  if !drawer.dbui.dbs[key].expanded
    call drawer.toggle_line('edit')
  endif
  if empty(drawer.dbui.dbs[key].conn)
    " Could not connect, and dadbod-ui has said why. Close it so that opening it again retries
    let drawer.dbui.dbs[key].expanded = 0
    call drawer.render()
    return
  endif

  " Go back to a query already open for this database, else start one
  for win in range(1, winnr('$'))
    if getbufvar(winbufnr(win), 'dbui_db_key_name') ==# key
      execute win . 'wincmd w'
      return
    endif
  endfor
  " The results on screen are from another database
  pclose
  let buffers = drawer.dbui.dbs[key].buffers
  if !empty(buffers.list)
    let buffers.expanded = 1
    call drawer.render()
  endif
  let row = s:row(drawer, key, empty(buffers.list) ? 'query' : 'buffer')
  if row > 0
    call cursor(row, 1)
    call drawer.toggle_line('edit')
  endif
endfunction
