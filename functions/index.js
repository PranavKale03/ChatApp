import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { pushMessage } from './push.js';

initializeApp();

export const onMessage = onDocumentCreated(
  // A cap, so a flood of messages can't run up a bill.
  { document: 'chats/{chat}/messages/{message}', maxInstances: 10 },
  (event) => pushMessage(getFirestore(), getMessaging(), event.data.data()),
);
