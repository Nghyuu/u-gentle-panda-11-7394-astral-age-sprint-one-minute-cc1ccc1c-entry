// The Starlight Pilgrim — entrypoint for the Astral Age Sprint bounty.
//
// make.fun runs this program once, with no network and only the Node
// standard library, and expects one image at $MAKEFUN_OUTPUT_DIR/entry.png
// (or /output/entry.png when that variable is unset). The video itself is
// built beforehand by make_video.sh and lives in the repo as video.mp4;
// this program simply hands in the sheet of its stills, keyframes.jpg,
// which was made from that video with the exact commands in RULES.txt.

import { copyFileSync, mkdirSync, chmodSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

// The sheet sits next to this file in the repository. Resolve it from
// this module's own location, never from the working directory, so the
// program works no matter where the grader invokes it from.
const here = dirname(fileURLToPath(import.meta.url));
const sheetPath = join(here, "keyframes.jpg");
// Where the handed-in image goes: the directory the grader names, or
// the absolute /output fallback from the kit's own example.
const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? "/output";
const outPath = join(outDir, "entry.png");

// Make sure the destination directory exists (create it if needed;
// never remove it), then copy the sheet there. A failed copy is fatal:
// throwing here is the honest signal, not a silent empty hand-in.
mkdirSync(outDir, { recursive: true });
copyFileSync(sheetPath, outPath);

// The gate reads the file as the grader's user, so leave it world
// readable. Chmod only this file, never the output directory itself.
try {
  chmodSync(outPath, 0o644);
} catch {
  // If the filesystem will not take the mode, the copy itself is still
  // valid; do not fail the hand-in over the permission bit alone.
}

// Print the path, exactly as the kit asks the entrypoint to do.
console.log(outPath);
