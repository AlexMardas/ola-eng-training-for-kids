'use strict';

const formatter = new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Europe/Warsaw', year: 'numeric', month: '2-digit', day: '2-digit',
  hour: '2-digit', minute: '2-digit', second: '2-digit', hourCycle: 'h23',
});

function warsawParts(instant) {
  const parts = Object.fromEntries(formatter.formatToParts(instant).map((part) => [part.type, part.value]));
  return {year: +parts.year, month: +parts.month, day: +parts.day, hour: +parts.hour, minute: +parts.minute, second: +parts.second};
}

function warsawInstant(date, hour, minute) {
  const target = Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate(), hour, minute);
  let guess = target;
  for (let i = 0; i < 3; i++) {
    const p = warsawParts(new Date(guess));
    guess += target - Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute, p.second);
  }
  return new Date(guess);
}

function nextWeekend(reference, isInitial) {
  const p = warsawParts(reference);
  const day = new Date(Date.UTC(p.year, p.month - 1, p.day));
  const weekday = day.getUTCDay() || 7;
  day.setUTCDate(day.getUTCDate() - weekday + 1);
  // After the last lesson, start with the following calendar week.
  if (!isInitial) day.setUTCDate(day.getUTCDate() + 7);
  let saturday = new Date(day);
  saturday.setUTCDate(saturday.getUTCDate() + 5);
  if (isInitial && warsawInstant(saturday, 10, 30) <= reference) {
    saturday.setUTCDate(saturday.getUTCDate() + 7);
  }
  const sunday = new Date(saturday);
  sunday.setUTCDate(sunday.getUTCDate() + 1);
  return [saturday, sunday].map((date) => ({
    date: date.toISOString().slice(0, 10),
    start: warsawInstant(date, 10, 30),
    end: warsawInstant(date, 12, 0),
  }));
}

module.exports = {nextWeekend};
