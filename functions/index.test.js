const test = require('node:test');
const assert = require('node:assert/strict');
const {listManagedUsers, manageUser, listLessonHistoryStudents, rescheduleLesson} = require('./index');

const admin = {uid: 'pDQHLHfUCIMtAbI7X226Yatu7tI3'};

test('student history list requires authentication', async () => {
  await assert.rejects(listLessonHistoryStudents.run({data: {lessonId: 'lesson'}}), {code: 'unauthenticated'});
});

test('rescheduling rejects unauthenticated and malformed requests', async () => {
  await assert.rejects(rescheduleLesson.run({data: {}}), {code: 'unauthenticated'});
  await assert.rejects(rescheduleLesson.run({auth: admin, data: {lessonId: '../x', scheduledAtMillis: Date.now() + 100000}}), {code: 'invalid-argument'});
  await assert.rejects(rescheduleLesson.run({auth: admin, data: {lessonId: 'lesson', scheduledAtMillis: 'tomorrow'}}), {code: 'invalid-argument'});
  await assert.rejects(rescheduleLesson.run({auth: admin, data: {lessonId: 'lesson', scheduledAtMillis: Date.now() + 100000, title: '  '}}), {code: 'invalid-argument'});
  await assert.rejects(rescheduleLesson.run({auth: admin, data: {lessonId: 'lesson', scheduledAtMillis: Date.now() + 100000, title: 'x'.repeat(101)}}), {code: 'invalid-argument'});
});

test('only the configured administrator can manage users', async () => {
  for (const fn of [listManagedUsers, manageUser]) {
    await assert.rejects(fn.run({data: {}}), {code: 'permission-denied'});
    await assert.rejects(fn.run({auth: {uid: 'other'}, data: {}}), {code: 'permission-denied'});
  }
});

test('rejects invalid data and changes to the administrator', async () => {
  await assert.rejects(manageUser.run({auth: admin, data: {uid: admin.uid}}), {code: 'invalid-argument'});
  await assert.rejects(manageUser.run({auth: admin, data: {displayName: 'Test', email: 'bad', role: 'student', isActive: true, password: '123456'}}), {code: 'invalid-argument'});
});
