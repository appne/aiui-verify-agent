<script def>
{
  "navigationBarTitleText": "Kensho"
}
</script>

<script setup>
// vrf-b44: canvas inside a <scroll-view> — the open question
// for the odekake port of rdr-b15. Odekake's whole column
// (head / lines / radar block) lives in one scroll-view the
// shell scrolls via scroll-top; standalone radar's canvas
// sits in a plain view. Unknown: (1) does a canvas inside a
// scroll-view scroll WITH the content or stay fixed as a
// native overlay? (2) does a putImageData issued while the
// canvas is scrolled (partly off-fold) land correctly?
// Probe: a 338 px scroll-view holding 6 lines, a status, a
// 448x286 canvas and 2 lines below it. A timer steps
// scroll-top 0 -> 120 -> 240 -> 22 every 5 s and repaints
// the canvas each step with a numbered pattern (P0, P1...)
// via putImageData: dark field, bright corner blocks, a
// top and bottom edge line, the counter in the middle.
// Screencaps at each step show whether the pattern moves
// with the column and whether repaints land.
export default {
  data: {
    build: 'vrf-b44',
    status: 'svTop 0 / P0',
    svTop: 0
  },
  _ctx: null,
  _step: 0,
  _timer: null,
  onLoad() {
    try { this._ctx = wx.createCanvasContext('cv'); } catch (e) { this._ctx = null; }
    this.paint();
    const tops = [0, 120, 240, 22];
    this._timer = setInterval(() => {
      this._step = (this._step + 1) % tops.length;
      this.paint();
      this.setData({
        svTop: tops[this._step],
        status: 'svTop ' + tops[this._step] + ' / P' + this._step
      });
    }, 5000);
  },
  paint() {
    if (!this._ctx) { this.setData({ status: 'NO CTX' }); return; }
    const W = 448, H = 286;
    const im = this._ctx.createImageData(W, H);
    const d = im.data;
    for (let i = 0, j = 0; i < W * H; i++, j += 4) { d[j + 1] = 24; d[j + 3] = 255; }
    const set = (x, y, g) => {
      if (x < 0 || y < 0 || x >= W || y >= H) return;
      const j = (y * W + x) * 4; d[j + 1] = g; d[j + 3] = 255;
    };
    for (let x = 0; x < W; x++) { set(x, 0, 255); set(x, 1, 255); set(x, H - 2, 255); set(x, H - 1, 255); }
    for (let y = 0; y < H; y++) { set(0, y, 255); set(1, y, 255); set(W - 2, y, 255); set(W - 1, y, 255); }
    for (let y = 8; y < 48; y++) for (let x = 8; x < 88; x++) set(x, y, 200);
    for (let y = H - 48; y < H - 8; y++) for (let x = W - 88; x < W - 8; x++) set(x, y, 200);
    // digit-ish counter: draw N bright bars at centre, N = step+1
    const n = this._step + 1;
    for (let b = 0; b < n; b++)
      for (let y = 128; y < 158; y++) for (let x = 180 + b * 24; x < 196 + b * 24; x++) set(x, y, 255);
    this._ctx.putImageData(im, 0, 0);
  },
  onKeyUp(event) {
    const code = event && event.code;
    if (code === 'Backspace' || code === 'Escape' || code === 'BrowserBack'
        || code === 'Back' || code === 'GoBack') {
      return; // kensho never consumes BACK
    }
  }
}
</script>

<page>
  <view class="container">
    <text class="title">Kensho {{ build }}</text>
    <scroll-view class="sv" scroll-y="true" scroll-top="{{ svTop }}">
      <text class="line">L1 top line</text>
      <text class="line">L2</text>
      <text class="line">L3</text>
      <text class="line">L4</text>
      <text class="line">L5</text>
      <text class="line">L6 last line above</text>
      <text class="sub">{{ status }}</text>
      <canvas id="cv" width="448" height="286" class="cv"></canvas>
      <text class="line">B1 below canvas</text>
      <text class="line">B2 below canvas</text>
    </scroll-view>
  </view>
</page>

<style>
.container {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  justify-content: flex-start;
  height: 100vh;
  padding: 6px;
}

.sv {
  width: 448px;
  height: 338px;
}

.title {
  color: #40FF5E;
  font-size: 13px;
  line-height: 16px;
  margin-bottom: 4px;
}

.line {
  color: #40FF5E;
  font-size: 19px;
  line-height: 20px;
}

.sub {
  color: #40FF5E99;
  font-size: 18px;
  line-height: 22px;
}

.cv {
  width: 448px;
  height: 286px;
  margin: 4px 0;
}
</style>
