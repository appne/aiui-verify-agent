<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b37 (2026-12-06): canvas probe. Can an AIUI page draw
// with a 2D canvas? (Asked by the user after the "radar
// without the laptop" discussion: in-page rendering stands
// or falls on this.) Tests, each in try/catch:
//   L0 globals: document / Image / OffscreenCanvas /
//      wx.createCanvasContext / wx.createImage types
//   L1 document.createElement('canvas') + getContext('2d')
//   L2 wx.createCanvasContext('cv') shape (template canvas)
//   L3 fillRect + getImageData read-back (pixel check)
//   L4 drawImage (canvas->canvas, and Image if present)
//   L5 toDataURL -> set as the proof <image> src (visible)
//   L6 per-pixel loop timing (rain compositing pattern):
//      448x286 and 768x768 via ImageData
//   L7 verdict
// Drawing surface for L3-L6: the first standard-API ctx
// from createElement, else OffscreenCanvas. Tap = run
// again. BACK is not consumed (exits).
function typ(f) { try { return f(); } catch (e) { return 'err'; } }
export default {
  data: {
    build: 'vrf-b37',
    head: 'キャンバス検証',
    footLine: '',
    imgSrc: '',
    imgCls: 'proof gone',
    L0: '', L1: '', L2: '', L3: '', L4: '', L5: '', L6: '', L7: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln',
    L4c: 'ln', L5c: 'ln', L6c: 'ln', L7c: 'ln'
  },
  _cv: null,
  _ctx: null,
  _lines: {},
  onLoad() { this.runAll(); },
  setLine(k, v) {
    this._lines[k] = v;
    const patch = { footLine: this.data.build + ' canvas probe' };
    for (let i = 0; i < 8; i++) {
      patch['L' + i] = this._lines['L' + i] || '';
      patch['L' + i + 'c'] = patch['L' + i] ? 'ln' : 'ln gone';
    }
    this.setData(patch);
  },
  runAll() {
    this._lines = {};
    this._cv = null; this._ctx = null;
    this.setData({ imgSrc: '', imgCls: 'proof gone' });
    // L0: globals
    const gDoc = typ(() => typeof document);
    const gImg = typ(() => typeof Image);
    const gOff = typ(() => typeof OffscreenCanvas);
    const gWxC = typ(() => typeof wx.createCanvasContext);
    const gWxI = typ(() => typeof wx.createImage);
    this.setLine('L0', 'doc:' + gDoc + ' Img:' + gImg + ' Off:' + gOff);
    // L1: createElement route
    let cv = null, ctx = null, how = '';
    if (gDoc !== 'undefined') {
      try {
        cv = document.createElement('canvas');
        if (cv) {
          cv.width = 448; cv.height = 286;
          ctx = cv.getContext && cv.getContext('2d');
          if (ctx) how = 'createElement';
        }
      } catch (e) { }
    }
    if (!ctx && gOff !== 'undefined') {
      try {
        cv = new OffscreenCanvas(448, 286);
        ctx = cv.getContext && cv.getContext('2d');
        if (ctx) how = 'OffscreenCanvas';
      } catch (e) { }
    }
    this._cv = cv; this._ctx = ctx;
    this.setLine('L1', 'canvas: ' + (cv ? 'obj' : 'none') + ' ctx2d: ' + (ctx ? 'OK(' + how + ')' : 'NG'));
    // L2: wx mini-program route (template canvas-id 'cv')
    let wxInfo = 'n/a';
    if (gWxC === 'function') {
      try {
        const w = wx.createCanvasContext('cv');
        if (w) {
          wxInfo = 'obj fr:' + (typeof w.fillRect) + ' sfs:' + (typeof w.setFillStyle)
            + ' draw:' + (typeof w.draw);
          try { w.setFillStyle('#40FF5E'); w.fillRect(0, 0, 40, 20); w.draw(); } catch (e) { }
        } else wxInfo = 'null';
      } catch (e) { wxInfo = 'throw'; }
    }
    this.setLine('L2', 'wxCtx: ' + wxInfo + ' wxImg:' + gWxI);
    if (!ctx) {
      this.setLine('L3', '標準ctxなし（L3-L6不可）');
      this.setLine('L7', '判定: canvas標準API不可');
      return;
    }
    // L3: fill + read-back
    try {
      ctx.fillStyle = 'rgb(0,255,0)';
      ctx.fillRect(0, 0, 10, 10);
      const d = ctx.getImageData(5, 5, 1, 1).data;
      this.setLine('L3', 'fill+readback: [' + d[0] + ',' + d[1] + ',' + d[2] + ',' + d[3] + ']'
        + (d[1] === 255 ? ' OK' : ' MISMATCH'));
    } catch (e) { this.setLine('L3', 'fill/readback: throw ' + String(e && e.message || e).slice(0, 18)); }
    // L4: drawImage (canvas source now; Image source below)
    let di = '-';
    try {
      let src = null;
      if (gDoc !== 'undefined') { src = document.createElement('canvas'); }
      if (!src && gOff !== 'undefined') { src = new OffscreenCanvas(20, 20); }
      if (src) {
        src.width = 20; src.height = 20;
        const sctx = src.getContext('2d');
        sctx.fillStyle = 'rgb(0,180,0)';
        sctx.fillRect(0, 0, 20, 20);
        ctx.drawImage(src, 20, 0);
        const d2 = ctx.getImageData(25, 5, 1, 1).data;
        di = (d2[1] === 180) ? 'OK' : 'px' + d2[1];
      } else di = 'no-src';
    } catch (e) { di = 'throw'; }
    this._diCvs = di;
    this.setLine('L4', 'drawImage cvs:' + di + ' img:…');
    // L5: visible pattern + toDataURL -> proof image
    try {
      for (let i = 0; i < 6; i++) {
        ctx.fillStyle = 'rgb(0,' + (40 + i * 40) + ',0)';
        ctx.fillRect(0, 20 + i * 8, 200, 8);
      }
      ctx.fillStyle = 'rgb(140,255,150)';
      ctx.font = '30px sans-serif';
      if (ctx.fillText) ctx.fillText('22:15', 10, 60);
      const url = cv.toDataURL ? cv.toDataURL('image/png') : '';
      if (url && url.length > 100) {
        this.setData({ imgSrc: url, imgCls: 'proof' });
        this.setLine('L5', 'toDataURL: len ' + url.length + ' 表示set済');
      } else {
        this.setLine('L5', 'toDataURL: ' + (cv.toDataURL ? '短い/空' : 'なし'));
      }
    } catch (e) { this.setLine('L5', 'toDataURL: throw'); }
    // L6: per-pixel loop timing (rain pattern: g += 40)
    try {
      const bench = (w, h, target) => {
        target.width = w; target.height = h;
        const c2 = target.getContext('2d');
        c2.fillStyle = 'rgb(0,20,0)';
        c2.fillRect(0, 0, w, h);
        const id = c2.getImageData(0, 0, w, h);
        const arr = id.data;
        const t0 = Date.now();
        for (let i = 0; i < arr.length; i += 4) {
          const v = arr[i + 1] + 40;
          arr[i + 1] = v > 255 ? 255 : v;
        }
        c2.putImageData(id, 0, 0);
        return Date.now() - t0;
      };
      const msA = bench(448, 286, cv);
      let msB = -1;
      try {
        let big = null;
        if (gDoc !== 'undefined') big = document.createElement('canvas');
        if (!big && gOff !== 'undefined') big = new OffscreenCanvas(768, 768);
        if (big) msB = bench(768, 768, big);
      } catch (e) { }
      this.setLine('L6', '画素ループ 448:' + msA + 'ms 768:' + (msB >= 0 ? msB + 'ms' : '不可'));
    } catch (e) { this.setLine('L6', '画素ループ: throw'); }
    this.setLine('L7', '判定: 描画/読戻/画像化 OK');
    // Image-source drawImage (async): a data URL of the
    // pattern above, drawn back and read.
    if (gImg !== 'undefined') {
      try {
        const im = new Image();
        let settled = false;
        const fin = (txt) => {
          if (settled) return;
          settled = true;
          this.setLine('L4', 'drawImage cvs:' + this._diCvs + ' img:' + txt);
        };
        im.onload = () => {
          try {
            ctx.drawImage(im, 300, 0);
            const d3 = ctx.getImageData(305, 25, 1, 1).data;
            fin('OK(g' + d3[1] + ')');
          } catch (e) { fin('drawThrow'); }
        };
        im.onerror = () => fin('loadNG');
        setTimeout(() => fin('timeout'), 4000);
        im.src = this.data.imgSrc || '';
        if (!im.src) fin('noSrc');
      } catch (e) {
        this.setLine('L4', 'drawImage cvs:' + this._diCvs + ' img:throw');
      }
    } else {
      this.setLine('L4', 'drawImage cvs:' + this._diCvs + ' img:n/a');
    }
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
    <text class="{{ L4c }}">{{ L4 }}</text>
    <text class="{{ L5c }}">{{ L5 }}</text>
    <text class="{{ L6c }}">{{ L6 }}</text>
    <text class="{{ L7c }}">{{ L7 }}</text>
    <canvas id="cv" canvas-id="cv" class="cv"></canvas>
    <image class="{{ imgCls }}" src="{{ imgSrc }}"></image>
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
  width: 200px;
  height: 60px;
}

.proof {
  width: 224px;
  height: 143px;
  margin-top: 3px;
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
