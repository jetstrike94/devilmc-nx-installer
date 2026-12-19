// devilmc-nx-installer (2026-12-20): the program (NRO) is the player's own, not the release's. It holds the game's code
// translated for the Switch, so it is not published: the player makes it on their PC from their own disc (the port's
// make_nro.bat) and gives it to the page, which puts it into the zip. game.json "own_nro" turns this on:
//   "own_nro": { "title": the NRO's own title, "guide": where the page sends the player to make one }
// Used by the page (app.js, when the file is chosen) and by lib/install.js (again, before anything is made).
import { CACHE_TAG } from './variants.js';

const ascii = (text) => new TextEncoder().encode(text);

function contains(bytes, text) {
  const want = ascii(text);
  for (let at = bytes.indexOf(want[0]); at >= 0; at = bytes.indexOf(want[0], at + 1)) {
    let i = 1;
    while (i < want.length && bytes[at + i] === want[i]) i++;
    if (i === want.length) return true;
  }
  return false;
}

// What is wrong with this NRO for this page, as a sentence for the player; null when it is right. bytes: the whole file.
// package and title: game.json's "package" and "own_nro".title.
export function checkOwnNro(bytes, title, packageName) {
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const magic = (at) => (at + 4 <= bytes.length ? String.fromCharCode(...bytes.subarray(at, at + 4)) : '');
  if (magic(16) !== 'NRO0') return 'This is not a Switch program (.nro).';
  const size = view.getUint32(24, true);
  if (size > bytes.length) return 'This file is cut short: copy it again.';
  // the assets after the program: the icon, then the NACP, whose first 0x200 bytes are the title
  if (magic(size) !== 'ASET') return `This is not ${packageName}: it has no title.`;
  const at = size + Number(view.getBigUint64(size + 24, true)), length = Number(view.getBigUint64(size + 32, true));
  if (length < 0x4000 || at + length > bytes.length) return 'This file is cut short: copy it again.';
  const name = bytes.subarray(at, at + 0x200);
  const found = new TextDecoder().decode(name.subarray(0, Math.max(0, name.indexOf(0))));
  if (found !== title) return `This is the program of another game or app ("${found}"), not ${packageName}.`;
  // the NRO reads the shader files this page makes only with the same tag (the base's kInstalledTag)
  if (!contains(bytes, CACHE_TAG.replace('\0', ''))) {
    return `This ${packageName} was made from another version of the source code: make it again from the current one.`;
  }
  return null;
}
