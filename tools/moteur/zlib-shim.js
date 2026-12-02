// node:zlib pour le navigateur : seulement ce que just-bash utilise (gzip / gunzip), avec pako.
import * as pako from 'pako';
import { Buffer } from 'buffer';
export const constants = { Z_NO_COMPRESSION: 0, Z_BEST_SPEED: 1, Z_BEST_COMPRESSION: 9, Z_DEFAULT_COMPRESSION: -1 };
export function gzipSync(data, opts) { return Buffer.from(pako.gzip(data, opts && opts.level != null ? { level: opts.level } : undefined)); }
export function gunzipSync(data) { return Buffer.from(pako.ungzip(data)); }
export default { constants, gzipSync, gunzipSync };
