const test = require('node:test');
const assert = require('node:assert/strict');
const { PdfSmartDetector } = require('../extension/detector.js');
const encode = s => new TextEncoder().encode(s).buffer;
test('does not assert unprotected PDF is MIP', () => {
  assert.equal(PdfSmartDetector.classify(encode('%PDF-1.7\nplain')), 'unknown');
});
test('recognizes only a candidate, not a verified protection state', () => {
  assert.equal(PdfSmartDetector.classify(encode('%PDF-1.7\n/Filter /MicrosoftIRMServices')), 'candidate');
});
test('rejects invalid data and does not classify an ordinary password encryption as MIP', () => {
  assert.equal(PdfSmartDetector.classify(encode('not a PDF')), 'invalid');
  assert.equal(PdfSmartDetector.classify(encode('%PDF-1.7\n/Encrypt << /Filter /Standard >>')), 'unknown');
  assert.equal(PdfSmartDetector.classify(null), 'invalid');
});