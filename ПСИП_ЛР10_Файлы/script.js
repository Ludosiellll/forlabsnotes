// Число из окна ввода или NaN, если ввод отменён или пуст
function readNumber(message) {
  const text = prompt(message);
  if (text === null || text.trim() === '') {
    return NaN;
  }
  return Number(text.replace(',', '.'));
}

function show(text) {
  console.log(text);
  alert(text);
}

// Задача 1. Стоимость разговора по телефону
function callCost() {
  const minutes = readNumber('Длительность разговора, мин');
  if (!Number.isFinite(minutes) || minutes <= 0) {
    show('Длительность должна быть числом больше нуля');
    return;
  }

  const code = readNumber('Код города: 17 – Минск, ' +
    '162 – Брест, 232 – Гомель, 152 – Гродно, ' +
    '212 – Витебск, 222 – Могилёв');
  let city;
  let tariff; // BYN за минуту

  switch (code) {
    case 17:
      city = 'Минск';
      tariff = 0.05;
      break;
    case 162:
      city = 'Брест';
      tariff = 0.12;
      break;
    case 232:
      city = 'Гомель';
      tariff = 0.10;
      break;
    case 152:
      city = 'Гродно';
      tariff = 0.12;
      break;
    case 212:
      city = 'Витебск';
      tariff = 0.11;
      break;
    case 222:
      city = 'Могилёв';
      tariff = 0.08;
      break;
    default:
      show('Города с таким кодом нет в списке');
      return;
  }

  const cost = (minutes * tariff).toFixed(2);
  show(`${city}, ${minutes} мин по ` +
    `${tariff.toFixed(2)} BYN. ` +
    `Стоимость разговора: ${cost} BYN`);
}

// Задача 2. Цифры числа идут по возрастанию?
function checkDigits() {
  const n = readNumber('Натуральное число N');
  if (!Number.isSafeInteger(n) || n <= 0) {
    show('Нужно натуральное число');
    return;
  }

  let rest = n;
  let next = 10; // цифра справа от текущей
  let ascending = true;

  while (rest > 0) {
    const digit = rest % 10;
    if (digit >= next) {
      ascending = false;
      break;
    }
    next = digit;
    rest = Math.floor(rest / 10);
  }

  show(ascending
    ? `${n}: цифры расположены по возрастанию`
    : `${n}: цифры расположены не по возрастанию`);
}

document.getElementById('call')
  .addEventListener('click', callCost);
document.getElementById('digits')
  .addEventListener('click', checkDigits);
