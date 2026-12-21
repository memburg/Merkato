const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

function makeClassList() {
  const set = new Set();
  return {
    add(name) { set.add(name); },
    remove(name) { set.delete(name); },
  };
}

function makeGroup() {
  return { classList: makeClassList(), offsetWidth: 0 };
}

function makeElement(id) {
  const listeners = {};
  const el = {
    id,
    value: '',
    textContent: '',
    lang: '',
    style: {},
    scrollTop: 0,
    scrollHeight: 0,
    offsetHeight: 0,
    clientHeight: 0,
    addEventListener(type, fn) { (listeners[type] ||= []).push(fn); },
    emit(type, ...args) { (listeners[type] || []).forEach((fn) => fn(...args)); },
    appendChild() {},
    getBoundingClientRect() { return { top: 0, left: 0, bottom: 0, right: 0 }; },
    focus() {},
    select() {},
    closest() { return makeGroup(); },
    options: [],
    selectedIndex: 0,
  };
  return el;
}

function makeSelect(id, values, initial) {
  const el = makeElement(id);
  el.options = values.map((value) => ({
    value,
    textContent: value === 'X' ? 'X-system' : value,
  }));
  let current = initial;
  Object.defineProperty(el, 'value', {
    get() { return current; },
    set(next) {
      if (el.options.some((o) => o.value === next)) current = next;
    },
  });
  Object.defineProperty(el, 'selectedIndex', {
    get() { return el.options.findIndex((o) => o.value === current); },
  });
  return el;
}

const scripts = ['Esperanto', 'Cyrillic', 'Georgian', 'X'];
const source = makeElement('source');
const result = makeElement('result');
const sourceHighlight = makeElement('source-highlight');
const resultHighlight = makeElement('result-highlight');
const sourceOption = makeSelect('source-option', scripts, 'Esperanto');
const resultOption = makeSelect('result-option', scripts, 'Cyrillic');
const swap = makeElement('swap');
const copy = makeElement('copy');
const clear = makeElement('clear');
const status = makeElement('status');

const elements = {
  source,
  result,
  'source-highlight': sourceHighlight,
  'result-highlight': resultHighlight,
  'source-option': sourceOption,
  'result-option': resultOption,
  swap,
  copy,
  clear,
  status,
};

const storage = new Map();
global.document = {
  getElementById(id) { return elements[id]; },
  createElement() {
    return {
      className: '',
      textContent: '',
      classList: { add() {}, remove() {} },
      getClientRects() { return []; },
    };
  },
  createTextNode(text) { return { textContent: text }; },
  execCommand() { return false; },
};
global.localStorage = {
  getItem(key) { return storage.has(key) ? storage.get(key) : null; },
  setItem(key, value) { storage.set(key, value); },
  removeItem(key) { storage.delete(key); },
};
global.setTimeout = () => 0;
global.clearTimeout = () => {};

vm.runInThisContext(fs.readFileSync('src/app.js', 'utf8'), { filename: 'src/app.js' });

function convert(from, to, text) {
  sourceOption.value = from;
  resultOption.value = to;
  source.value = text;
  source.emit('input');
  return result.value;
}

const esperanto = 'Merkato ĉĝĥĵŝŭ ĈĜĤĴŜŬ';
const expectedX = 'Merkato cxgxhxjxsxux CxGxHxJxSxUx';
assert.equal(convert('Esperanto', 'X', esperanto), expectedX);
assert.equal(convert('X', 'Esperanto', expectedX), esperanto);
assert.equal(convert('X', 'Esperanto', 'Cx CX cx'), 'Ĉ Ĉ ĉ');
assert.equal(convert('X', 'Esperanto', 'Mi sxatas danci iomete'), 'Mi ŝatas danci iomete');
assert.equal(sourceHighlight._words.length, 4);
assert.equal(resultHighlight._words.length, 4);
assert.equal(convert('Cyrillic', 'Esperanto', 'Ми схатас'), 'Mi sĥatas');
assert.equal(convert('Cyrillic', 'Esperanto', 'Ми сxатас'), 'Mi ŝatas');

assert.equal(convert('Esperanto', 'Georgian', 'Merkato ĈĜ'), 'Მერკატო ᲩᲯ');
assert.equal(convert('Georgian', 'Esperanto', 'Მერკატო ᲩᲯ'), 'Merkato ĈĜ');
assert.equal(convert('Esperanto', 'Georgian', 'ĉĝĥĵŝŭ cĉ fp j v z'), 'ჩჯხჟშჳ ცჩ ფპ ჲ ვ ზ');

const decomposed = esperanto.normalize('NFD');
assert.notEqual(decomposed, esperanto);
assert.equal(convert('Esperanto', 'X', decomposed), expectedX);
assert.equal(convert('Esperanto', 'Cyrillic', decomposed), convert('Esperanto', 'Cyrillic', esperanto));

const passthrough = '👨‍👩‍👧‍👦 مرحبا 日本語';
assert.equal(convert('Esperanto', 'Cyrillic', passthrough), passthrough);
assert.equal(convert('Esperanto', 'X', passthrough), passthrough);

const phrase = 'Merkato ĉĝĥĵŝŭ ';
const repeated = { text: phrase.repeat(2000), x: 'Merkato cxgxhxjxsxux '.repeat(2000) };
assert.equal(convert('Esperanto', 'X', repeated.text), repeated.x);
assert.equal(convert('X', 'Esperanto', repeated.x), repeated.text);

for (const script of scripts) {
  assert.equal(convert(script, script, 'cx CX ĉ Ĉ Merkato'), 'cx CX ĉ Ĉ Merkato');
}

const samples = {};
for (const script of scripts) {
  samples.Esperanto = esperanto;
  samples[script] = convert('Esperanto', script, esperanto);
}

for (const from of scripts) {
  for (const to of scripts) {
    const converted = convert(from, to, samples[from]);
    assert.equal(convert(to, from, converted), samples[from], `${from} -> ${to} -> ${from}`);
  }
}

sourceOption.value = 'Esperanto';
resultOption.value = 'Cyrillic';
source.value = 'Merkato';
source.emit('input');
const cyrillic = result.value;
swap.emit('click');
assert.equal(source.value, cyrillic);
assert.equal(result.value, 'Merkato');
assert.equal(sourceOption.value, 'Cyrillic');
assert.equal(resultOption.value, 'Esperanto');

const saved = JSON.parse(storage.get('merkato-draft'));
assert.deepEqual(saved, { source: cyrillic, from: 'Cyrillic', to: 'Esperanto' });

global.confirm = () => false;
clear.emit('click');
assert.equal(source.value, cyrillic);
assert.equal(result.value, 'Merkato');

global.confirm = () => true;
clear.emit('click');
assert.equal(source.value, '');
assert.equal(result.value, '');
assert.equal(storage.has('merkato-draft'), false);
assert.equal(source.lang, 'und-Cyrl');
assert.equal(result.lang, 'eo');
assert.equal(copy.disabled, true);

copy.emit('click');
assert.equal(status.textContent, 'Nothing to copy');

source.value = 'Merkato';
source.emit('input');
assert.equal(copy.disabled, false);
source.scrollTop = 60;
source.emit('scroll');
assert.equal(result.scrollTop, 60);
result.scrollTop = 90;
result.emit('scroll');
assert.equal(source.scrollTop, 90);
global.navigator = { clipboard: { writeText() { throw new Error('blocked'); } } };
copy.emit('click');
assert.equal(status.textContent, 'Copy failed. Select the text and copy manually.');
assert.equal(copy.textContent, 'Copy failed');

console.log('All conversion checks passed');
