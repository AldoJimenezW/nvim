# Neovim config

A personal Neovim 0.13+ config built from scratch: native `vim.pack` for plugins, built-in LSP, and the experimental ui2 message UI. Nord theme, keyboard-only, made for coding alongside AI agents.

## Features

- **Plugins** with the built-in `vim.pack`, no plugin manager
- **LSP** via `vim.lsp.enable` + nvim-lspconfig, servers and formatters installed by Mason
- **Completion** with blink.cmp, **formatting** on save with conform.nvim
- **Treesitter** highlighting, indent and folds (nvim-treesitter `main`)
- **Picker, notifier, indent guides, lazygit** through snacks.nvim
- **File explorer** with oil.nvim (edit the filesystem like a buffer)
- **Git**: gitsigns, mini.diff overlay, codediff.nvim side-by-side diffs, lazygit
- **UI**: ui2 messages, floating command line, lualine, custom tabline, window labels
- **Agent helpers**: copy `path#L12` or a code block with filename and line

## Requirements

| Tool | Why |
| ---- | --- |
| Neovim **0.13+** | `vim.pack`, `vim.lsp.enable`, ui2 |
| `git` | `vim.pack` clones plugins |
| `tree-sitter` CLI **0.26.1+** and a C compiler | building parsers (install with a package manager, not npm) |
| `curl`, `tar` | parser and blink.cmp binary downloads |
| Node.js + npm | Mason installs most language servers with npm |
| `ripgrep`, `fd` | grep and file finder |
| `lazygit`, `delta` | git UI and its diff renderer |
| A [Nerd Font](https://www.nerdfonts.com/) | icons (JetBrainsMono Nerd Font recommended) |
| `commitizen` (optional) | `C` in lazygit commits with `git cz` |

With [mise](https://mise.jdx.dev/), no `sudo` needed:

```sh
mise use -g node@lts tree-sitter@latest lazygit@latest delta@latest
```

## Installation

```sh
# Back up your current config first
mv ~/.config/nvim ~/.config/nvim.bak

git clone https://github.com/AldoJimenezW/nvim.git ~/.config/nvim
nvim
```

On the first start:

1. `vim.pack` asks to install the plugins. Confirm it.
2. nvim-treesitter downloads and builds the parsers in the background.
3. Mason installs the language servers and formatters in the background.

Give it a minute, then restart. Check everything with `:checkhealth`.

### Lazygit config

Lazygit's own config lives outside this repo, in `~/.config/lazygit/config.yml`. snacks.nvim loads it together with the synced Nord theme:

<details>
<summary><code>~/.config/lazygit/config.yml</code></summary>

```yaml
gui:
  mouseEvents: false
git:
  autoFetch: false
  diffRenderers:
    - type: stdinFilter
      name: delta
      colorArg: always
      command: delta --dark --paging=never --syntax-theme="Nord"
os:
  # Inside Neovim: quit lazygit, focus the window ;g was pressed in, open the file there.
  edit: 'if [ -z "$NVIM" ]; then nvim -- {{filename}}; else nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote-send "<Cmd>lua pcall(vim.api.nvim_set_current_win, vim.g.lazygit_origin_win)<CR>" && nvim --server "$NVIM" --remote {{filename}}; fi'
  editAtLine: 'if [ -z "$NVIM" ]; then nvim +{{line}} -- {{filename}}; else nvim --server "$NVIM" --remote-send "q" && nvim --server "$NVIM" --remote-send "<Cmd>lua pcall(vim.api.nvim_set_current_win, vim.g.lazygit_origin_win)<CR>" && nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-send "<Cmd>{{line}}<CR>"; fi'
customCommands:
  - key: C
    context: files
    command: git cz
    description: Commit with commitizen
    output: terminal
```

</details>

## How to use

**Leader is `Space`.** The mouse is off. Run `:verbose map <key>` to see where any key is defined.

### Editing

| Keys | Action |
| ---- | ------ |
| `x` | Delete a character without copying |
| `<leader>d` / `<leader>c` | Delete / change without copying (Normal and Visual) |
| `<leader>p` (Visual) | Paste over the selection, keep the yanked text |
| `dw` | Delete the word backwards without copying |
| `+` / `-` | Increment / decrement a number |
| `<C-a>` | Select all |
| `<leader>o` / `<leader>O` | New line below / above without continuing a comment |
| `<leader>f` | Format the buffer or selection |

Brackets and quotes auto-close in Insert mode and on the command line.

### Windows, tabs and buffers

| Keys | Action |
| ---- | ------ |
| `ss` / `sv` | Split below / right |
| `sh` `sj` `sk` `sl` | Move between windows |
| `te` | New tab |
| `Tab` / `Shift-Tab` | Next / previous tab |
| `<C-m>` | Jump forward in the jump list (`Tab` is taken) |
| `<leader>bd` | Close every hidden buffer, except unsaved ones |

### Find and explore

| Keys | Action |
| ---- | ------ |
| `;f` | Find files (hidden files included) |
| `;r` | Live grep (hidden files included) |
| `;;` | Reopen the last picker |
| `\\` | Open buffers |
| `;e` | Diagnostics |
| `;n` | Notification history |
| `;h` | Git hunks |
| `sf` | File explorer (oil) in a float with preview |
| `<leader>j` | Open the project's `package.json` in a float |

**In oil**, the directory is a buffer: rename, move or delete files by editing the text, then `:w`. `h` goes to the parent folder, `q` closes, `g?` shows all keys.

### Code (LSP)

These work in buffers with a language server attached.

| Keys | Action |
| ---- | ------ |
| `gd` / `gD` / `gy` | Definition / declaration / type definition |
| `gr` | References |
| `gI` | Source definition in TypeScript (skips `.d.ts`), implementation elsewhere |
| `;c` | Incoming calls |
| `K` | Hover docs |
| `gK`, `<C-k>` (Insert) | Signature help |
| `<C-j>` | Next diagnostic, with a float |
| `]]` / `[[` | Next / previous occurrence of the word under the cursor |
| `<leader>ca` | Code actions |
| `<leader>cr` | Rename the symbol |
| `<leader>cR` | Rename the file, updating imports |
| `<leader>cl` | LSP info (`:checkhealth vim.lsp`) |

**Completion** (blink.cmp): `Enter` accepts, `<C-space>` opens the menu, `<C-e>` closes it, `<C-n>` / `<C-p>` move, `Tab` / `Shift-Tab` jump through snippets, `<C-b>` / `<C-f>` scroll the docs.

**Formatting** runs on save. `:ToggleFormatter` turns it off or on for the current buffer.

### Git

| Keys | Action |
| ---- | ------ |
| `;g` | Lazygit in a float |
| `<leader>gb` / `<leader>gB` | Blame the line / the buffer |
| `<leader>go` | Open the file as of the commit that last touched the line, in a new tab |
| `<leader>gs` | Stage the buffer, or unstage it if nothing is left to stage |
| `<leader>gh` | Stage or unstage the hunk |
| `<leader>gd` | Toggle the diff overlay |
| `]c` / `[c` | Next / previous hunk |
| `<leader>dv` | Toggle the side-by-side diff view |
| `<leader>dh` / `<leader>dH` | File history / repo history |

**In lazygit**, `e` on a file closes lazygit and opens the file in the window you came from. `C` in the files panel commits with `git cz`.

**In the diff view**, `]f` / `[f` move between files, `-` stages, `gc` toggles compact mode, `q` closes and `g?` shows all keys. Run `:CodeDiff main...` to compare against a branch.

### Agents

| Keys | Action |
| ---- | ------ |
| `<leader>yf` | Copy `path/to/file.lua#L12` (relative to cwd) |
| `<leader>yp` | Copy the absolute path the same way |
| `<leader>cc` (Visual) | Copy the selection as a Markdown code block with `filename="..."` and `line=...` |

Paste them into an agent's prompt to point it at the exact place.

### Commands

| Command | Action |
| ------- | ------ |
| `:lua vim.pack.update()` | Update plugins (parsers rebuild automatically) |
| `:Mason` | Manage language servers and formatters |
| `:TSUpdate` | Update treesitter parsers |
| `:ToggleFormatter` | Format on save on/off for this buffer |
| `:CodeDiff` | Review working-tree changes |

## Language support

| | Tools |
| --- | --- |
| **Language servers** | lua_ls, vtsls, eslint, oxlint, cssls, tailwindcss, rust_analyzer |
| **Formatters** | oxfmt, prettierd, prettier (web files); stylua (Lua); shfmt (sh); fish_indent (fish) |
| **Parsers** | 38 languages, including TS/JS/TSX, Lua, Rust, Go, Python, CSS, HTML, Markdown |

Web files use the first formatter available. oxfmt only runs in projects that have an oxfmt or Vite+ config, so Prettier projects keep Prettier. Without a formatter, the language server formats.

## Structure

```
~/.config/nvim
├── init.lua                  # load order
├── after/lsp/<server>.lua    # per-server settings, merged by Neovim
└── lua/aldojimenezw/
    ├── utils/                # helpers, global `aldojimenezw` (editor, icons, tabline)
    ├── config/               # plain Neovim: options, keymaps, autocmds, commands
    └── plugins/
        ├── init.lua          # vim.pack.add + load each group
        ├── <group>.lua       # ui, lsp, git, completion... (setup only)
        └── keymaps.lua       # every keymap that uses a plugin
```

Lua is indented with tabs and formatted with stylua defaults.

## Customizing

- **Add a plugin:** add its URL to `vim.pack.add` in `plugins/init.lua`, call its `setup()` in a group file, and put its keymaps in `plugins/keymaps.lua`.
- **Add a language server:** add it to Mason's list and to `vim.lsp.enable` in `plugins/lsp.lua`. Settings go in `after/lsp/<name>.lua`.
- **Add a formatter:** add it to `formatters_by_ft` in `plugins/formatting.lua`.

`nvim-pack-lock.json` is git-ignored, so each machine resolves its own plugin versions.
