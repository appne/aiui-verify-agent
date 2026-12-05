<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b40 (2026-12-06): wx canvas, round 3. vrf-b39 proved
// getImageData / putImageData / createImageData / fillText
// / save / restore / setTransform / measureText / stroke
// all exist as functions — but runAll DIED at the L3 step
// while reading the ctx.canvas object (L0-L2 shown, L3+
// and all drawing missing). Host-object property reads
// can throw here, so b40 reads canvas only through a safe
// getter and isolates every step in its own try/catch.
//   L3 ctx.canvas: typeof + safe width/height +
//     createImage / toDataURL types
//   L4 image decode: canvas.createImage() with a data-URL
//     PNG, drawn at (70,5) 40x40 -> visible block = tiles
//     could be decoded this way
//   L5 pixel bench: createImageData(448,286), the g+=40
//     loop (rain pattern), putImageData timing
//   L6 drawImage with a canvas source (cv2 -> cv at x=130)
//   L7 verdict line
// Tap = run again. BACK is not consumed (exits).
function typ(f) { try { return f(); } catch (e) { return 'err'; } }
function G(o, k) { try { return o[k]; } catch (e) { return 'err'; } }
const PNG_1PX = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
export default {
  data: {
    build: 'vrf-b40',
    head: 'wxCanvas第3弾',
    footLine: '',
    L0: '', L1: '', L2: '', L3: '', L4: '', L5: '', L6: '', L7: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln',
    L4c: 'ln', L5c: 'ln', L6c: 'ln', L7c: 'ln'
  },
  _lines: {},
  onLoad() { this.runAll(); },
  setLine(k, v) {
    this._lines[k] = v;
    const patch = { footLine: this.data.build + ' wx canvas round 3' };
    for (let i = 0; i < 8; i++) {
      patch['L' + i] = this._lines['L' + i] || '';
      patch['L' + i + 'c'] = patch['L' + i] ? 'ln' : 'ln gone';
    }
    this.setData(patch);
  },
  runAll() {
    this._lines = {};
    let w = null, w2 = null;
    try { w = wx.createCanvasContext('cv'); } catch (e) { }
    try { w2 = wx.createCanvasContext('cv2'); } catch (e) { }
    if (!w) { this.setLine('L0', 'wxCtx: 取得失敗'); return; }
    const T = (o, k) => typ(() => typeof o[k]);
    this.setLine('L0', 'gID:' + T(w, 'getImageData') + ' pID:' + T(w, 'putImageData')
      + ' cID:' + T(w, 'createImageData') + ' fT:' + T(w, 'fillText'));
    this.setLine('L1', 'save:' + T(w, 'save') + ' restore:' + T(w, 'restore')
      + ' setT:' + T(w, 'setTransform') + ' mT:' + T(w, 'measureText'));
    this.setLine('L2', 'stroke:' + T(w, 'stroke') + ' sRect:' + T(w, 'strokeRect')
      + ' font:' + T(w, 'font') + ' gA:' + T(w, 'globalAlpha'));
    // L3: canvas object, safe reads only
    let cvs = null;
    try {
      cvs = G(w, 'canvas');
      const cw = cvs ? G(cvs, 'width') : '-';
      const ch = cvs ? G(cvs, 'height') : '-';
      this.setLine('L3', 'cvs:' + typ(() => typeof w.canvas) + ' w' + cw + ' h' + ch
        + ' cImg:' + (cvs ? T(cvs, 'createImage') : '-')
        + ' tDU:' + (cvs ? T(cvs, 'toDataURL') : '-'));
    } catch (e) { this.setLine('L3', 'cvs読取: throw'); }
    // base block
    try { w.fillStyle = '#40FF5E'; w.fillRect(0, 0, 60, 50); } catch (e) { }
    // L4: image decode via canvas.createImage (async)
    const imgHead = 'cImg:' + (cvs ? T(cvs, 'createImage') : '-');
    this.setLine('L4', imgHead + ' load:…');
    if (cvs && typ(() => typeof cvs.createImage) === 'function') {
      try {
        const im = cvs.createImage();
        let settled = false;
        const fin = (txt) => {
          if (settled) return;
          settled = true;
          this.setLine('L4', imgHead + ' ' + txt);
        };
        im.onload = () => {
          try { w.drawImage(im, 70, 5, 40, 40); fin('load:OK draw:ok'); }
          catch (e) { fin('load:OK draw:throw'); }
        };
        im.onerror = () => fin('load:NG');
        setTimeout(() => fin('load:timeout'), 4000);
        im.src = PNG_1PX;
      } catch (e) { this.setLine('L4', imgHead + ' throw'); }
    } else {
      this.setLine('L4', imgHead + ' 経路なし');
    }
    // L5: pixel bench on ImageData (rain pattern)
    try {
      const id = w.createImageData(448, 286);
      const arr = id.data;
      for (let i = 0; i < arr.length; i += 4) { arr[i + 1] = 20; arr[i + 3] = 255; }
      const t0 = Date.now();
      for (let i = 0; i < arr.length; i += 4) {
        const v = arr[i + 1] + 40;
        arr[i + 1] = v > 255 ? 255 : v;
      }
      const msLoop = Date.now() - t0;
      let msPut = -1;
      if (typeof w.putImageData === 'function') {
        const t1 = Date.now();
        w.putImageData(id, 0, 0);
        msPut = Date.now() - t1;
      }
      this.setLine('L5', '画素 448x286 loop:' + msLoop + 'ms put:' + (msPut >= 0 ? msPut + 'ms' : '不可'));
    } catch (e) { this.setLine('L5', '画素bench: throw'); }
    // L6: drawImage with a canvas source (cv2 -> cv)
    try {
      if (!w2) throw new Error('no w2');
      w2.fillStyle = '#007800';
      w2.fillRect(0, 0, 60, 60);
      let how = '';
      try { w.drawImage(G(w2, 'canvas'), 130, 0, 60, 60); how = 'sig4'; }
      catch (e) { w.drawImage(G(w2, 'canvas'), 130, 0); how = 'sig2'; }
      this.setLine('L6', 'drawImage cvs: ok(' + how + ')');
    } catch (e) { this.setLine('L6', 'drawImage cvs: throw'); }
    const okPx = (typeof w.getImageData === 'function') && (typeof w.putImageData === 'function');
    this.setLine('L7', '判定: 描画面あり 画素合成' + (okPx ? 'まで可' : 'は欠けあり'));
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
    <canvas id="cv2" canvas-id="cv2" class="cv2"></canvas>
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

.cv2 {
  width: 60px;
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
