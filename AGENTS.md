# aiui-verify-agent

Verification agent for the Rokid Glasses x iPhone project.

Purpose: on-device checks for (A) Bluetooth-forwarded networking from AIUI
(navigator.connection.type + an HTTPS fetch while glasses Wi-Fi is OFF).
Voice launch name should stay short (2-4 mora), e.g. "kensho".
This agent is for personal verification only; do not submit it for store review.

## Canvas findings (vrf-b37–b41, device-verified 2026-12-06)

Asked for the "rain radar without the laptop" question: can an
AIUI page render in-page?

- Standard canvas API: ABSENT. `document`, `Image` and
  `OffscreenCanvas` are all undefined; no createElement route.
- `wx.createCanvasContext('<canvas-id>')` (template `<canvas>`
  element required) returns a REAL, near-complete 2D context:
  73 members incl. arc/paths/clip, gradients, createPattern,
  fillText/measureText, save/restore/setTransform, and
  getImageData / putImageData / createImageData.
- Drawing is immediate: set the `fillStyle` property and call
  `fillRect` — there is NO setFillStyle and NO draw() commit
  call (calling setFillStyle throws; that is what made b37
  look dead at first).
- Pixel work is fast enough: a per-pixel loop over a
  448x286 ImageData (the rain-composite pattern) took 88 ms;
  putImageData 1 ms.
- `ctx.canvas` is a TRAP: its getter THROWS on read (killed
  b39's runAll mid-flight). Never touch it outside try/catch.
  Because of it, `canvas.createImage()` is unreachable, and
  the ctx has no createImage / toDataURL / loadImage of its
  own. `drawImage` exists but rejected every source we could
  produce (ctx object, element-id string) — this runtime
  offers NO hosted image-decode route.
- BUT `wx.request` with `responseType: 'arraybuffer'` works:
  a real JMA nowcast tile PNG (z10/898/405, Kyoto) arrived
  intact (1,715 B, PNG signature verified). So in-page tile
  use would need a pure-JS PNG decoder (inflate + unfilter +
  palette expansion) feeding putImageData.
- Verdict for in-page radar: drawing, pixel compositing and
  fetching all work; the costs are a hand-rolled PNG decoder
  and shipping a compacted base-map dataset (landuse/labels)
  inside the .aix package. Possible, not cheap.

## Animation findings (vrf-b42, device-verified 2026-12-06)

- Vector redraw animation WORKS at full rate: a setInterval
  (16 ms) loop redrawing a bouncing ball + box + fillText
  counter on a 436x200 canvas ran at **59.0 fps** with
  0.2 ms average draw-call time (max interval 175 ms, one
  startup hiccup). Flip-book style animation is viable.
- `getImageData(x, y, w, h)` does NOT clamp to the canvas:
  it returned an ImageData of exactly the requested
  2000x2000. Never infer the canvas size from it.
- ⚠️ A long synchronous JS loop WEDGES THE WHOLE SESSION:
  b42's phase B generated six 2000x2000 ImageData frames in
  one blocking loop; the page froze, and daemon BACK,
  adb-injected BACK and even the PHYSICAL BACK could not
  exit the agent — only a glasses reboot recovered it.
  Design rule for all pages: chunk heavy work with
  setTimeout, one slice per tick; never run multi-second
  synchronous loops.
- vrf-b43 (device-verified 2026-12-06): phase B completed
  with the fixed stage — putImageData cycling of six
  precomputed 436x200 frames ran at **59.5 fps** (blit
  0.5 ms/frame, max interval 66 ms); phase A re-confirmed
  at 58.0 fps. The live phase then sustained ~60.8 fps
  average for 8,160 frames (~134 s) with the ball moving
  correctly between screencaps. Verdict: BOTH animation
  styles (per-frame vector redraw and precomputed-frame
  cycling) run at the 60 Hz timer cap on a 436x200 stage;
  flip-book animation is fully viable. Occasional single
  interval spikes (~190 ms, startup/GC) are the only
  hitches seen.
- vrf-b44 (device-verified 2026-12-06): a <canvas> inside
  a <scroll-view> SCROLLS WITH the content — it is not a
  fixed native overlay. Probe: 338 px scroll-view with 6
  lines + status + 448x286 canvas + 2 lines below; a timer
  stepped scroll-top 0 -> 120 -> 240 -> 22 (240 clamps to
  the content end ~138) and repainted via putImageData at
  each step. Caps show the canvas at the top of the view
  with the below-lines visible at the clamped end, and
  lower down with lines above it at svTop 22; repaints
  landed correctly at scrolled positions. This unblocks
  the odekake port of rdr-b15 (its radar block lives
  inside the page's scroll-view).
- vrf-b46 (built + packaged 2026-12-10; device verdict
  pending): require() probe - can an ink page load a
  sibling JS file? pages/index/lib.js sets a global flag
  + global add() and (guarded) CommonJS module.exports
  {marker 'LIB-OK-46', add}. The page tries require() in
  four path forms ('./lib.js', './lib',
  '/pages/index/lib.js', 'pages/index/lib.js'), each in
  try/catch, and displays typeof require, each outcome,
  and the global traces - one screenshot settles it.
  Static import is deliberately untested (it cannot be
  try/caught; a failure would sink the whole page).
  Packaging facts learned from the .aix diff: extra .js
  files ARE kept in the package (pages/index/lib.js is
  in 52ed472b6a0740eaaf18b689c4cc0aa0-1796896002256.aix,
  Studio 1.2.1, 5.10 KB) and the ink ships
  byte-identical - BUT the .js is MINIFIED by the
  packaging pipeline (comments stripped, whitespace
  compressed; semantics verified intact for this lib).
  So a future split-source design must tolerate its lib
  files being minified, never byte-compared.
  DEVICE VERDICT (2026-12-10, user's screenshot of the
  glasses running vrf-b46): NEGATIVE on every line -
  "typeof require: undefined"; all four path forms
  failed with "require is not defined"; "global: none"
  (the packaged lib.js is never executed by the page
  runtime). Ink pages have NO require(): source
  splitting via sibling modules is impossible, and
  build-time assembly (odekake's merge.py) remains the
  only composition route. Static import at the top of
  the setup script is the one untested variant; the
  runtime shows no module system at all, so it stays
  untested unless the user asks.
