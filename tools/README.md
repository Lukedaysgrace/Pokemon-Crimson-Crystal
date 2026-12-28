# Build utilities

These programs compile graphics, compress assets, generate source tables, and
check save-layout compatibility for Crimson Crystal and its save editor.

Build both ROMs with RGBDS 1.0.5 (in `rgbds/`, for Linux and WSL):

```sh
make -j8 pokecrystal.gbc pokecrystal_debug.gbc
```

`make freespace` lists the room left in every ROM bank and in memory, and draws
the banks in `freespace.png` (`free_space.py`).

The Python asset generator in `vs_intro/` requires Pillow. Other Python build
utilities use the standard library or the bundled PNG reader. The save editor
uses PyBoy and PyYAML for its native save verification.
