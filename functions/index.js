'use strict';

const {onCall, HttpsError} = require('firebase-functions/v2/https');
const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore} = require('firebase-admin/firestore');
const {onObjectFinalized, onObjectDeleted} = require('firebase-functions/v2/storage');
const {FieldValue, Timestamp} = require('firebase-admin/firestore');
const {onSchedule} = require('firebase-functions/v2/scheduler');
const {createHash} = require('node:crypto');
const {nextWeekend} = require('./default_schedule');
const {defineSecret} = require('firebase-functions/params');
const {prepareMessages, requestHomeworkChat} = require('./homework_chat');

initializeApp();
const ADMIN_UID = 'pDQHLHfUCIMtAbI7X226Yatu7tI3';
const REGION = 'europe-central2';
const auth = getAuth();
const db = getFirestore();
const openaiKey = defineSecret('OPENAI_API_KEY');

exports.homeworkChat = onCall({region: REGION, maxInstances: 3, timeoutSeconds: 120, secrets: [openaiKey]}, async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in required.');
  const {lessonId, messages} = request.data || {};
  if (typeof lessonId !== 'string' || !lessonId || lessonId.includes('/') || lessonId.length > 200) throw new HttpsError('invalid-argument', 'Invalid lesson.');
  try { prepareMessages(messages); } catch (_) { throw new HttpsError('invalid-argument', 'Invalid conversation or photo.'); }
  const [profile, lesson] = await Promise.all([db.collection('users').doc(request.auth.uid).get(), db.collection('lessons').doc(lessonId).get()]);
  const user = profile.data();
  if (!user || user.isActive !== true || (user.role !== 'teacher' && request.auth.uid !== ADMIN_UID)) throw new HttpsError('permission-denied', 'Teacher or administrator access required.');
  if (!lesson.exists) throw new HttpsError('not-found', 'Lesson not found.');
  try {
    const reply = await requestHomeworkChat({messages, lessonTitle: String(lesson.get('title') || 'English lesson').slice(0, 100), apiKey: openaiKey.value()});
    return {reply};
  } catch (error) {
    if (error.status === 429) throw new HttpsError('resource-exhausted', 'AI service is busy or has no available credits. Please check billing or try again.');
    throw new HttpsError('unavailable', 'Could not get an AI response. Please try again.');
  }
});

exports.createDefaultLessons = onSchedule({
  region: REGION, schedule: 'every 5 minutes', timeZone: 'Europe/Warsaw',
  maxInstances: 1, concurrency: 1, retryCount: 3,
}, async () => {
  await db.runTransaction(async (tx) => {
    const latest = await tx.get(db.collection('lessons').orderBy('scheduledAt', 'desc'));
    const initial = latest.empty;
    const now = new Date();
    let reference = now;
    if (!initial) {
      const last = latest.docs.reduce((a, b) => {
        const endOf = (doc) => {
          const end = doc.get('endsAt');
          const start = doc.get('scheduledAt').toMillis();
          return end instanceof Timestamp && end.toMillis() > start ? end.toMillis() : start + 90 * 60 * 1000;
        };
        return endOf(a) >= endOf(b) ? a : b;
      });
      const start = last.get('scheduledAt');
      const end = last.get('endsAt');
      if (!(start instanceof Timestamp)) throw new Error('Latest lesson has an invalid scheduledAt');
      const endMillis = end instanceof Timestamp && end.toMillis() > start.toMillis() ? end.toMillis() : start.toMillis() + 90 * 60 * 1000;
      if (endMillis > now.getTime()) return;
      reference = start.toDate();
    }
    let weekend = nextWeekend(reference, initial);
    // Do not fabricate historical lessons if the scheduler was offline.
    if (weekend[0].start <= now) weekend = nextWeekend(now, true);
    const legacyRefs = ['weekly_saturday', 'weekly_sunday'].map((id) => db.collection('lessons').doc(id));
    const legacy = initial ? await Promise.all(legacyRefs.map((ref) => tx.get(ref))) : [];
    const seed = initial ? 'initial' : reference.toISOString();
    const cycle = createHash('sha256').update(seed).digest('hex').slice(0, 16);
    for (let i = 0; i < 2; i++) {
      const scheduled = {scheduledAt: Timestamp.fromDate(weekend[i].start), endsAt: Timestamp.fromDate(weekend[i].end)};
      if (initial && legacy[i].exists) {
        // Keep the existing document ID and its associated images intact.
        tx.update(legacyRefs[i], scheduled);
      } else {
        const ref = db.collection('lessons').doc(`auto_${cycle}_${weekend[i].date}`);
        tx.create(ref, {...scheduled, title: i === 0 ? 'Saturday lesson' : 'Sunday lesson'});
      }
    }
  });
});

async function notifyMaterialChange(event) {
  const match = /^lesson_images\/([^/]+)\/[0-4]$/.exec(event.data.name || '');
  if (!match) return;
  await db.collection('lesson_materials').doc(match[1]).set({updatedAt: FieldValue.serverTimestamp()}, {merge: true});
}
const storageOptions = {region: REGION, bucket: 'ola-eng-kids-2026.firebasestorage.app', maxInstances: 3, retry: true};
exports.lessonImageAdded = onObjectFinalized(storageOptions, notifyMaterialChange);
exports.lessonImageRemoved = onObjectDeleted(storageOptions, notifyMaterialChange);

function authorize(request) {
  if (!request.auth || request.auth.uid !== ADMIN_UID) {
    throw new HttpsError('permission-denied', 'Administrator access required.');
  }
}

exports.rescheduleLesson = onCall({region: REGION, maxInstances: 3}, async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in required.');
  const {lessonId, scheduledAtMillis, title} = request.data || {};
  if (typeof lessonId !== 'string' || !lessonId || lessonId.includes('/') ||
      !Number.isSafeInteger(scheduledAtMillis) || scheduledAtMillis > 253402300799999 ||
      (title !== undefined && (typeof title !== 'string' || !title.trim() || title.trim().length > 100))) {
    throw new HttpsError('invalid-argument', 'Choose a valid lesson date and time.');
  }
  const profileRef = db.collection('users').doc(request.auth.uid);
  const lessonRef = db.collection('lessons').doc(lessonId);
  await db.runTransaction(async (tx) => {
    const [profile, lesson] = await Promise.all([tx.get(profileRef), tx.get(lessonRef)]);
    const user = profile.data();
    if (!user || user.isActive !== true || (user.role !== 'teacher' && request.auth.uid !== ADMIN_UID)) {
      throw new HttpsError('permission-denied', 'Teacher or administrator access required.');
    }
    if (!lesson.exists) throw new HttpsError('not-found', 'Lesson not found.');
    const oldStart = lesson.get('scheduledAt');
    const now = Date.now();
    if (!(oldStart instanceof Timestamp)) throw new HttpsError('failed-precondition', 'Lesson has no scheduled date.');
    if (oldStart.toMillis() <= now) throw new HttpsError('failed-precondition', 'Past lessons cannot be rescheduled.');
    if (scheduledAtMillis <= now) throw new HttpsError('invalid-argument', 'Choose a future date and time.');
    const oldEnd = lesson.get('endsAt');
    const updates = {scheduledAt: Timestamp.fromMillis(scheduledAtMillis)};
    if (title !== undefined) updates.title = title.trim();
    if (oldEnd instanceof Timestamp && oldEnd.toMillis() > oldStart.toMillis()) {
      const endMillis = scheduledAtMillis + oldEnd.toMillis() - oldStart.toMillis();
      if (endMillis > 253402300799999) throw new HttpsError('invalid-argument', 'Lesson end is out of range.');
      updates.endsAt = Timestamp.fromMillis(endMillis);
    }
    tx.update(lessonRef, updates);
  });
  return {ok: true};
});

exports.listLessonHistoryStudents = onCall({region: REGION, maxInstances: 3}, async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in required.');
  const profile = await db.collection('users').doc(request.auth.uid).get();
  const user = profile.data();
  if (!user || user.isActive !== true || (user.role !== 'teacher' && request.auth.uid !== ADMIN_UID)) {
    throw new HttpsError('permission-denied', 'Teacher or administrator access required.');
  }
  const lessonId = request.data?.lessonId;
  if (typeof lessonId !== 'string' || !lessonId || lessonId.includes('/')) {
    throw new HttpsError('invalid-argument', 'A valid past lesson is required.');
  }
  if (!(await db.collection('lessons').doc(lessonId).get()).exists) {
    throw new HttpsError('not-found', 'Past lesson not found.');
  }
  const students = await db.collection('users').where('role', '==', 'student').get();
  return {students: students.docs.map((doc) => ({uid: doc.id, displayName: doc.data().displayName || 'Student'}))};
});

exports.listManagedUsers = onCall({region: REGION, maxInstances: 3}, async (request) => {
  authorize(request);
  const snapshot = await db.collection('users').get();
  const users = await Promise.all(snapshot.docs.map(async (doc) => {
    const data = doc.data();
    let account;
    try {
      account = await auth.getUser(doc.id);
    } catch (error) {
      if (error.code === 'auth/user-not-found') return null;
      throw error;
    }
    return {uid: doc.id, displayName: data.displayName || '', email: account.email || data.email || '', role: data.role || 'student', isActive: data.isActive === true};
  }));
  return {users: users.filter(Boolean)};
});

exports.manageUser = onCall({region: REGION, maxInstances: 3}, async (request) => {
  authorize(request);
  const data = request.data || {};
  const isNew = data.uid == null;
  if (!isNew && (typeof data.uid !== 'string' || !data.uid || data.uid === ADMIN_UID)) {
    throw new HttpsError('invalid-argument', 'This account cannot be modified.');
  }
  const name = typeof data.displayName === 'string' ? data.displayName.trim() : '';
  const email = typeof data.email === 'string' ? data.email.trim().toLowerCase() : '';
  if (!name || name.length > 100 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ||
      !['teacher', 'student'].includes(data.role) || typeof data.isActive !== 'boolean' ||
      (isNew && (typeof data.password !== 'string' || data.password.length < 6)) ||
      (!isNew && data.password && (typeof data.password !== 'string' || data.password.length < 6))) {
    throw new HttpsError('invalid-argument', 'Check the name, email, role and password (at least 6 characters).');
  }
  try {
    if (isNew) {
      const user = await auth.createUser({email, password: data.password, displayName: name, disabled: !data.isActive});
      try {
        await db.collection('users').doc(user.uid).set({displayName: name, email, role: data.role, isActive: data.isActive});
      } catch (error) {
        await auth.deleteUser(user.uid);
        throw error;
      }
      return {uid: user.uid};
    }
    const ref = db.collection('users').doc(data.uid);
    if (!(await ref.get()).exists) throw new HttpsError('not-found', 'User record not found.');
    const previous = await auth.getUser(data.uid);
    await auth.updateUser(data.uid, {email, displayName: name, disabled: !data.isActive});
    try {
      await ref.update({displayName: name, email, role: data.role, isActive: data.isActive});
    } catch (error) {
      await auth.updateUser(data.uid, {email: previous.email, displayName: previous.displayName, disabled: previous.disabled});
      throw error;
    }
    if (data.password) await auth.updateUser(data.uid, {password: data.password});
    if (!data.isActive) await auth.revokeRefreshTokens(data.uid);
    return {uid: data.uid};
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    if (error.code === 'auth/email-already-exists') throw new HttpsError('already-exists', 'An account with this email already exists.');
    if (error.code === 'auth/user-not-found') throw new HttpsError('not-found', 'Authentication account not found.');
    throw new HttpsError('internal', 'Could not save the user. Please try again.');
  }
});
