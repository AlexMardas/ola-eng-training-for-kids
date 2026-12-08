const test = require('node:test');
const assert = require('node:assert/strict');
const {listManagedUsers, manageUser, listLessonHistoryStudents} = require('./index');

const admin = {uid: 'pDQHLHfUCIMtAbI7X226Yatu7tI3'};

test('student history list requires authentication', async () => {
  await assert.rejects(listLessonHistoryStudents.run({data: {lessonId: 'lesson'}}), {code: 'unauthenticated'});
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
