<script def>
{
  "navigationBarTitleText": "Kensho"
}
</script>

<script setup>
// vrf-b46: can an ink page load a sibling JS file? The
// page tries require() in four path forms against
// pages/index/lib.js, each in try/catch, and reports:
// typeof require, each attempt's outcome (the lib's
// marker + add(3,4) when it returns the exports), and
// whether the lib's global traces appeared (proof the
// file executed even if the exports did not come back).
// Static import is deliberately NOT tested here - it
// cannot be try/caught, so a failure would sink the
// whole page and waste the require results.
export default {
  data: {
    build: 'vrf-b46',
    l1: '...',
    l2: '...',
    l3: '...',
    l4: '...',
    l5: '...',
    l6: '...'
  },
  onLoad() {
    const out = {};
    const fmt = (m) => {
      if (m && typeof m === 'object' && m.marker) {
        let s = 'OK ' + m.marker;
        try { s += ' add=' + m.add(3, 4); } catch (e) {}
        return s;
      }
      return 'RET ' + typeof m;
    };
    const attempt = (label, fn) => {
      try { return label + ': ' + fmt(fn()); }
      catch (e) { return label + ': ERR ' + String((e && e.message) || e).slice(0, 34); }
    };
    out.l1 = 'typeof require: ' + typeof require;
    out.l2 = attempt('./lib.js', () => require('./lib.js'));
    out.l3 = attempt('./lib', () => require('./lib'));
    out.l4 = attempt('/pages/index/lib.js', () => require('/pages/index/lib.js'));
    out.l5 = attempt('pages/index/lib.js', () => require('pages/index/lib.js'));
    let g = 'global: ' + (typeof globalThis.__lib46 !== 'undefined' ? globalThis.__lib46 : 'none');
    try { g += ' gadd=' + globalThis.__lib46add(3, 4); } catch (e) { g += ' gadd ERR'; }
    out.l6 = g;
    this.setData(out);
  }
}
</script>

<page>
  <view class="container">
    <text class="title">vrf-b46 require probe</text>
    <text class="row">{{ l1 }}</text>
    <text class="row">{{ l2 }}</text>
    <text class="row">{{ l3 }}</text>
    <text class="row">{{ l4 }}</text>
    <text class="row">{{ l5 }}</text>
    <text class="row">{{ l6 }}</text>
  </view>
</page>

<style>
.container {
  background: #000000;
  padding: 12px;
}

.title {
  color: #40FF5E;
  font-size: 17px;
  line-height: 24px;
}

.row {
  color: #40FF5E;
  font-size: 14px;
  line-height: 21px;
}
</style>
