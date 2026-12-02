// Dev mode for the invisible watermark (#watermark).
//   ?dev=1  -> show it (remembered in localStorage)
//   ?dev=0  -> hide it again
//   Console: toggleWatermark()
(function () {
  var KEY = 'devWatermark';
  var root = document.documentElement;
  var dev = new URLSearchParams(window.location.search).get('dev');

  try {
    if (dev === '1') localStorage.setItem(KEY, '1');
    if (dev === '0') localStorage.removeItem(KEY);
    if (localStorage.getItem(KEY) === '1') root.classList.add('dev-watermark');
  } catch (e) {
    if (dev === '1') root.classList.add('dev-watermark');
  }

  window.toggleWatermark = function () {
    var on = root.classList.toggle('dev-watermark');
    try {
      on ? localStorage.setItem(KEY, '1') : localStorage.removeItem(KEY);
    } catch (e) {}
    return on;
  };
})();
