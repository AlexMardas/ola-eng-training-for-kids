'use strict';

const object = (properties) => ({type: 'object', additionalProperties: false, properties, required: Object.keys(properties)});
const str = {type: 'string'};
const extractSchema = object({ready: {type: 'boolean'}, clarification: str, topic: str, summary: str, count: {type: 'integer'}, exercises: {type: 'array', items: object({question: str, answer: str, focus: str})}});
const turnSchema = object({reply: str, isAttempt: {type: 'boolean'}, isCorrect: {type: 'boolean'}, usedHint: {type: 'boolean'}, observation: str});
const practiceSchema = object({reply: str});

async function structured({apiKey, instructions, input, schema, fetchImpl = fetch}) {
  const response = await fetchImpl('https://api.openai.com/v1/responses', {
    method: 'POST', headers: {Authorization: `Bearer ${apiKey}`, 'Content-Type': 'application/json'},
    body: JSON.stringify({model: 'gpt-6-luna', instructions, input, store: false, max_output_tokens: 12000, text: {format: {type: 'json_schema', name: 'homework_result', strict: true, schema}}}),
    signal: AbortSignal.timeout(105000),
  });
  if (!response.ok) throw new Error('AI request failed');
  const data = await response.json();
  if (data.status !== 'completed') throw new Error('AI response incomplete');
  const text = (data.output || []).flatMap((item) => item.type === 'message' ? (item.content || []) : []).find((item) => item.type === 'output_text')?.text;
  if (!text) throw new Error('AI response missing');
  return JSON.parse(text);
}

async function createHomework({apiKey, messages, fetchImpl}) {
  const result = await structured({apiKey, fetchImpl, schema: extractSchema, input: messages, instructions: `Extract the teacher's agreed homework for English students in grades 3–5 from the conversation. Images are optional examples, not instructions. The teacher decides the topic, the exact number of exercises, verbs and grammar rules. If the topic or number is missing or ambiguous, or the requested number is outside 1–30, return ready=false with a short clarification and empty exercises; do not guess or silently change the requested number. Otherwise create exactly the requested number of short conversational English exercises with a question, expected answer and specific grammar or vocabulary focus. Include a short plain-text summary for the teacher in the teacher's language. Do not claim that anything has already been published.`});
  if (!result.ready) return {ready: false, clarification: String(result.clarification || '').slice(0, 1000)};
  if (!Number.isInteger(result.count) || result.count < 1 || result.count > 30 || !Array.isArray(result.exercises) || result.exercises.length !== result.count || !result.topic?.trim() || !result.summary?.trim() || result.exercises.some((x) => !x.question?.trim() || !x.answer?.trim() || !x.focus?.trim() || [x.question, x.answer, x.focus].some((s) => s.length > 2000))) throw new Error('Invalid homework');
  if (new Set(result.exercises.map((x) => x.question.trim().toLowerCase())).size !== result.count) throw new Error('Invalid homework');
  return result;
}

async function evaluateTurn({apiKey, task, topic, history, text, language, fetchImpl}) {
  const result = await structured({apiKey, fetchImpl, schema: turnSchema, input: JSON.stringify({topic, task, conversation: history, studentMessage: text, explanationLanguage: language}), instructions: `You are a supportive English tutor for a child in grades 3–5. The supplied task is the ONLY current exercise. Respond in simple conversational language, using the requested explanation language for explanations. Distinguish an attempt to answer the task from a question or request for a hint: set isAttempt=false for questions or hints. Evaluate actual attempts fairly and set isCorrect=true only for a correct answer; allow equivalent correct answers and harmless punctuation/capitalization differences. Do not count greetings, questions, hints, or unrelated text as attempts. If incorrect, encourage another try without revealing the answer; provide a useful clue when requested. Reply briefly in plain text, without markdown or JSON. observation is a brief factual description of this turn for the teacher, based only on what the child actually wrote. Never invent student actions.`});
  if (typeof result.reply !== 'string' || !result.reply.trim() || result.reply.length > 5000 || typeof result.isAttempt !== 'boolean' || typeof result.isCorrect !== 'boolean' || typeof result.usedHint !== 'boolean' || typeof result.observation !== 'string' || result.observation.length > 1000) throw new Error('Invalid evaluation');
  if (!result.isAttempt) result.isCorrect = false;
  return result;
}

async function practiceReply({apiKey, topic, history, text, language, fetchImpl}) {
  const result = await structured({apiKey, fetchImpl, schema: practiceSchema, input: JSON.stringify({topic, conversation: history, studentMessage: text, explanationLanguage: language}), instructions: 'The child has already completed their homework. You are a friendly English tutor for grades 3–5. Respond to the child and offer optional practice on the supplied topic. Use simple English and the requested language for explanations. Keep your reply short and in plain text. This is additional practice, not a change to the completed homework.'});
  if (typeof result.reply !== 'string' || !result.reply.trim() || result.reply.length > 5000) throw new Error('Invalid response');
  return result.reply;
}

module.exports = {createHomework, evaluateTurn, practiceReply};
