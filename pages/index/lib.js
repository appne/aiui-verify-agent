// vrf-b46 probe module. If the ink runtime ever executes
// this file (via a require() from the page), it leaves
// traces on every channel we can think of: a global flag,
// a global function, and the CommonJS exports (guarded -
// if `module` is undefined in this runtime, assigning to
// it must not kill the file before the globals are set).
globalThis.__lib46 = 'LIB-GLOBAL-46';
globalThis.__lib46add = function (a, b) { return a + b; };
try {
  module.exports = {
    marker: 'LIB-OK-46',
    add: function (a, b) { return a + b; }
  };
} catch (e) {}
try {
  exports.marker2 = 'LIB-EXPORTS-46';
} catch (e) {}
