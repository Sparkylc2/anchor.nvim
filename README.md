# anchor.nvim

Harpoon for directories. Bookmark directories and jump between them in [oil.nvim](https://github.com/stevearc/oil.nvim). Keybindings only activate inside oil buffers.

## Setup

```lua
-- lazy.nvim
{
    "your-username/anchor.nvim",
    dependencies = { "stevearc/oil.nvim" },
    opts = {},
}
```

## Usage

All keybinds are oil-only (buffer-local).

| Key | Action |
|-----|--------|
| `<leader>a` | Add current directory to list |
| `<C-e>` | Toggle menu |
| `<leader>1`–`<leader>9` | Jump to slot N |

The menu is an editable buffer — reorder, delete, or add lines. Saves on `:w`, `q`, or window leave.

## Config

```lua
opts = {
    keys = {
        add = "<leader>a",
        menu = "<C-e>",
        nav_prefix = "<leader>",
    },
    max_slots = 9,
}
```
