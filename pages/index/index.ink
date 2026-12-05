<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b38 (2026-12-06): wx canvas context autopsy. vrf-b37
// found the standard canvas API absent (document / Image /
// OffscreenCanvas all undefined), BUT
// wx.createCanvasContext('cv') returned an object that HAS
// a fillRect function (setFillStyle and draw undefined).
// b37 never reached fillRect (setFillStyle threw first).
// This probe enumerates every member of that object (own
// names, for-in, prototype) and then tries to actually
// draw: set the fillStyle property and call fillRect over
// the template canvas area (200x60 below the text lines),
// so a green block in that area = a real drawing surface.
// Also probes wx.canvasToTempFilePath / createSelectorQuery.
// Tap = run again. BACK is not consumed (exits).
function typ(f) { try { return f(); } catch (e) { return 'err'; } }
export default {
  data: {
    build: 'vrf-b38',
    head: 'wxCanvas中身',
    footLine: '',
    L0: '', L1: '', L2: '', L3: '', L4: '', L5: '', L6: '', L7: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln',
    L4c: 'ln', L5c: 'ln', L6c: 'ln', L7c: 'ln'
  },
  _lines: {},
  onLoad() { this.runAll(); },
  setLine(k, v) {
    this._lines[k] = v;
    const patch = { footLine: this.data.build + ' wx canvas autopsy' };
    for (let i = 0; i < 8; i++) {
      patch['L' + i] = this._lines['L' + i] || '';
      patch['L' + i + 'c'] = patch['L' + i] ? 'ln' : 'ln gone';
    }
    this.setData(patch);
  },
  runAll() {
    this._lines = {};
    let w = null;
    try { w = wx.createCanvasContext('cv'); } catch (e) { }
    if (!w) {
      this.setLine('L0', 'wxCtx: 取得失敗');
      return;
    }
    const names = {};
    const add = (k) => {
      if (!(k in names)) {
        let t = '?';
        try { t = typeof w[k]; } catch (e) { }
        names[k] = t;
      }
    };
    try { for (const k in w) add(k); } catch (e) { }
    try { Object.getOwnPropertyNames(w).forEach(add); } catch (e) { }
    try {
      const p = Object.getPrototypeOf(w);
      if (p) Object.getOwnPropertyNames(p).forEach(add);
    } catch (e) { }
    const list = Object.keys(names).sort();
    const str = list.map(k => k + (names[k] === 'function' ? '()' : '')).join(',');
    const chunks = [];
    let cur = '計' + list.length + ' ';
    str.split(',').forEach(part => {
      const sep = (cur && !cur.endsWith(' ')) ? ',' : '';
      if ((cur + sep + part).length > 42 && cur) { chunks.push(cur); cur = part; }
      else cur += sep + part;
    });
    if (cur) chunks.push(cur);
    for (let i = 0; i < chunks.length && i < 6; i++) {
      this.setLine('L' + i, chunks[i]);
    }
    if (chunks.length > 6) {
      this.setLine('L5', chunks[5] + ' …');
    }
    // Draw test: property-style fillStyle, then fillRect
    // over the template canvas area.
    const res = [];
    try { w.fillStyle = '#40FF5E'; res.push('propSet:ok'); } catch (e) { res.push('propSet:throw'); }
    try { w.fillRect(0, 0, 180, 50); res.push('fillRect:ok'); } catch (e) { res.push('fillRect:throw'); }
    if (typeof w.draw === 'function') {
      try { w.draw(); res.push('draw:ok'); } catch (e) { res.push('draw:throw'); }
    }
    this.setLine('L6', res.join(' '));
    this.setLine('L7', 'wx: cTTP:' + typ(() => typeof wx.canvasToTempFilePath)
      + ' selQ:' + typ(() => typeof wx.createSelectorQuery));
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
