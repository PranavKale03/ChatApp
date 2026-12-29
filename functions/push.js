const isGone = (code) =>
  code === 'messaging/registration-token-not-registered' ||
  code === 'messaging/invalid-registration-token';

/** Cuts between characters, never inside an emoji. */
const cut = (text, length) => [...String(text ?? '')].slice(0, length).join('');

/**
 * Tells every phone of the person a message was sent to. The app draws the
 * notification itself, from the fields read in lib/features/notifications/
 * data/chat_alert.dart. Keep the two in step.
 */
export async function pushMessage(db, messaging, { fromId, toId, msg, type, sent }) {
  const [sender, devices] = await Promise.all([
    db.doc(`users/${fromId}`).get(),
    db.collection(`users/${toId}/devices`).limit(500).get(),
  ]);
  if (devices.empty) return;

  const image = String(sender.get('image') ?? '');
  const { responses } = await messaging.sendEachForMulticast({
    tokens: devices.docs.map((device) => device.id),
    // Everything must be text, and fit in 4 KB together.
    data: {
      fromId,
      toId,
      type: String(type),
      sent: String(sent),
      text: type === 'image' ? '' : cut(msg, 400),
      name: cut(sender.get('name') || 'Kinline', 60),
      image: image.length > 800 ? '' : image,
    },
    // High wakes a sleeping phone. After a day the news is old.
    android: { priority: 'high', ttl: 24 * 60 * 60 * 1000 },
  });

  // Phones that removed the app.
  await Promise.all(
    responses.map(({ error }, index) =>
      isGone(error?.code) ? devices.docs[index].ref.delete() : null,
    ),
  );
}
