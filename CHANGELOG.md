**DROPPED: This changelog has dropped**

# 2026-1-21

## Features

- Add draft paper in keymap `<leader>dp`

# 2026-1-20

## Features

- Add and optimize lualine, floaterm and nvim-tree.
- User-defined commands: `GitPush`
- Adjust code structure
- Show absolute path, lsp infomation and character numbers for visual mode in lualine
- Add `shellcheck` by `ale` for `bash` script.

## Bug Fixes

- Remove `nvim-treesitter` for `bash` cause error when combine with `shellcheck`

# 2025-12-14

## Bug Fixes

- The first startup gets stuck on Windows 11 due to orgmode

# 2025-10-21

## Features

- Remove nvim-dap-ui
- Optimize lazy loading for some plugins by lazy.nvim

## Bug Fixes

- Fix issues about ipython REPL in iron.nvim

# 2025-10-10

## Features

- Add LSP support for pwsh

# 2025-10-07

## Bug Fixes

- Fix error in treesitter.nvim
- Fix a bug where nvim-hlslens was not showing

## Features

- Add custom decorator in nvim-tree

# 2025-10-05

## Bug Fixes

- Fix persistence error when use 'ql'
- Fix editorconfig error in initing for project

## Features

- Add nvim-notify to replace vim.notify

# 2025-09-30

## Bug Fixes

- Fix nvim-treesitter slowness in large files.

# 2025-09-26

## Features

- Enable more LSP
- Add vsplit in telescope

# 2025-09-25

## Features

- Migrate plugins from vim-plug to lazy.nvim
- Deprecate bufferline due to unexpected errors
- Add LazyDev plugin to enhance Lua LSP
- Add orgmode for TODO management
- Add markdown preview plugin
- Add conform.nvim for code formatting

# 2025-09-18

## Bug Fixes

- Fix beacon.nvim error caused by distant.nvim
- Fix colorful-winsep error caused by distant.nvim
