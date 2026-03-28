# Mushan Yazi Flavor

A custom Yazi flavor inspired by the lsd color configuration, using traditional terminal color codes for a classic Unix aesthetic.

## Colors

This flavor uses traditional terminal colors inspired by lsd configuration:

- **Read Permission**: #00ff00 (Green) - for readable files
- **Write Permission**: #ffff00 (Yellow) - for writable files  
- **Execute Permission**: #ff0000 (Red) - for executable files
- **Directory**: #79e5d5 (Cyan) - for folders
- **Symlink**: #00ffff (Cyan) - for symbolic links
- **Current Directory**: #00ff00 (Green) - for cwd display
- **Borders/Active**: #79e5d5 (Cyan) - for UI elements
- **Hover/Selection**: #00ffff (Cyan) - for interactive elements

## Color Mapping from lsd

The theme maps your lsd colors.yaml configuration:
- `dark_green` → #00ff00 (read, new files)
- `dark_yellow` → #ffff00 (write, modified files) 
- `dark_red` → #ff0000 (exec, deleted files)
- `dark_cyan` → #00ffff (links, permissions)
- `cyan` → #79e5d5 (context, directory colors)

## Installation

1. Place this theme in `~/.config/yazi/flavors/mushan.yazi/`
2. Add the flavor to your `yazi.toml` configuration:

```toml
[flavor]
use = "mushan"
```

## Features

- Consistent with lsd color scheme
- Traditional Unix terminal aesthetic
- High contrast for clear visibility
- Permission-based coloring following lsd conventions
- Optimized for dark terminal backgrounds