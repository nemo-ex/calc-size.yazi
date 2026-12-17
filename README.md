# calc-size.yazi

A lightweight [Yazi](https://yazi-rs.github.io/) plugin to calculate the size of:

- the **hovered** file or directory (when nothing is selected),
- all **selected** items with a directory/file breakdown (when one or more items are selected), or
- the **current working directory** on demand.

Powered directly by Yazi's native `fs.calc_size` API with no external dependencies.

## Features

- **Hovered / Selection aware**: Measures the hovered item when nothing is selected, or totals all selected items with a clear breakdown (e.g. `3 selected (2 dirs, 1 file)`).
- **Explicit CWD mode**: Dedicated `cwd` argument to always measure the current working directory.
- **IEC (1024) & SI (1000) units**: Uses binary units (`KiB`, `MiB`, `GiB`) by default; optionally switch to decimal SI units (`KB`, `MB`, `GB`) globally or per keybinding.
- **Resilient multi-selection**: Skips unreadable items and reports the count instead of failing the entire calculation.

## Requirements

- Yazi `>= 26.8.15`

## Installation

Install with Yazi's package manager:

```sh
ya pkg add nemo-ex/calc-size
```

## Configuration

### Keybindings (`~/.config/yazi/keymap.toml`)

```toml
[[mgr.prepend_keymap]]
on   = [ "i", "i" ]
run  = "plugin calc-size"
desc = "Calculate size of hovered or selected items"

[[mgr.prepend_keymap]]
on   = [ "i", "I" ]
run  = "plugin calc-size -- cwd"
desc = "Calculate size of current directory"

# Optional: always measure the hovered item, ignoring any active selection
# [[mgr.prepend_keymap]]
# on   = [ "i", "h" ]
# run  = "plugin calc-size -- hover"
# desc = "Calculate size of hovered item"
```

### Unit System: IEC (1024) vs SI (1000)

By default, sizes are calculated in base 1024 (`KiB`, `MiB`, `GiB`).

To use base 1000 (`KB`, `MB`, `GB`, matching macOS Finder) globally, add this to `~/.config/yazi/init.lua`:

```lua
require("calc-size"):setup({
	si = true,
})
```

Or override the unit system per keybinding with `--si` or `--iec`:

```toml
[[mgr.prepend_keymap]]
on   = [ "i", "i" ]
run  = "plugin calc-size -- --si"
desc = "Calculate size of hovered or selected items (SI)"

[[mgr.prepend_keymap]]
on   = [ "i", "I" ]
run  = "plugin calc-size -- cwd --iec"
desc = "Calculate size of current directory (IEC)"
```

## License

[MIT](LICENSE)
