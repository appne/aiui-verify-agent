<script def>
{
  "navigationBarTitleText": "Kensho"
}
</script>

<script setup>
// vrf-b45: fixed clock overlay probe for odekake. Open
// questions: (1) does position:absolute work in ink pages
// (an element pinned to the page's top-right corner,
// overlaying the flow content)? (2) does position:fixed
// work? (3) does an absolutely positioned sibling paint
// ABOVE a scroll-view's content? (4) how tall is the page
// viewport (100vh) in px — the ruler rows are 20 px each
// in flow after a 20 px title and a 150 px scroll-view,
// so the last visible ruler row gives the visible height:
// Rk ends at 170 + 20k px.
// The ABS text carries a tick counter (updates every
// 5 s) to prove the overlay is a live element.
export default {
  data: {
    build: 'vrf-b45',
    absText: 'ABS 0'
  },
  _n: 0,
  onLoad() {
    setInterval(() => {
      this._n++;
      this.setData({ absText: 'ABS ' + this._n });
    }, 5000);
  }
}
</script>

<page>
  <view class="container">
    <text class="title">vrf-b45 position probe</text>
    <scroll-view class="sv" scroll-y="true">
      <text class="srow">S01</text>
      <text class="srow">S02</text>
      <text class="srow">S03</text>
      <text class="srow">S04</text>
      <text class="srow">S05</text>
      <text class="srow">S06</text>
      <text class="srow">S07</text>
      <text class="srow">S08</text>
      <text class="srow">S09</text>
      <text class="srow">S10</text>
      <text class="srow">S11</text>
      <text class="srow">S12</text>
      <text class="srow">S13</text>
      <text class="srow">S14</text>
      <text class="srow">S15</text>
    </scroll-view>
    <text class="rrow">R01</text>
    <text class="rrow">R02</text>
    <text class="rrow">R03</text>
    <text class="rrow">R04</text>
    <text class="rrow">R05</text>
    <text class="rrow">R06</text>
    <text class="rrow">R07</text>
    <text class="rrow">R08</text>
    <text class="rrow">R09</text>
    <text class="rrow">R10</text>
    <text class="rrow">R11</text>
    <text class="rrow">R12</text>
    <text class="rrow">R13</text>
    <text class="rrow">R14</text>
    <text class="rrow">R15</text>
    <text class="rrow">R16</text>
    <text class="rrow">R17</text>
    <text class="rrow">R18</text>
    <text class="rrow">R19</text>
    <text class="rrow">R20</text>
    <text class="rrow">R21</text>
    <text class="rrow">R22</text>
    <text class="rrow">R23</text>
    <text class="rrow">R24</text>
    <text class="rrow">R25</text>
    <text class="absTR">{{ absText }}</text>
    <text class="fixTR">FIX</text>
    <text class="absSV">OVL</text>
  </view>
</page>

<style>
.container {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  justify-content: flex-start;
  height: 100vh;
  padding: 0px;
}

.title {
  color: #40FF5E;
  font-size: 15px;
  line-height: 20px;
}

.sv {
  width: 448px;
  height: 150px;
}

.srow {
  color: #40FF5E99;
  font-size: 15px;
  line-height: 20px;
}

.rrow {
  color: #40FF5E;
  font-size: 13px;
  line-height: 20px;
}

.absTR {
  position: absolute;
  top: 0px;
  right: 0px;
  color: #40FF5E;
  font-size: 15px;
  line-height: 20px;
}

.fixTR {
  position: fixed;
  top: 26px;
  right: 0px;
  color: #40FF5E;
  font-size: 15px;
  line-height: 20px;
}

.absSV {
  position: absolute;
  top: 20px;
  right: 0px;
  color: #40FF5E;
  font-size: 15px;
  line-height: 20px;
}
</style>
