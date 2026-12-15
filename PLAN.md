# Plan: Neovim from scratch

## Workflow

- check the @CLAUDE.md
- New keymaps exist: `verbose map <key>`
- Dont build test proyects or drive the UI. I check the behavior myself after `ZR`.

## 0. Prerequisites

### 0.1 neovim

- Neovim 0.13 or newer
- the config relies on build-ins that landed on 0.12 and 0.13 versions
- `vim.pack`,`vim.lsp.enable`,and the ui2 message UI.

### 0.2 CLI Tools

- `git`: `vim.pack` clones plugins with it.
- `tree-sitter` CLI and a C compliler: `nvim-treesitter`'s main banch builds parsers locally.
- `curl` and `tar`: parser and blink.cmp binary downloads.
- Node.js + npm: `Mason` installs most languaje servers through npm.
- `ripgrep` and `fd`: back the text search and the file finder.
- `lazygit` and `git-delta`: the git UI and its diff renderer.

### 0.3 Font

- A Nerf Font, JetBrainsMono Nerd Font.
- Icons appear in the tabline, statusline, completion menu, and file explorer, so a plain font show boxes

### 0.4 Git

- the config folder is a git repository
- `.gitignore` lists `nvim-pack-lock.json`

## 1. Fundation

### 1.1 Layout

- `~/.config/nvim`: the config root folder
  \-`init.lua`: enables `vim.leader` for faster startups, then requires these files directly, in order:
  1. `.aldojimenezw.utils`, asigned to the global `aldojimenezw`
  2. `aldojimenezw.config.options`, `.keymaps`,`.autocmds`, `.commans`, `.workarounds`
  3. `aldojimenezw.plugins`
- `lua/aldojimenezw/`: my config lives here
  - `utils`: shared helpers
    - `init.lua`: returns a table or helper modules, empty for now. Later steps add modules like `utils/editor.lua`, exposed as `editor`.
    - `config/`: plain Neovim settings, one file per name above
    - `plugins/`
      - `init.lua` will install every plugin in one `vim.pack.add` call, then require each group file
      - each plugin group gets its own file nxt to it later(e.g., `ui.lua`), wich configures its plugins with `require("<plugin>").setup({ ... })`.
      - `keymaps.lua`: every keymap that uses a plugin, required last so all plugins are set up first. Group Files hold no keymaps.
- Lua files are indented with tabs, foramatted by stylua with its defaults.

### 1.2 Leader And basics

- Leader and local leader are **Space**.
- Mouse is **off**. keyboad-only.
- Clipboard is `unnamedplus`, so yank and paste go trought the system clipboard. check if this works on my setup.
- Indent is **2 spaces**: `tabstops`, `shiftwidth`, and `softtabstop` are all **2**, with `expandtab` and `smartindent` **on**.
  - `-` counts ans part of a word, so `foo-bar` is one word.
    - Fits CSS classes on kebab-case names.

### 1.3 Look of the buffer

- ** Hybrid** line numbers: `number` + `relativenumber` **on**, so the cursosr line show its real number.
- `cursorline`: **on**. No wrap, `scrolloff` **10**, `sidescrolloff` **0**.
- `signcolumn` **always on**.
  - text doesnt jump when git or diagnostic marks appear.
  - `cmdheight` **0** and one global statusline (`lasstsatus` **3**).
    - Maximizes vertical space.
  - **Rounded** borders on every float (`winboerder`).
    -Pop menu: at most **10** rows, slightly see-through (`pumheight` **10**, `pumblend` **10**).
  - Matching breakets flash briefly (`showmatch` **on**, `matchtime` **2**).
    \-`tittle` **on**, so the terminal tab shows the file name.
    -Diagonal `/` fill in empty diff areas.

### 1.4 Search, files, undo

- `ignorecase` + `smartcase` **on**: case-insensitive until a capital letter is typed.
- `path` adds `**`, so `:find` searches subfolders.
- `:` completion: `wildmode` is `ongest:full`, `full`, `wildignore` skips `*/node_modules/*`,`*.o`,`*obj`,`*.pyc`,`*.class`,`*.jar`.
- `swapfile` and `writebackup` **off**. Persistent undo (`undofile` **on**) lives in `~/.cache/nvim/undodir`.
  - undo survives closing the file. wsap files only get in the way.
- Snappier timing: ` updatetime` **300**, `timeoutlen` **500**, `ttimeoutlen` **0**.
  - Faster CursorHold events, anda key seqences resolve without lag.

### 1.5 Slipts and folds

    - New splits open **below** and to the **right**.
    - Folds come from **treesitter**, with `foldlevel` **99**.
      - Everything start unfolded, and folds can still be closed by syntax.

### 1.6 Messages

    - Neovim experimental ui2 handles messages. Turn it on at the end of `config/options.lua`.
      -Short messages: corner popup up to **30%** of the screen tall, gone after **5 seconds**.
      - Long output (errors, listing like `:ls`, `:verbose`, shell comands and their output, progress): a scrollable pager up to **half** the screen.
      - Search count, search pattern, completion, `:` completion list, and confirm prompts stay in the command line.
      - Output of a commandd I type goes to the command line too, whatever it kind. It expands over the bottom of the screen until the next key, and `Enter` moves it to the pager.
      - tiny-cmdline.nvim shows the `:` command line as a floating box centered left to right, **20%** from the top. It's set up in `plugins/ui.lua`.
        - With `cmdheiht` 0 the command line needs somewhere to appear, and near the top is where the eyes already are.

### 1.7 Autocmds

    - Yanked text flashes briefly.
    - Only the active window shows the cursorline.

### 1.8 Core Keymaps

| Keys                                | Action                                                                 | Notes                                               |
| ----------------------------------- | ---------------------------------------------------------------------- | --------------------------------------------------- |
| `x`                                 | Deletex without coping                                                 |                                                     |
| `<leader>d`,`<leader>c`,`<leader>p` | Delete,change and paste without touching the yank register             | the yanked text stays safe while editing around it. |
| `dw`                                | Delete the word backwards without copying                              |                                                     |
| `+` / `-`                           | increment and decrement numbers                                        |                                                     |
| `<C-a>`                             | Selects all                                                            |                                                     |
| `te`                                | opens a new tab                                                        |                                                     |
| `Tab` / `Shift-Tab`                 | cycle tabs                                                             |                                                     |
| `ss` / `sv`                         | Split                                                                  | Short, home-row window control                      |
| `sh` `sj` `sk` `sl`                 | Move beween windows                                                    | Short, Home-row window control                      |
| `<C-m>`                             | Jumps forward in the jump list                                         |                                                     |
| `<leader>o` / `<leader>O`           | Open a line below or aboce without continuing a comment (`o<Esc>i^Da`) |                                                     |

### 1.9 Close hidden buffers

- `<leader>bd` closes every hidden buffer, except unsaved ones.

## 2. Look & feel

### 2.1 Colorscheme

- Nord coloscheme, **transparent** background.

### 2.2 Icons

- mini.icons, also mocking nvim-web-devicons.
  - one icon source for every plugin.

### 2.3 Tabline

- Custom tabline in `utils/tabline.lua`, shown only when there are **2** or more tabls.
- Each Tab shows the active window's file name with its icon, padded with **3** spaces, between slanted separators. Both edges slant outward going down so each tab is a trapezoid, wider at the bottom, like:
  - tab-style
  - Active tab: bold **base02** text on **yellow**. Inactive: **base0** on **base02**, from the _nord_ palette. the icon takes the tab's tet color.
  - The separators take the tab's color on a transparent background, and so does the empty area after the last tab.
- Names longer than **2** characters are cut to **17** oplus `...` Unsaved tabs show `[+]`before the icon.
- terminal show `[Terminal]` end empty buffers `[No Name]`, with no icon.

### 2.4 Statusline

- lualine, one global bar, theme `auto`.
  - a: mode
  - b: git branch
  - c: project root name(only when it differes from cwd), filetype icon, pritty file path
  - x: macro recording register, diagnostics, git diff counts
  - y: progress
  - z: line:column
- the project root is found by searching upward for `.git`, `lua`, `package.json`, `Makefile`, `Cargo.toml`, `go.mod`, or `pyproject.toml`
- Refreshes on cursor move and maro start/stop.
  - The recording indicator replaces the hidden comand line.

### 2.5 Windows labels

- incline.nvim shows a filename tag with an icon on the top-right corner of each window, plus `[+]` when unsaved.
  - With a singel global statusline, each split still needs to say which file it holds.
- tha tag hides when the cursor reaches its line.

### 2.6 Snacks

- snacks.nvim provides notifier, indent guides, status column, and word highlighting.
  - I'll turn on more of it in later steps, like the picker and the lazygit integration.
- Words: the word under the cursor is highlighted everywhere. `]]` / `[[` jump between ocurrences.
- Smooth scroll is **off**.
  - Scrolling should feel instant.

## 3 Navigating

### 3.1 Picker

- snacks.nvim picker.

| Keys | Action                             | Notes                                                                  |
| ---- | ---------------------------------- | ---------------------------------------------------------------------- |
| `;f` | Finds files, including hidden ones | dotfiles like `.github/` and `.env.example` are part of real projects. |
| `;r` | Live-greps, including hidden files | the yanked text stays safe while editing around it.                    |
| `;;` | reopens the last picker            |                                                                        |
| `\\` | Lists open buffers                 | Jumps to a window that already shows the buffer.                       |
| `;e` | Lists diagnostics                  |                                                                        |
| `;n` | Shows notification history         |                                                                        |
| `;h` | Lists git hunks                    |                                                                        |

### 3.2 File explorer

- oil.nvim reaplaces netrw and shows hidden files.
  - the directory is a buffer, so renaming, moving, and deleting files is plain text editing followed by `:w`.
- Columns: icon, permissins, size, modified time.
- renaming a file asks the lsp to update imports and saves thoso edits automatically.
- in the tabline (2.3), an oil tab shows its directory (`~/foo`) with no icon. Paths longer than **20** charaters are cut from the left to ... plus the last **17**.

| Keys | Action                                            | Notes                                               |
| ---- | ------------------------------------------------- | --------------------------------------------------- |
| `sf` | Opens oil as a centered float with a live preview | At most **200** columns wide, with rounded corners. |
| `h`  | Goes to the parent directory                      |                                                     |
| `q`  | closes oil                                        |                                                     |

## 4. Syntax

### 4.1 Treesitter

- nvim-treesitter, main branch.
- Ensure 38 parsers: astro, bash, c, cmake, ccpp, css, diff, fish, gitignore, go, grephql, html, http, java, javescript, typescript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, php, printf, python, query, regex, rust, scss, sql svelte, toml, tsx, vim, vimdoc, xml, yaml.
- A FileType autocmd starts highlighting and Treesitter indent whenever a parser exists.
- `:TSUpdate` runs on `PackChanged` event.
  - Parsers stay in sync with the plugin version.

### 4.2 Small highlights

- todo-comments.nvim highlights `TODO`, `FIXME`, and the like, with defaults.
- nvim-highlights-colors paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. Tailwind is off.
  - Neovim's LSP document colors are turned off, so colors aren't painted twice.

## 5. Code smarts

### 5.1 Laguage servers

- Mason + mason-tool-installer install on start, never auto-update:
  - Servers: lua-language-server, vtsls, eslint-lsp, oxlint, tailwindcss-language-server, css-lsp, rust-analyzer, copilot-language-server
  - Formatters: prettier, prettierd, oximt, stylua, shfmt
- nvim-lspconfig supplies defaults. servers are turned on with `vim.lsp.enable`: eslint, oxlint, lua_ls, cssls, vtsls, tailwindcss, rust_analyzer.
- Every server gets file-rename support (`didRename`/`willRename`)

### 5.2 Diagnostics look

- Underlined, not updated while typing, sorted by severity.
- inline text: `message`, with the source only when there are several.
- gutter icons come from the shared icon set.

### 5.3 Per-server settings

- Per-server settings live in `after/lsp/<name>.lua`.
  - Neovim 0.13 meres these automatically, so there's no setup boilerplace.
- vtsls:
  - Uses the workspace TypeScript and updates imports on file move.
  - Server-side fuzzy matching and function-call completion.
  - Inlay hints are short: no variable types, **30** characters max.
- lua_l: knows the Neovim runtime, shows param-type hints, silences a few noisy checks.
- cssls: ignores empty rules.
- oxlint: start ith `oxlint --lsp`.

### 5.4 Completion

- blink.cmp version `^1`, `enter` preset: Enter accepts.
- Every language server from 5.1 also gets blink.cmp's completion capabilities.
- Auto-brackets after functions. Docs pop up after **200ms**.
- menu items are colorized by Treesitter, with kind icons from the shared icon set.
- Ghost text is **off**.
  - Copilot already shows inine suggestions, and two ghost text would clash.
- In the command line, the menu opens by itself for `:` comands only with nothing preselected.

### 5.5 Pairs

- mini.pairs with defaults, in insert and command mode.

### 5.6 Formatting

- conform.vim formats on save with a **1000ms** timeout, falling back to the LSP.
- Web files (js, ts, jsx, tsx, json, css, scss, less, html, markdown, mdx, yaml): oxfmt, then prettierd, then prettier, using the first avaliable.
  - oxfmt runs only when the project has an oxfmt config, like `.oxfmtrc.json` or a Vite+ `vite.config.ts`, so projects using prittier keep their own formatter.
- lua: stylua. sh: shfmt. fish: fish_indent.
- `:ToggleFormatter` turns format-on-save off or back on for the current buffer, with a notification. the command lives in `config/commands.lua`

### 5.7 LSP keymaps

| Keys                    | Action                                                                             |
| ----------------------- | ---------------------------------------------------------------------------------- |
| `gd`                    | Goes to the definition                                                             |
| `gD`                    | Goes to the declaration                                                            |
| `gy`                    | Goes to the type definition                                                        |
| `gr`                    | Lists references                                                                   |
| `gI`                    | Goes to the source definition in TypeScript, the implementation in other languages |
| `;c`                    | Lists incoming calls                                                               |
| `K`                     | Shows hover docs                                                                   |
| `gK` / `<C-k>` (insert) | Show signature help                                                                |
| `<C-j>`                 | Jumps to the next diagnostic with a float                                          |
| `<leader>ca`            | Shows code actions                                                                 |
| `<leader>cr`            | Renames the symbol                                                                 |
| `<leader>cR`            | Renames the file with import updates                                               |
| `<leader>f`             | Format                                                                             |
| `<leader>cl`            | Shows LSP info                                                                     |

- notes for `gI` keybind: Skips the `.d.ts` to reach the real code.

## 6. Git

### 6.1 Signs and blame

- gitsigns.nvim with defaults.

| Keys         | Action                                                                   |
| ------------ | ------------------------------------------------------------------------ |
| `<leader>gb` | Blames the line                                                          |
| `<leader>gB` | Blames the buffer                                                        |
| `<leader>go` | Opens the file as of the commit that last touched the line, in a new tab |
| `<leader>gs` | Stages the buffer, or unstages it if nothing is left to stage            |
| `<leader>gh` | Stages or unstages the hunk                                              |

### 6.2 Diff overlay

- mini.diff from (craftzdog/mini.diff, branch `feat/grouping`).
  - the fork groups changes into whole humks, the way `git diff` shows them.

| Keys         | Action               |
| ------------ | -------------------- |
| `<leader>gd` | touggles the overlay |
| `]c`/ `[c`   | jump between hunks   |

### 6.3 Diff view

- codediff.nvim for side-by-side diffs and history
  - I use codediff when my agent makes a lot of changes in the codebase
- explorer: **tree** view, **50** columns wide, opens file as the cursor moves, shows +/- line stats.
- compact mode: only changes plus **8** context lines, with folds synced across panes.

| Keys         | Action                           |
| ------------ | -------------------------------- |
| `<leader>dv` | touggles the diff view           |
| `<leader>dh` | shows the current file's history |
| `<leader>dH` | Shows the repo history           |

### 6.4 lazygit

-`;g` opens lazygit in a float through snacks.nvim, with the theme synced and the active border in the WarningMsg color.

- Pressing `e` on a file closes lazygit and opens the file in the windows if was lanched from, through `$NVIM` and `nvim --server --remote`.
  - `;g` remembers the current window. `e` quits lazygit, focuses that window with `--remote-send`, then opens the file, so the cursos ends up in the file.
  - Not a new tab and not a nested Neovim. Outside Neovim it just runs `nvim <file>`.
  - the edit command is written in fish syntax.
- Lazygit's own condif lives in `~/.config/lazygit/config.yml`, outside the Neovim config. shancks.nvim loads it together with the synced theme. It Holds:
  - Diffs render with `delta --dark --paging=never --syntex-theme="Nord"`.
  - Mouse events are off and auto-fetch is off.
  - `C` in the files panel commits with commitizen (`git cz`)

## Agentic Coding

### 7.1 Copy paths for agents

| Keys         | Action                                                         | Notes                                           |
| ------------ | -------------------------------------------------------------- | ----------------------------------------------- |
| `<leader>yf` | Copies the current file's path relative to cwd with `#L<line>` | e.g., `lua/aldojimenezw/config/options.lua#L12` |
| `<leader>yp` | Copies the absolute path the same way                          |                                                 |

- Both show the copied text in a notification.
  - Pasing the path into a agent's prompt pionts it at the exact line.

### 7.2 Helper keymaps

| Keys                  | Action                                                                                        | Notes                                                                                                    |
| --------------------- | --------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `<leader>cc` (visual) | Copies the selection as a Markdown code block with `filename="..."` and `line=...` attributes | The same format Inkdrop uses for code-block attrubutes. short language names (`tsx`, `jsx`, `ts`, `js`). |
| `<leader>j`           | opens the project's `package.json` in a centered **80%** float.                               |                                                                                                          |
