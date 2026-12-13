<script def>
{
  "navigationBarTitleText": "Kensho"
}
</script>

<script setup>
// vrf-b49: camera capture probe.
// Q: can an AIUI page actually take a photo?
// wx.media had createCameraContext + getRecorderManager
// (2026-10-31 census). Tap = try takePhoto routes.
export default {
  data: {
    build: 'vrf-b49',
    l1: '...', l2: '...', l3: '...', l4: '...',
    l5: 'tap = takePhoto', l6: '', l7: '', l8: ''
  },
  onLoad() {
    const out = {};
    try {
      const m = (typeof wx !== 'undefined' && wx.media) || null;
      out.l1 = 'wx.media: ' + (m ? Object.keys(m).join(',') : 'none');
      if (m && m.createCameraContext) {
        try {
          this._ctx = m.createCameraContext();
          let names = [];
          let o = this._ctx;
          for (let d = 0; d < 3 && o; d++) { names = names.concat(Object.getOwnPropertyNames(o)); o = Object.getPrototypeOf(o); }
          out.l2 = 'ctx: ' + names.join(',').slice(0, 90);
          out.l3 = 'ctx.takePhoto: ' + typeof (this._ctx && this._ctx.takePhoto);
        } catch (e) { out.l2 = 'ctx ERR ' + String((e && e.message) || e).slice(0, 40); }
      }
      out.l4 = 'getUserMedia: ' + typeof (navigator.mediaDevices && navigator.mediaDevices.getUserMedia)
        + ' chooseImage: ' + typeof (typeof wx !== 'undefined' && wx.chooseImage);
    } catch (e) { out.l1 = 'ERR ' + String((e && e.message) || e).slice(0, 40); }
    this.setData(out);
  },
  shoot() {
    const set = (k, v) => { const o = {}; o[k] = v; this.setData(o); };
    set('l5', 'shooting...');
    const done = (tag) => (res) => set('l6', tag + ' OK ' + JSON.stringify(res || {}).slice(0, 70));
    const fail = (tag) => (err) => set('l6', tag + ' NG ' + JSON.stringify(err || {}).slice(0, 70));
    try {
      if (this._ctx && this._ctx.takePhoto) {
        this._ctx.takePhoto({ quality: 'normal', success: done('ctx.takePhoto'), fail: fail('ctx.takePhoto') });
        set('l7', 'called ctx.takePhoto');
        setTimeout(() => set('l8', '3s: no callback yet?'), 3000);
        setTimeout(() => set('l8', '10s: still none'), 10000);
        return;
      }
    } catch (e) { set('l6', 'throw ' + String((e && e.message) || e).slice(0, 50)); return; }
    set('l6', 'no takePhoto route');
  },
  onKeyUp(event) {
    const code = event && event.code;
    if (code === 'Enter' || code === 'Shortcut') {
      if (event.preventDefault) event.preventDefault();
      this.shoot();
    }
  }
};
</script>

<page>
  <view class="container">
    <text class="head">kensho {{ build }}</text>
    <text class="line">{{ l1 }}</text>
    <text class="line">{{ l2 }}</text>
    <text class="line">{{ l3 }}</text>
    <text class="line">{{ l4 }}</text>
    <text class="line">{{ l5 }}</text>
    <text class="line">{{ l6 }}</text>
    <text class="line">{{ l7 }}</text>
    <text class="line">{{ l8 }}</text>
  </view>
</page>

<style>
.container {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  justify-content: flex-start;
  padding: 6px;
}
.head {
  color: #40FF5E;
  font-size: 20px;
  line-height: 24px;
  width: 436px;
}
.line {
  color: #40FF5E;
  font-size: 16px;
  line-height: 20px;
  width: 436px;
}
</style>
