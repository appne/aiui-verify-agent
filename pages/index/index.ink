<script def>
{
  "title": "kensho"
}
</script>

<script setup>
// vrf-b36 (2026-11-27): connectivity matrix probe. From an
// AIUI page, try five destinations and show OK/status/ms
// or NG for each, so the reachability matrix can be read
// in both glasses network states (Wi-Fi OFF = phone-relayed
// path, Wi-Fi ON = direct via the home AP). Background:
// the 2026-11-27 swb-b2 check proved the laptop listener's
// Tailscale address is reachable only with Wi-Fi OFF.
//   T1 listener via Tailscale (POST /switchbot/status)
//   T2 laptop LAN address, same port (listener binds the
//      tailnet address only today — records refused/timeout)
//   T3 home router admin page (LAN service sample)
//   T4 public HTTPS (GitHub raw agents.json)
//   T5 public HTTP (example.com)
// Tap = run again. BACK is not consumed (exits).
const TARGETS = [
  { key: 'T1', label: 'T1 リスナー(tailnet)', url: 'http://100.124.235.107:18765/switchbot/status', method: 'POST', header: { 'X-Talk-Token': 'gchat-4c1d9a72', 'content-type': 'application/json' }, data: {} },
  { key: 'T2', label: 'T2 PC-LAN:18765', url: 'http://192.168.0.109:18765/probe', method: 'GET' },
  { key: 'T3', label: 'T3 ルーター(LAN)', url: 'http://192.168.0.1/', method: 'GET' },
  { key: 'T4', label: 'T4 公開HTTPS', url: 'https://raw.githubusercontent.com/appne/aiui-agents/main/agents.json', method: 'GET' },
  { key: 'T5', label: 'T5 公開HTTP', url: 'http://example.com/', method: 'GET' }
];
export default {
  data: {
    build: 'vrf-b36',
    head: '接続マトリクス',
    footLine: '',
    L0: '', L1: '', L2: '', L3: '', L4: '', L5: '', L6: '', L7: '',
    L0c: 'ln', L1c: 'ln', L2c: 'ln', L3c: 'ln',
    L4c: 'ln', L5c: 'ln', L6c: 'ln', L7c: 'ln'
  },
  _results: {},
  _idx: 0,
  _running: false,
  _conn: '?',
  onLoad() {
    try {
      const c = (typeof navigator !== 'undefined') ? navigator.connection : null;
      this._conn = c ? String(c.type || c.effectiveType || '?') : 'n/a';
    } catch (e) { this._conn = 'err'; }
    this.runAll();
  },
  render() {
    const lines = [];
    lines.push('conn: ' + this._conn);
    for (let i = 0; i < TARGETS.length; i++) {
      const t = TARGETS[i];
      const r = this._results[t.key];
      lines.push(t.label + ' ' + (r || (this._running && i === this._idx ? '計測中…' : '—')));
    }
    lines.push(this._running ? '計測中… ' + this._idx + '/' + TARGETS.length
      : '完了 タップ:再計測');
    const patch = { footLine: this.data.build + ' Wi-Fi状態を変えて再計測' };
    for (let k = 0; k < 8; k++) {
      patch['L' + k] = lines[k] || '';
      patch['L' + k + 'c'] = patch['L' + k] ? 'ln' : 'ln gone';
    }
    this.setData(patch);
  },
  runAll() {
    if (this._running) return;
    this._results = {};
    this._idx = 0;
    this._running = true;
    this.render();
    this.next();
  },
  next() {
    if (this._idx >= TARGETS.length) {
      this._running = false;
      this.render();
      return;
    }
    const t = TARGETS[this._idx];
    const t0 = Date.now();
    let settled = false;
    const done = (txt) => {
      if (settled) return;
      settled = true;
      this._results[t.key] = txt;
      this._idx++;
      this.render();
      this.next();
    };
    try {
      wx.request({
        url: t.url,
        method: t.method || 'GET',
        header: t.header || {},
        data: t.data || {},
        timeout: 8000,
        success: (res) => {
          done('OK ' + ((res && res.statusCode) || '?') + ' ' + (Date.now() - t0) + 'ms');
        },
        fail: () => { done('NG ' + (Date.now() - t0) + 'ms'); }
      });
    } catch (e) {
      done('NG throw');
      return;
    }
    setTimeout(() => { done('NG timeout'); }, 9000);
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
