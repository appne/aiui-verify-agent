<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b41 (2026-12-06): wx canvas, final round for the
// in-page radar question. Confirmed so far: the wx ctx is
// a full drawing surface (fillText/transforms/gradients),
// get/put/createImageData work, a 448x286 pixel loop takes
// 88 ms, putImageData 1 ms. BUT ctx.canvas's getter THROWS
// on read, so canvas.createImage and canvas-source
// drawImage are unreachable through it. Remaining tile
// decode candidates tested here:
//   L0 image-related members ON THE CTX itself
//     (createImage / getContext / toDataURL / loadImage)
//   L1 drawImage with the other CTX object as source
//   L2 drawImage with the element id string 'cv2'
//   L3-L4 wx.request: JMA targetTimes JSON, then a real
//     nowcast tile PNG as arraybuffer (byte count + PNG
//     signature) — the fetch leg of a manual PNG decoder
//   L7 verdict
// Tap = run again. BACK is not consumed (exits).
function typ(f) { try { return f(); } catch (e) { return 'err'; } }
export default {
  data: {
    build: 'vrf-b41',
    head: 'wxCanvas最終確認',
    footLine: '',
    L0: '', L1: '', L2: '', L3: '', L4: '', L5: '', L6: '', L7: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln',
    L4c: 'ln', L5c: 'ln', L6c: 'ln', L7c: 'ln'
  },
  _lines: {},
  onLoad() { this.runAll(); },
  setLine(k, v) {
    this._lines[k] = v;
    const patch = { footLine: this.data.build + ' wx canvas final' };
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
    this.setLine('L0', 'ctx: cImg:' + T(w, 'createImage') + ' gCtx:' + T(w, 'getContext')
      + ' tDU:' + T(w, 'toDataURL') + ' lImg:' + T(w, 'loadImage'));
    try { w.fillStyle = '#40FF5E'; w.fillRect(0, 0, 60, 50); } catch (e) { }
    if (w2) {
      try { w2.fillStyle = '#007800'; w2.fillRect(0, 0, 60, 60); } catch (e) { }
    }
    // L1: drawImage(ctx object)
    try {
      w.drawImage(w2, 70, 0, 60, 60);
      this.setLine('L1', 'drawImage src=ctx: ok');
    } catch (e) { this.setLine('L1', 'drawImage src=ctx: throw'); }
    // L2: drawImage('cv2' string)
    try {
      w.drawImage('cv2', 140, 0, 50, 50);
      this.setLine('L2', "drawImage src='cv2': ok");
    } catch (e) { this.setLine('L2', "drawImage src='cv2': throw"); }
    this.setLine('L3', 'JMA targetTimes: …');
    this.setLine('L4', 'tile arraybuffer: …');
    this.setLine('L7', '判定: 取得中…');
    // L3-L4: fetch chain (async, 9 s timeouts)
    const lat = 34.9855, lon = 135.7585, z = 10;
    const n = Math.pow(2, z);
    const tx = Math.floor((lon + 180) / 360 * n);
    const latR = lat * Math.PI / 180;
    const ty = Math.floor((1 - Math.log(Math.tan(latR) + 1 / Math.cos(latR)) / Math.PI) / 2 * n);
    let step1Done = false;
    const fail1 = (why) => {
      if (step1Done) return;
      step1Done = true;
      this.setLine('L3', 'JMA targetTimes: NG ' + why);
      this.setLine('L7', '判定: fetch経路で要再考');
    };
    setTimeout(() => fail1('timeout'), 9000);
    try {
      wx.request({
        url: 'https://www.jma.go.jp/bosai/jmatile/data/nowc/targetTimes_N1.json',
        method: 'GET',
        timeout: 8000,
        success: (res) => {
          try {
            const arr = res && res.data;
            const e0 = arr && arr[0];
            if (!e0 || !e0.basetime || !e0.validtime) { fail1('形式不明'); return; }
            step1Done = true;
            this.setLine('L3', 'JMA targetTimes: OK ' + e0.validtime);
            const url = 'https://www.jma.go.jp/bosai/jmatile/data/nowc/' + e0.basetime
              + '/none/' + e0.validtime + '/surf/hrpns/' + z + '/' + tx + '/' + ty + '.png';
            let step2Done = false;
            const fail2 = (why) => {
              if (step2Done) return;
              step2Done = true;
              this.setLine('L4', 'tile arraybuffer: NG ' + why);
              this.setLine('L7', '判定: 手動デコード経路なし');
            };
            setTimeout(() => fail2('timeout'), 9000);
            wx.request({
              url: url,
              method: 'GET',
              responseType: 'arraybuffer',
              timeout: 8000,
              success: (r2) => {
                try {
                  const d = r2 && r2.data;
                  const u8 = d ? new Uint8Array(d) : null;
                  if (!u8 || !u8.length) { fail2('空'); return; }
                  step2Done = true;
                  const sig = (u8[0] === 137 && u8[1] === 80 && u8[2] === 78 && u8[3] === 71) ? 'PNG' : '非PNG';
                  this.setLine('L4', 'tile: ' + u8.length + 'B ' + sig + ' z10/' + tx + '/' + ty);
                  this.setLine('L7', '判定: 手動デコード経路あり');
                } catch (e) { fail2('throw'); }
              },
              fail: () => fail2('fail')
            });
          } catch (e) { fail1('throw'); }
        },
        fail: () => fail1('fail')
      });
    } catch (e) { fail1('throw'); }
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
