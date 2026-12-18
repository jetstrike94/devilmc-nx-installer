# dmc4-nx-installer

The web installer of dmc4-nx, the Nintendo Switch port of Devil May Cry 4 (Xbox 360). The page makes the Switch package
from your own copy of the game, in your browser: the shaders from the game's files, the files packed smaller, and the
port's NRO, in one zip for the SD card. Nothing is uploaded, and no game data is in this repository.

Made from renut_nx_ultimate_installer; TEMPLATE.md is its guide. What is this game's own:

- `game.json`: the files it needs, packs and leaves out. Movies and sounds are packed as they are; no re-encodes yet.
- The shaders: 68 in `default.xex`, 2,002 in the 27 effect files of `nativeXenon/system/xfshader`, each a header and its
  microcode apart. dmc4-nx's `tools/dmc4_shader_records.py` writes the list.

`release/` has no build yet. To fill it, with a build made with `-DBANJO_RENUT_RELEASE_SHADERS=ON`:

```bash
python tools/make_release.py --port <dmc4-nx> --nro <NRO> --game <game folder> --records <dmc4_shader_records.json> --pipeline-list <pipeline_list.bin> --version 0.1.0
```

Credits and licences: NOTICES.md. GPL-3.0.
