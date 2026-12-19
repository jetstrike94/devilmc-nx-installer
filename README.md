# devilmc-nx-installer

The web installer of [devilmc-nx](https://github.com/jetstrike94/devilmc-nx), the Nintendo Switch port of Devil May Cry 4 (Xbox 360) by jetstrike94. The page makes the Switch package
from your own copy of the game, in your browser: the shaders from the game's files, the files packed smaller, and your
`devilmc-nx.nro`, in one zip for the SD card. Nothing is uploaded, and no game data is in this repository.

**The program is not here.** It holds the game's own code translated for the Switch, so you make it once on a Windows PC from your
own disc: `make_nro.bat` in [devilmc-nx](https://github.com/jetstrike94/devilmc-nx). The page checks that it is this port's and fits
this version.

Made from renut_nx_ultimate_installer; TEMPLATE.md is its guide. What is this game's own:

- `game.json`: the files it needs, packs and leaves out. The archives (`.arc`), sounds and movies are compressed already (97 to 99 % of
  their size after packing), so they are copied as they are; the rest is packed with LZ4. No re-encodes yet.
- The shaders: 68 in `default.xex`, 2,002 in the 27 effect files of `nativeXenon/system/xfshader`, each a header and its
  microcode apart. devilmc-nx's `tools/dmc4_shader_records.py` writes the list. None is in the NRO.
- `game.json` `own_nro` and `lib/own_nro.js`: the player gives the NRO, and `release/` has none (the template publishes one).
- `py/`, `release/shader_common.h`, `wasm/renut_hlsl.*` and `wasm/uam.*` come from devilmc-nx (cache tag bnx7 in `lib/variants.js`), not
  from the template: its own stop at this game's shaders. Rebuilt with Emscripten 6.0.11.
- Frame generation (LSFG): the page needs the `Lossless.dll` with Vulkan shaders. In Steam: Lossless Scaling, Properties, Game Versions
  & Betas, `lsfg-vk`. The normal branch's 3.3.0.0 has none, and the page refuses it.

A release (`--pipeline-list`: the recorded lists merged by devilmc-nx's
`tools/dmc4_merge_lists.py`; `--file`: the package's LICENSES.txt, written by its `tools/dmc4_licenses.py`):

```bash
python tools/make_release.py --port <devilmc-nx> --game <game folder> --records <dmc4_shader_records.json> --pipeline-list <pipeline_list.bin> --version <version> --variant-arg=--generic --variant-arg=--raw-inputs --variant-arg=<pipeline_list.bin> --file <LICENSES.txt>
node test/full_node.mjs <disc image or game folder> <out.zip> --nro=<NRO> --reference
python test/check_zip.py <out.zip> <game folder> --nro=<NRO>
```

Credits and licences: NOTICES.md. GPL-3.0.
