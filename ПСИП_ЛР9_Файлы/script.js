const VARIANT = 14;
const STUDENT = 'Лабынцева Дениса Янушевича';

const form = document.getElementById('trip');
const result = document.getElementById('result');
const clock = document.getElementById('clock');
const inputs = form.querySelectorAll('input');

// Шапка и подвал
document.getElementById('header').textContent =
  `Вариант ${VARIANT}. Работа ${STUDENT}`;

function showTime() {
  clock.textContent = new Date().toLocaleString('ru-RU');
}

// Текст ошибки или пустая строка, если число подходит
function getError(text) {
  if (text === '') {
    return 'Введите число';
  }
  if (!Number.isFinite(Number(text))) {
    return 'Нужно число, например 7,5';
  }
  if (Number(text) <= 0) {
    return 'Число должно быть больше нуля';
  }
  return '';
}

function showError(input, message) {
  const id = `${input.id}-error`;
  document.getElementById(id).textContent = message;
  input.setAttribute('aria-invalid', message !== '');
}

// Число из поля или null, если введено неверно
function readNumber(input) {
  const text = input.value
    .replace(/\s/g, '')
    .replace(',', '.');
  const message = getError(text);
  showError(input, message);
  return message === '' ? Number(text) : null;
}

function format(number, digits = 0) {
  return number.toLocaleString('ru-RU', {
    minimumFractionDigits: digits,
    maximumFractionDigits: 2
  });
}

function calculate(event) {
  event.preventDefault();
  const [distance, rate, price] =
    Array.from(inputs, readNumber);

  if (distance === null || rate === null || price === null) {
    result.innerHTML = '';
    form.querySelector('[aria-invalid="true"]').focus();
    return;
  }

  const fuel = distance * rate / 100;
  const cost = fuel * price;

  result.innerHTML = `
    <p>Понадобится топлива
      <b>${format(fuel)} л</b>
      <small>${format(distance)} км ×
        ${format(rate)} л / 100</small></p>
    <p>Поездка обойдётся в
      <b>${format(cost, 2)} BYN</b>
      <small>${format(fuel)} л ×
        ${format(price, 2)} BYN</small></p>`;
  console.log('Топливо, л:', fuel, 'Стоимость, BYN:', cost);
}

// Основной сценарий: пустая форма, курсор в первом поле
function start() {
  form.reset();
  result.innerHTML = '';
  inputs.forEach((input) => showError(input, ''));
  inputs[0].focus();
}

form.addEventListener('submit', calculate);
document.getElementById('restart')
  .addEventListener('click', start);

showTime();
setInterval(showTime, 1000);
start();
