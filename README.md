<div align="center">
    <h1>SpecterVim</h1>
    <img src="https://img.shields.io/badge/Made%20with-Lua-1f425f.svg" alt="made-with-lua">
    <img src="https://img.shields.io/badge/Maintained%3F-yes-green.svg" alt="Maintenance">
    <img src="https://img.shields.io/badge/Maintainer-Ky9oss-red" alt="Maintainer">
    <br>
    <br>
    <img src="img/ghost.png" alt="" width="203.5" height="203.5">
    <br>
    <br>
</div>

I am a multi-language programmer who regularly writes and audits code in many different languages (including C/C++, C#, Lua, Python, Shell, PowerShell, Rust, Java, Assembly, and more) across different environments (Linux and Windows). This project is a collection of the useful Neovim features, plugins, configurations, and customized tools I have gradually built up while using Neovim for cross-language and cross-platform development.

## Requirements
- neovim >= 0.12
- Git >= 2.19.0
- luarocks >= 3.13.0
- [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter) >= 0.26.1
- [ctags-lsp](https://github.com/netmute/ctags-lsp) >= 0.11.0
- [jsregexp](https://github.com/kmarius/jsregexp) >= 0.3.1
- [toml.lua](https://github.com/LebJe/toml.lua)
- [tmux](https://github.com/tmux/tmux) (optional)
- a [Nerd Font](https://www.nerdfonts.com/) (optional)

## Installation

### Linux (recommand)

```bash
mv ~/.config/nvim ~/.config/nvim_bak
git clone https://github.com/Ky9oss/SpecterVim ~/.config/nvim
```

### Windows

```ps1

# Stylua encountered an unexpected error when installed via Mason on Windows, so we install it using cargo
cargo install stylua --features luajit

Move-Item -Path "$env:USERPROFILE\AppData\Local\nvim" -Destination "$env:USERPROFILE\AppData\Local\nvim_bak"
git clone https://github.com/Ky9oss/SpecterVim "$env:USERPROFILE\AppData\Local\nvim"
```

---

After that, just open Neovim. All pluggins will be installed automatically.

> If you need a proxy to access Github, you can install [proxychains-ng](https://github.com/rofl0r/proxychains-ng) on linux or [proxychains-windows](https://github.com/shunf4/proxychains-windows) on windows, and use `proxychains -q nvim` to install the plugins.


## Configurations

### Global configuration
In your neovim's config path (Use :lua vim.fn.stdpath("config") to show it), add `.env`:
```txt
# This is used for AssemblyExplorer
SSHSERVER=user@ip
SSHPORT=2222
SSHPASS=xxxx
```

### Project configuration
In your project's root path, add `specterv.toml`: 
```toml
[edit-compile-run]

# Optional: gcc clang make autotools cmake custom
builder = "gcc" 

# Reuqired: builder = "custom"
# Description: 
#   $@ is current file's absolute path
#   $bin is project's bin folder
# Example:
#   custom_command = "gcc $@ -o $bin/hello" 
custom_command = "" 
```
