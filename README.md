# dotfiles.helix

> Helix config in the damin palette (`#98ABCC` blue / `#E890B0` pink), transparent background. Same two-color collapse as [`miniex/dotfiles.nvim`](https://github.com/miniex/dotfiles.nvim), so both editors highlight identically. Pairs with [`miniex/dotfiles.tmux`](https://github.com/miniex/dotfiles.tmux), [`miniex/dotfiles.kitty`](https://github.com/miniex/dotfiles.kitty), [`miniex/btop-theme-damin`](https://github.com/miniex/btop-theme-damin), and [`miniex/fish-theme-damin`](https://github.com/miniex/fish-theme-damin).

## Preview

```
   1  // a comment                        ← overlay2, italic
   2  use std::collections::HashMap;      ← namespace yellow · type yellow
   3
   4  pub struct Config { name: String }  ← keyword pink · type yellow
   5
   6  fn main() {                         ← function blue
   7      let greeting = "hello";         ← string green
   8  }
      ✿ nor                    ❥ 1:1     ← blue resting, pink typing
```

## Palette

The theme is catppuccin mocha with the **damin collapse** — the same `color_overrides` `dotfiles.nvim` applies:

| Mocha family                         | Collapses to        |
|--------------------------------------|---------------------|
| `blue` `sapphire` `sky` `teal`       | `#98ABCC` — cool    |
| `pink` `flamingo` `mauve` `rosewater`| `#E890B0` — warm    |

Every other mocha tone is left alone, so syntax still separates by hue — yellow types, green strings, peach constants, red builtins, maroon parameters. The collapse only spends the two damin accents.

| Role                          | Color     |
|-------------------------------|-----------|
| Blue (cool, resting)          | `#98ABCC` |
| Pink (warm, active)           | `#E890B0` |
| Mid (blue→pink midpoint)      | `#C09DBE` |
| Dim blue (inactive tabs)      | `#6E7A95` |
| Dim pink (secondary cursors)  | `#A3677D` |
| Git add (mint)                | `#A8DBB6` |
| Git delete (rose)             | `#D8788C` |
| Indent guide                  | `#6a5260` |
| Ink on accent backgrounds     | `#1e1e1e` |

## Install

**One-liner:**

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/miniex/dotfiles.helix/main/install.sh)"
```

Clones into `~/.config/helix/`, backing up anything already there. Survives `curl | sh` — no prompt on stdin loss.

**Manual:**

```bash
git clone --depth 1 https://github.com/miniex/dotfiles.helix.git ~/.config/helix
```

**Theme only**, if you keep your own config:

```bash
mkdir -p ~/.config/helix/themes
curl -fsSL https://raw.githubusercontent.com/miniex/dotfiles.helix/main/themes/damin.toml \
  -o ~/.config/helix/themes/damin.toml
```

Then set `theme = "damin"` in `~/.config/helix/config.toml`. Note that `color-modes = true` is what routes the mode through the theme's `ui.statusline.*` entries — without it the mode indicator stays one color.

## Transparent background

Every `bg` is omitted, so the terminal shows through. **Set your terminal background to `#1e1e1e`** — the damin neutral dark that tmux and btop already assume. The only painted backgrounds are the ones that *mark* something: cursor, selection, menu selection, cursorline.

## Highlights

- **The cursor rides the load arc** — blue at rest, pink while typing, following the same cool→warm = calm→active rule as btop's gradient and `dotfiles.nvim`'s lualine mode map. Secondary (multi-)cursors take the dim end of each family.

  This is why `cursor-shape` is `block` in every mode. Helix only paints the cursor itself for `block` — `bar` and `underline` hand it to the terminal, which draws it in the terminal's own cursor color and ignores `ui.cursor.primary.*` completely. Shape or color, not both; damin picks color. Swap them back in `config.toml` if you'd rather have the shapes.
- **Statusline is text-on-transparent** — no filled mode blocks; the mode is carried by fg alone, with `✿ nor` / `✿ ins` / `✎ sel` echoing lualine's glyphs and tmux's status bar.
- **Diagnostics drift by hue, not a third color** — pink warns, blue informs. No reds or yellows, matching `dotfiles.nvim`'s sign overrides and btop's palette. Since error and warning are both pink, the underline separates them: **curl** for errors, **dotted** for warnings.
- **Selection stays neutral** — helix selects on every movement, so the accent would never turn off. Primary selection lifts one step to separate it from the rest.
- **Pink borders** — splits and popups pick up `ui.window`, the same pink `dotfiles.nvim` uses for `WinSeparator` / `FloatBorder` and tmux for its active pane and popup borders.
- **Git in mint / rose / pink** — `diff.plus` / `diff.minus` / `diff.delta` mirror the GitSigns overrides rather than mocha's green/red/blue.

## File tree icons

Helix has a file explorer (`file_explorer`, on `<space>e` by default), but **it cannot show nerdfont icons** — helix has no icon support at all as of `25.07.1`. Verified against this install:

```console
$ printf 'icons = "nerdfont"\n' >> config.toml && hx --health
Configuration file malformed
unknown field `icons`, expected one of `theme`, `keys`, `editor`
```

There is no `runtime/icons/` directory and no icon field under `[editor]` either. Icon support has been open upstream since 2022 as [helix#2869](https://github.com/helix-editor/helix/pull/2869) and is not merged. Nothing in a theme or config file can turn it on — it needs the feature to land first, or a patched build.

## Companion repos

- [dotfiles.nvim](https://github.com/miniex/dotfiles.nvim) — Neovim config (the palette's source of truth)
- [dotfiles.tmux](https://github.com/miniex/dotfiles.tmux) — tmux config
- [dotfiles.kitty](https://github.com/miniex/dotfiles.kitty) — kitty terminal config
- [btop-theme-damin](https://github.com/miniex/btop-theme-damin) — btop theme
- [fish-theme-damin](https://github.com/miniex/fish-theme-damin) — fish prompt

## Contributing

Personal dotfiles — outside contributions are not accepted. Fork instead. Bug reports for the published behavior are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 Han Damin.
