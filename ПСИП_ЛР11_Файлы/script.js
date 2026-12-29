const MS_IN_MINUTE = 60 * 1000;
const MS_IN_DAY = 24 * 60 * MS_IN_MINUTE;

// Задание 1 (String). Пробелы подряд заменяются одним
function collapseSpaces(text) {
  return text.replace(/ {2,}/g, ' ');
}

// Задание 2 (Array). Объект вида { оценка: количество }
function countMarks(marks) {
  return marks.reduce((counts, mark) => {
    counts[mark] = (counts[mark] ?? 0) + 1;
    return counts;
  }, {});
}

// Задание 3 (Date). Минуты отсчитываются от нулевой даты
function formatMinutes(minutes) {
  const date = new Date(minutes * MS_IN_MINUTE);
  const days = Math.floor(date.getTime() / MS_IN_DAY);
  return `Дни: ${days}, Часы: ${date.getUTCHours()}, ` +
    `Минуты: ${date.getUTCMinutes()}`;
}

function show(id, text) {
  const output = document.getElementById(`${id}-result`);
  output.textContent = text;
}

function run(event) {
  event.preventDefault();
  const { text, marks, minutes } = event.target.elements;

  const clean = collapseSpaces(text.value);
  console.log('Задание 1:', clean);
  show('text', clean);

  const list = marks.value.split(',').map(Number);
  const isMark = (m) =>
    Number.isInteger(m) && m >= 1 && m <= 10;
  if (list.every(isMark)) {
    const counts = countMarks(list);
    console.log('Задание 2:', counts);
    show('marks', Object.entries(counts)
      .map(([mark, count]) => `${mark} – ${count}`)
      .join(', '));
  } else {
    show('marks', 'Нужны целые оценки от 1 до 10');
  }

  if (/^\d{1,9}$/.test(minutes.value.trim())) {
    const time = formatMinutes(Number(minutes.value));
    console.log('Задание 3:', time);
    show('minutes', time);
  } else {
    show('minutes', 'Нужно целое число минут');
  }
}

document.getElementById('tasks')
  .addEventListener('submit', run);
