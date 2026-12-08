'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {nextWeekend} = require('./default_schedule');

test('creates the following weekend at Warsaw time after the last lesson', () => {
  const pair = nextWeekend(new Date('2026-12-13T11:00:00Z'), false);
  assert.deepEqual(pair.map((x) => x.date), ['2026-12-19', '2026-12-20']);
  assert.equal(pair[0].start.toISOString(), '2026-12-19T09:30:00.000Z');
  assert.equal(pair[1].end.toISOString(), '2026-12-20T11:00:00.000Z');
});

test('uses summer offset and skips a started initial weekend', () => {
  const pair = nextWeekend(new Date('2026-06-06T09:00:00Z'), true);
  assert.deepEqual(pair.map((x) => x.date), ['2026-06-13', '2026-06-14']);
  assert.equal(pair[0].start.toISOString(), '2026-06-13T08:30:00.000Z');
});

test('handles DST transition and year boundary', () => {
  assert.equal(nextWeekend(new Date('2026-03-22T11:00:00Z'), false)[1].start.toISOString(), '2026-03-29T08:30:00.000Z');
  assert.deepEqual(nextWeekend(new Date('2026-12-27T11:00:00Z'), false).map((x) => x.date), ['2027-01-02', '2027-01-03']);
});
