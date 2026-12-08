'use strict';

// Calendar weeks are shared by all users and follow Warsaw local time.
function lessonWeek(instant) {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Europe/Warsaw', year: 'numeric', month: '2-digit', day: '2-digit',
  }).formatToParts(instant);
  const value = (type) => Number(parts.find((part) => part.type === type).value);
  const localDate = new Date(Date.UTC(value('year'), value('month') - 1, value('day')));
  const weekday = localDate.getUTCDay() || 7;
  localDate.setUTCDate(localDate.getUTCDate() - weekday + 1);
  const day = (offset) => {
    const date = new Date(localDate);
    date.setUTCDate(date.getUTCDate() + offset);
    return date.toISOString().slice(0, 10);
  };
  return {weekId: day(0), saturday: day(5), sunday: day(6)};
}

module.exports = {lessonWeek};
