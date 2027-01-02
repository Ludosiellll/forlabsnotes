const SIZE = 10;
const LIMIT = 20;
const results = document.getElementById('results');

// Целые случайные числа от -LIMIT до LIMIT
function createArray() {
  return Array.from({ length: SIZE }, () =>
    Math.floor(Math.random() * (2 * LIMIT + 1)) - LIMIT);
}

// Элементы между минимумом и максимумом, не включая их
function getBetween(arr) {
  const min = arr.indexOf(Math.min(...arr));
  const max = arr.indexOf(Math.max(...arr));
  return arr.slice(Math.min(min, max) + 1,
    Math.max(min, max));
}

function getProduct(arr) {
  return arr.reduce((product, item) => product * item, 1);
}

// Новый массив: первая половина по возрастанию
function sortFirstHalf(arr) {
  const half = arr.length / 2;
  const first = arr.slice(0, half).sort((a, b) => a - b);
  return [...first, ...arr.slice(half)];
}

// Подпись и значение на странице и в консоли
function show(label, value) {
  const term = document.createElement('dt');
  const data = document.createElement('dd');
  term.textContent = label;
  data.textContent = value;
  results.append(term, data);
  console.log(`${label}: ${value}`);
}

function run() {
  const arr = createArray();
  const between = getBetween(arr);
  const empty = between.length === 0;

  results.replaceChildren();
  show('Исходный массив', arr.join(', '));
  show('Минимальный элемент', Math.min(...arr));
  show('Максимальный элемент', Math.max(...arr));
  show('Элементы между ними',
    empty ? 'нет' : between.join(', '));
  show('Произведение',
    empty ? 'не вычисляется' : getProduct(between));
  show('Первая половина отсортирована',
    sortFirstHalf(arr).join(', '));
}

document.getElementById('run')
  .addEventListener('click', run);
