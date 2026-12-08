'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {prepareMessages, requestHomeworkChat} = require('./homework_chat');
const {homeworkChat} = require('./index');

test('only authenticated users can call homework chat', async () => {
  await assert.rejects(homeworkChat.run({data: {}}), {code: 'unauthenticated'});
});

test('rejects invalid roles, malformed images and oversized conversations', () => {
  assert.throws(() => prepareMessages([{role: 'assistant', text: 'hello'}]));
  assert.throws(() => prepareMessages([{role: 'user', text: '', image: {mimeType: 'image/svg+xml', base64: 'abcd'}}]));
  assert.throws(() => prepareMessages([{role: 'user', text: 'x'.repeat(20001)}]));
});

test('sends rules, lesson, conversation and optional photo to the chosen model', async () => {
  let request;
  const fetchImpl = async (_, options) => {
    request = JSON.parse(options.body);
    return {ok: true, json: async () => ({status: 'completed', output: [{type: 'message', content: [{type: 'output_text', text: 'Draft ready'}]}]})};
  };
  const result = await requestHomeworkChat({lessonTitle: 'Past Simple', apiKey: 'test', fetchImpl, messages: [
    {role: 'user', text: 'Use this', image: {mimeType: 'image/png', base64: 'YWJj'}},
    {role: 'assistant', text: 'What topic?'},
    {role: 'user', text: 'Past Simple'},
  ]});
  assert.equal(result, 'Draft ready');
  assert.equal(request.model, 'gpt-6-luna');
  assert.match(request.instructions, /no fixed count/);
  assert.match(request.instructions, /number of exercises/);
  assert.equal(request.store, false);
  assert.match(request.instructions, /Do not generate exercises until/);
  assert.equal(request.input[0].content[1].image_url, 'data:image/png;base64,YWJj');
  assert.equal(request.input[1].content, 'What topic?');
});
