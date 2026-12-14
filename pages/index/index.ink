<script def>
{
  "navigationBarTitleText": "Kensho"
}
</script>

<script setup>
// vrf-b50: camera capture probe.
// Q: can an AIUI page actually take a photo?
// wx.media had createCameraContext + getRecorderManager
// (2026-10-31 census). Tap = try takePhoto routes.
export default {
  data: {
    build: 'vrf-b50',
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
  async shoot() {
    const set = (k, v) => { const o = {}; o[k] = v; this.setData(o); };
    set('l5', 'shooting (promise)...');
    try {
      const photo = await this._ctx.takePhoto({
        quality: 'high', mode: 'default', enableSystemPreview: true
      });
      const n = photo && photo.data ? photo.data.byteLength : -1;
      set('l6', 'OK bytes=' + n + ' mime=' + (photo && photo.mimeType));
      try {
        const b64 = wx.arrayBufferToBase64(photo.data);
        set('l7', 'base64 len=' + b64.length + ' head=' + b64.slice(0, 16));
      } catch (e) { set('l7', 'b64 ERR ' + String((e && e.message) || e).slice(0, 40)); }
    } catch (e) {
      set('l6', 'NG ' + String((e && e.message) || e).slice(0, 60));
    }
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
