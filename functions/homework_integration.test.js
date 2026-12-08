'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');

test('published homework progresses from answer attempts to a private completed report', {skip: !process.env.FIRESTORE_EMULATOR_HOST}, async () => {
  process.env.OPENAI_API_KEY = 'test-only';
  const {publishHomework, getStudentHomework, studentHomeworkTurn, listHomeworkResults, getHomeworkResult} = require('./index');
  const {getFirestore, Timestamp} = require('firebase-admin/firestore');
  const db = getFirestore();
  const teacher = {uid: 'test_teacher'};
  const student = {uid: 'test_student'};
  const other = {uid: 'test_other'};
  await Promise.all([
    db.doc('users/test_teacher').set({role: 'teacher', isActive: true, displayName: 'Teacher'}),
    db.doc('users/test_student').set({role: 'student', isActive: true, displayName: 'Student'}),
    db.doc('users/test_other').set({role: 'student', isActive: true, displayName: 'Other'}),
    db.doc('lessons/test_lesson').set({title: 'English', scheduledAt: Timestamp.now()}),
  ]);
  const originalFetch = global.fetch;
  global.fetch = async (_, options) => {
    const body = JSON.parse(options.body);
    const isPublication = body.instructions.startsWith('Extract the teacher');
    let value;
    if (isPublication) {
      value = {ready: true, clarification: '', topic: 'Past Simple', summary: 'Practise go', count: 1, exercises: [{question: 'Past tense of go?', answer: 'went', focus: 'go → went'}]};
    } else {
      const request = JSON.parse(body.input);
      const text = request.studentMessage;
      value = {reply: text === 'went' ? 'Correct!' : text === 'hint' ? 'Think of an irregular verb.' : 'Try again.', isAttempt: text !== 'hint', isCorrect: text === 'went', usedHint: text === 'hint', observation: text === 'went' ? 'Corrected the answer.' : 'Asked or tried.'};
    }
    return {ok: true, json: async () => ({status: 'completed', output: [{type: 'message', content: [{type: 'output_text', text: JSON.stringify(value)}]}]})};
  };
  try {
    await assert.rejects(publishHomework.run({auth: student, data: {lessonId: 'test_lesson', messages: []}}), {code: 'permission-denied'});
    await assert.rejects(listHomeworkResults.run({auth: student, data: {}}), {code: 'permission-denied'});
    await assert.rejects(getStudentHomework.run({auth: teacher, data: {lessonId: 'test_lesson'}}), {code: 'permission-denied'});
    const publication = await publishHomework.run({auth: teacher, data: {lessonId: 'test_lesson', messages: [{role: 'user', text: 'One exercise on go'}, {role: 'assistant', text: 'OK'}]}});
    assert.equal(publication.published, true);
    const direct = await originalFetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/${process.env.GCLOUD_PROJECT}/databases/(default)/documents/homeworks/test_lesson`);
    assert.equal(direct.status, 403);
    await assert.rejects(publishHomework.run({auth: teacher, data: {lessonId: 'test_lesson', messages: [{role: 'user', text: 'One exercise on go'}, {role: 'assistant', text: 'OK'}]}}), {code: 'already-exists'});
    assert.equal((await getStudentHomework.run({auth: student, data: {lessonId: 'test_lesson'}})).question, 'Past tense of go?');
    const turn = async (text, requestId) => studentHomeworkTurn.run({auth: student, data: {lessonId: 'test_lesson', text, requestId}});
    await turn('hint', 'one');
    let stored = (await db.doc('homework_progress/test_student/lessons/test_lesson').get()).data();
    assert.equal(stored.status, 'not_started');
    await turn('goed', 'two');
    stored = (await db.doc('homework_progress/test_student/lessons/test_lesson').get()).data();
    assert.equal(stored.status, 'in_progress');
    await turn('went', 'three');
    await turn('went', 'three');
    stored = (await db.doc('homework_progress/test_student/lessons/test_lesson').get()).data();
    assert.equal(stored.status, 'completed');
    assert.equal(stored.exerciseIndex, 1);
    let events = await db.collection('homework_progress/test_student/lessons/test_lesson/events').get();
    assert.equal(events.size, 3);
    await turn('another question', 'four');
    stored = (await db.doc('homework_progress/test_student/lessons/test_lesson').get()).data();
    assert.equal(stored.status, 'completed');
    events = await db.collection('homework_progress/test_student/lessons/test_lesson/events').get();
    assert.equal(events.size, 4);
    assert.equal((await getStudentHomework.run({auth: other, data: {lessonId: 'test_lesson'}})).messages.length, 0);
    const result = await getHomeworkResult.run({auth: teacher, data: {studentId: 'test_student'}});
    assert.equal(result.available, true);
    assert.equal(result.attempts.length, 3);
    assert.equal((await getHomeworkResult.run({auth: teacher, data: {studentId: 'test_other'}})).available, false);
  } finally { global.fetch = originalFetch; }
});
