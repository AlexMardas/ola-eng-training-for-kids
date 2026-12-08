'use strict';

const {onCall, HttpsError} = require('firebase-functions/v2/https');
const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore} = require('firebase-admin/firestore');
const {onObjectFinalized, onObjectDeleted} = require('firebase-functions/v2/storage');
const {FieldValue} = require('firebase-admin/firestore');

initializeApp();
const ADMIN_UID = 'pDQHLHfUCIMtAbI7X226Yatu7tI3';
const REGION = 'europe-central2';
const auth = getAuth();
const db = getFirestore();

async function notifyMaterialChange(event) {
  const match = /^lesson_images\/(weekly_saturday|weekly_sunday)\/[0-4]$/.exec(event.data.name || '');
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
  if (!(await db.collection('lesson_history').doc(lessonId).get()).exists) {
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
