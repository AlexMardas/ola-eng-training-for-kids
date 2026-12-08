'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {createHomework, evaluateTurn} = require('./homework_engine');
const {publishHomework, getStudentHomework, studentHomeworkTurn, listHomeworkResults, getHomeworkResult} = require('./index');

const fake = (value, requests) => async (_, options) => {
  requests.push(JSON.parse(options.body));
  return {ok: true, json: async () => ({status: 'completed', output: [{type: 'message', content: [{type: 'output_text', text: JSON.stringify(value)}]}]})};
};

test('all homework endpoints require authentication', async () => {
  for (const fn of [publishHomework, getStudentHomework, studentHomeworkTurn, listHomeworkResults, getHomeworkResult]) {
    await assert.rejects(fn.run({data: {}}), {code: 'unauthenticated'});
  }
});

test('publication respects count and rejects incomplete generated homework', async () => {
  const requests = [];
  const task = {question: 'What did you see?', answer: 'I saw a bird.', focus: 'see → saw'};
  const complete = {ready: true, clarification: '', topic: 'Past Simple', summary: 'Two exercises', count: 2, exercises: [task, {...task, question: 'Where did you go?'}]};
  const args = {apiKey: 'key', messages: [{role: 'user', content: 'Make two exercises'}]};
  const work = await createHomework({...args, fetchImpl: fake(complete, requests)});
  assert.equal(work.exercises.length, 2);
  assert.equal(requests[0].model, 'gpt-6-luna');
  await assert.rejects(createHomework({...args, fetchImpl: fake({...complete, count: 3}, [])}), /Invalid homework/);
  const clarification = await createHomework({...args, fetchImpl: fake({...complete, ready: false, clarification: 'How many?'}, [])});
  assert.equal(clarification.clarification, 'How many?');
});

test('questions and hints never count as a correct answer', async () => {
  const outcome = await evaluateTurn({apiKey: 'key', topic: 'Past Simple', task: {question: 'Where did you go?', answer: 'I went home.', focus: 'went'}, history: [], text: 'Help!', language: 'en', fetchImpl: fake({reply: 'Try went.', isAttempt: false, isCorrect: true, usedHint: true, observation: 'Asked for a hint.'}, [])});
  assert.equal(outcome.isCorrect, false);
  assert.equal(outcome.usedHint, true);
});
