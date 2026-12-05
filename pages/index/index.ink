<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b43 (2026-12-06): animation fps probe, fixed. b42
// measured phase A (vector redraw) at 59.0 fps, but its
// phase B wedged the page hard: getImageData does NOT
// clamp to the canvas (it returned the requested
// 2000x2000), and the synchronous 6-frame generation
// loop blocked the session so completely that daemon
// BACK, adb BACK and even physical BACK could not exit
// (recovered by reboot). Fixes here:
//   - stage size is FIXED at 436x200 (the canvas element
//     size); no size inference from getImageData
//   - phase B frames are generated ONE PER TICK
//     (setTimeout chunks), never in a blocking loop
//   Phase A (6 s): vector redraw, setInterval(16)
//   Phase B (6 s): putImageData cycling of 6 precomputed
//     436x200 frames (moving bar)
//   Phase C: live ball + counter continues
// Tap = run again. BACK is not consumed (exits).
export default {
  data: {
    build: 'vrf-b43',
    head: 'アニメfps測定',
    footLine: '',
    L0: '', L1: '', L2: '', L3: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln'
  },
  _ctx: null, _W: 436, _H: 200,
  _timer: null, _liveTimer: null,
  _frames: 0, _drawMs: 0, _maxGap: 0, _lastT: 0, _t0: 0,
  _ball: null, _imgFrames: null, _phase: '',
  onLoad() { this.runAll(); },
  onUnload() { this.stopTimers(); },
  stopTimers() {
    if (this._timer) { clearInterval(this._timer); this._timer = null; }
    if (this._liveTimer) { clearInterval(this._liveTimer); this._liveTimer = null; }
  },
  setLines(patch) {
    patch.footLine = this.data.build + ' anim fps probe';
    for (let i = 0; i < 4; i++) {
      const k = 'L' + i;
      if (patch[k] === undefined) patch[k] = this.data[k] || '';
      patch[k + 'c'] = patch[k] ? 'ln' : 'ln gone';
    }
    this.setData(patch);
  },
  runAll() {
    this.stopTimers();
    let w = null;
    try { w = wx.createCanvasContext('cv'); } catch (e) { }
    if (!w) { this.setLines({ L0: 'wxCtx: 取得失敗' }); return; }
    this._ctx = w;
    this.setLines({ L0: 'stage: 436x200固定', L1: 'A測定中…', L2: '', L3: '' });
    this._ball = { x: 40, y: 40, vx: 2.6, vy: 1.9, r: 16 };
    this.startPhaseA();
  },
  startPhaseA() {
    this._phase = 'A';
    this._frames = 0; this._drawMs = 0; this._maxGap = 0;
    this._t0 = Date.now(); this._lastT = this._t0;
    this._timer = setInterval(() => this.tickA(), 16);
    setTimeout(() => {
      if (this._phase !== 'A') return;
      const res = this.measure('A');
      this.setLines({ L1: res });
      this.startPhaseB();
    }, 6000);
  },
  tickA() {
    const now = Date.now();
    const gap = now - this._lastT; this._lastT = now;
    if (gap > this._maxGap) this._maxGap = gap;
    const d0 = Date.now();
    this.drawScene();
    this._drawMs += Date.now() - d0;
    this._frames++;
  },
  drawScene() {
    const w = this._ctx, W = this._W, H = this._H, b = this._ball;
    b.x += b.vx; b.y += b.vy;
    if (b.x < b.r) { b.x = b.r; b.vx = -b.vx; }
    if (b.x > W - b.r) { b.x = W - b.r; b.vx = -b.vx; }
    if (b.y < b.r) { b.y = b.r; b.vy = -b.vy; }
    if (b.y > H - b.r) { b.y = H - b.r; b.vy = -b.vy; }
    w.fillStyle = '#000000'; w.fillRect(0, 0, W, H);
    w.strokeStyle = '#40FF5E'; w.strokeRect(4, 4, W - 8, H - 8);
    w.fillStyle = '#40FF5E';
    w.beginPath(); w.arc(b.x, b.y, b.r, 0, 6.3); w.fill();
    w.font = '20px sans-serif';
    w.fillText('F' + this._frames, 10, 26);
  },
  measure(tag) {
    const el = (Date.now() - this._t0) / 1000;
    const fps = (this._frames / el).toFixed(1);
    const avg = this._frames ? (this._drawMs / this._frames).toFixed(1) : '0';
    return tag + ': ' + fps + 'fps draw' + avg + 'ms max間隔' + this._maxGap + 'ms';
  },
  startPhaseB() {
    if (this._timer) { clearInterval(this._timer); this._timer = null; }
    this._phase = 'Bprep';
    this._imgFrames = [];
    this.setLines({ L2: 'B: 生成中 0/6' });
    setTimeout(() => this.genFrame(), 50);
  },
  genFrame() {
    if (this._phase !== 'Bprep') return;
    const w = this._ctx, W = this._W, H = this._H;
    const f = this._imgFrames.length;
    try {
      const im = w.createImageData(W, H);
      const d = im.data;
      const barX = Math.floor((W - 40) * f / 5);
      for (let y = 0; y < H; y++) {
        for (let x = 0; x < W; x++) {
          const i = (y * W + x) * 4;
          d[i] = 0; d[i + 1] = (x >= barX && x < barX + 40) ? 220 : 24; d[i + 2] = 0; d[i + 3] = 255;
        }
      }
      this._imgFrames.push(im);
    } catch (e) {
      this.setLines({ L2: 'B: 生成失敗' });
      this.startLive();
      return;
    }
    if (this._imgFrames.length < 6) {
      this.setLines({ L2: 'B: 生成中 ' + this._imgFrames.length + '/6' });
      setTimeout(() => this.genFrame(), 50);
      return;
    }
    this._phase = 'B';
    this._frames = 0; this._drawMs = 0; this._maxGap = 0;
    this._t0 = Date.now(); this._lastT = this._t0;
    this._timer = setInterval(() => this.tickB(), 16);
    setTimeout(() => {
      if (this._phase !== 'B') return;
      const res = this.measure('B');
      this.setLines({ L2: res });
      this.startLive();
    }, 6000);
  },
  tickB() {
    const now = Date.now();
    const gap = now - this._lastT; this._lastT = now;
    if (gap > this._maxGap) this._maxGap = gap;
    const d0 = Date.now();
    const im = this._imgFrames[this._frames % this._imgFrames.length];
    try { this._ctx.putImageData(im, 0, 0); } catch (e) { }
    this._drawMs += Date.now() - d0;
    this._frames++;
  },
  startLive() {
    if (this._timer) { clearInterval(this._timer); this._timer = null; }
    this._phase = 'C';
    this._frames = 0; this._t0 = Date.now(); this._lastT = this._t0;
    this._timer = setInterval(() => this.tickA(), 16);
    this._liveTimer = setInterval(() => {
      const el = (Date.now() - this._t0) / 1000;
      const fps = el > 0 ? (this._frames / el).toFixed(1) : '0';
      this.setLines({ L3: '継続中: F' + this._frames + ' / ' + fps + 'fps' });
    }, 1000);
  },
  onKeyUp(event) {
    const code = event && event.code;
    if (code === 'Enter') {
      event.preventDefault();
      this.runAll();
    }
  }
}
</script>

<page>
  <view class="container">
    <text class="head">{{ head }}</text>
    <text class="{{ L0c }}">{{ L0 }}</text>
    <text class="{{ L1c }}">{{ L1 }}</text>
    <text class="{{ L2c }}">{{ L2 }}</text>
    <text class="{{ L3c }}">{{ L3 }}</text>
    <canvas id="cv" canvas-id="cv" width="436" height="200" class="cv"></canvas>
    <text class="foot">{{ footLine }}</text>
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

.head {
  color: #40FF5E;
  font-size: 17px;
  line-height: 19px;
  margin-bottom: 3px;
}

.ln {
  color: #40FF5E;
  font-size: 19px;
  line-height: 20px;
}

.cv {
  width: 436px;
  height: 200px;
}

.foot {
  color: #40FF5E99;
  font-size: 15px;
  line-height: 17px;
  margin-top: 3px;
}

.gone {
  line-height: 0px;
  font-size: 0px;
  height: 0px;
  margin-top: 0px;
}
</style>
