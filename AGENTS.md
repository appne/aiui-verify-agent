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
