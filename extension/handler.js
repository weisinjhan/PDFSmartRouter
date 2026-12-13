(async function () {
  'use strict';
  var status = document.getElementById('status');
  var actions = document.getElementById('actions');
  var save = document.getElementById('save');
  var view = document.getElementById('view');
  function fallback() {
    chrome.mimeHandler.abortAndFallbackToNativeHandler();
  }
  try {
    if (!chrome.mimeHandler || !chrome.mimeHandler.getStreamInfo) throw new Error('API unavailable');
    var info = await chrome.mimeHandler.getStreamInfo();
    // The stream URL is single-use: do not re-request the original URL.
    var response = await fetch(info.streamUrl);
    if (!response.ok) throw new Error('Stream unavailable');
    var data = await response.arrayBuffer();
    if (PdfSmartDetector.classify(data) !== 'candidate') {
      fallback();
      return;
    }
    status.textContent = '發現疑似 Microsoft IRM 特徵，尚未確認為 MIP；請自行選擇。';
    actions.hidden = false;
    view.addEventListener('click', fallback, { once: true });
    save.addEventListener('click', function () {
      // A user gesture is mandatory. Never hand an unverified file to an app.
      var url = URL.createObjectURL(new Blob([data], { type: 'application/pdf' }));
      var a = document.createElement('a');
      a.href = url;
      a.download = 'protected-document.pdf'; // Never reuse an untrusted URL as a filename.
      document.body.appendChild(a);
      a.click();
      a.remove();
      setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
      status.textContent = '已要求 Chrome 下載。請手動確認結果並以預設閱讀器開啟。';
      save.disabled = true;
    }, { once: true });
  } catch (_) {
    status.textContent = '無法分析 PDF，將交回 Chrome 原生檢視器。';
    if (chrome.mimeHandler && chrome.mimeHandler.abortAndFallbackToNativeHandler) fallback();
  }
})();