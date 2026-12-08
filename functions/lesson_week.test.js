'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {lessonWeek} = require('./lesson_week');

test('switches weeks at Warsaw midnight, not UTC midnight', () => {
  assert.deepEqual(lessonWeek(new Date('2026-12-13T22:59:59Z')), {
    weekId: '2026-12-07', saturday: '2026-12-12', sunday: '2026-12-13',
  });
  assert.deepEqual(lessonWeek(new Date('2026-12-13T23:00:00Z')), {
    weekId: '2026-12-14', saturday: '2026-12-19', sunday: '2026-12-20',
  });
});

test('handles summer time and a week crossing years', () => {
  assert.equal(lessonWeek(new Date('2026-06-07T22:00:00Z')).weekId, '2026-06-08');
  assert.deepEqual(lessonWeek(new Date('2026-12-31T12:00:00Z')), {
    weekId: '2026-12-28', saturday: '2027-01-02', sunday: '2027-01-03',
  });
});
