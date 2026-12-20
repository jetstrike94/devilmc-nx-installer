# devilmc-nx-installer

The web installer of [devilmc-nx](https://github.com/jetstrike94/devilmc-nx), the Nintendo Switch port of Devil May Cry 4 (Xbox 360) by jetstrike94. The page makes the Switch package
from your own copy of the game, in your browser: the shaders from the game's files, the files packed smaller in one zip for the SD card. Nothing is uploaded, and no game data is in this repository.

**To use it on a Windows PC**, nothing to install: on this page, Code, Download ZIP; extract the whole ZIP to a folder; double-click
`start.bat`. The installer opens in the browser (Chrome or Edge). Keep the small window open until the package has downloaded.

Made from renut_nx_ultimate_installer; TEMPLATE.md is its guide. What is this game's own:

- `game.json`: the files it needs, packs and leaves out. The archives (`.arc`), sounds and movies are compressed already (97 to 99 % of
  their size after packing), so they are copied as they are; the rest is packed with LZ4. No re-encodes yet.
- The shaders: 68 in `default.xex`, 2,002 in the 27 effect files of `nativeXenon/system/xfshader`, each a header and its
  microcode apart. devilmc-nx's `tools/dmc4_shader_records.py` writes the list. None is in the NRO.
- `py/`, `release/shader_common.h`, `wasm/renut_hlsl.*` and `wasm/uam.*` come from devilmc-nx (cache tag bnx7 in `lib/variants.js`), not
  from the template: its own stop at this game's shaders. Rebuilt with Emscripten 6.0.11.
- Frame generation (LSFG): the page needs the `Lossless.dll` with Vulkan shaders. In Steam: Lossless Scaling, Properties, Game Versions
  & Betas, `lsfg-vk`. The normal branch's 3.3.0.0 has none, and the page refuses it.

A release, with a build made with `-DBANJO_RENUT_RELEASE_SHADERS=ON` (`--pipeline-list`: the recorded lists merged by devilmc-nx's
`tools/dmc4_merge_lists.py`; `--file`: the package's LICENSES.txt, written by its `tools/dmc4_licenses.py`):

```bash
python tools/make_release.py --port <devilmc-nx> --nro <NRO> --game <game folder> --records <dmc4_shader_records.json> --pipeline-list <pipeline_list.bin> --version <version> --variant-arg=--generic --variant-arg=--raw-inputs --variant-arg=<pipeline_list.bin> --file <LICENSES.txt>
node test/full_node.mjs <disc image or game folder> <out.zip> --reference
python test/check_zip.py <out.zip> <game folder>
```

Credits and licences: NOTICES.md. GPL-3.0.
