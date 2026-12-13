/* Conservative, experimental signature only; NOT an authoritative MIP detector. */
(function (root) {
  'use strict';
  function classify(buffer) {
    if (!(buffer instanceof ArrayBuffer)) return 'invalid';
    var bytes = new Uint8Array(buffer);
    if (bytes.length < 8 || String.fromCharCode.apply(null, bytes.subarray(0, 5)) !== '%PDF-') return 'invalid';
    // PDF names may occur in objects, metadata or even page content. A match is
    // only a *candidate*, never proof that MIP protection is actually present.
    // Match raw ASCII bytes without converting or logging document text.
    var needle = new TextEncoder().encode('/MicrosoftIRMServices');
    outer: for (var i = 0; i <= bytes.length - needle.length; i++) {
      if (bytes[i] !== needle[0]) continue;
      for (var j = 1; j < needle.length; j++) {
        if (bytes[i + j] !== needle[j]) continue outer;
      }
      return 'candidate';
    }
    return 'unknown';
  }
  root.PdfSmartDetector = { classify: classify };
})(typeof module !== 'undefined' && module.exports ? module.exports : globalThis);