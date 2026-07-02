const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

const stripeModule = require("stripe");

function fromRuntimeConfig(path, envKeys = []) {
  for (const envKey of envKeys) {
    const value = (process.env[envKey] || "").toString().trim();
    if (value) return value;
  }
  try {
    const config = functions.config();
    let current = config;
    for (const part of path) {
      if (!current || typeof current !== "object") return "";
      current = current[part];
    }
    return (current || "").toString().trim();
  } catch (_) {
    return "";
  }
}

// Stripe credentials (never hardcode secrets in source code).
const kStripeProdSecretKey = fromRuntimeConfig(
  ["stripe", "prod_secret_key"],
  ["STRIPE_PROD_SECRET_KEY", "STRIPE_SECRET_KEY_PROD"],
);
const kStripeTestSecretKey = fromRuntimeConfig(
  ["stripe", "test_secret_key"],
  ["STRIPE_TEST_SECRET_KEY", "STRIPE_SECRET_KEY_TEST"],
);

const secretKey = (isProd) =>
  isProd ? kStripeProdSecretKey : kStripeTestSecretKey;
const kStripeProdWebhookSecret = fromRuntimeConfig(
  ["stripe", "prod_webhook_secret"],
  ["STRIPE_PROD_WEBHOOK_SECRET", "STRIPE_WEBHOOK_SECRET_PROD"],
);
const kStripeTestWebhookSecret = fromRuntimeConfig(
  ["stripe", "test_webhook_secret"],
  ["STRIPE_TEST_WEBHOOK_SECRET", "STRIPE_WEBHOOK_SECRET_TEST"],
);
const kPrimaryAdminEmail = "meu.br.au.23@gmail.com";
const kMaxActiveBannerSlotsPerRegion = 4;
const kKnownRegionSlugs = [
  "sydney",
  "melbourne",
  "brisbane",
  "gold_coast",
  "perth",
  "florida",
  "abu_dhabi",
  "dubai",
];

const webhookSecret = (isProd) =>
  isProd ? kStripeProdWebhookSecret : kStripeTestWebhookSecret;

function createStripeClient(isProd) {
  const key = secretKey(isProd);
  if (!key || !key.trim()) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      isProd
        ? "Stripe production secret key is not configured."
        : "Stripe test secret key is not configured.",
    );
  }
  return new stripeModule.Stripe(key, {
    apiVersion: "2020-08-27",
  });
}

function toDateFromUnixSeconds(value) {
  const unix = Number(value || 0);
  if (!unix) return null;
  return new Date(unix * 1000);
}

function normalizeDocRefPath(value) {
  if (!value) return "";
  if (typeof value === "string") return value.trim();
  if (typeof value?.path === "string") return value.path.trim();
  return "";
}

function userRefFromBusinessData(data) {
  const path =
    normalizeDocRefPath(data?.userref) ||
    normalizeDocRefPath(data?.userRef) ||
    normalizeDocRefPath(data?.user_ref);
  if (!path) return null;
  return admin.firestore().doc(path);
}

function userRefFromUid(uid) {
  const safeUid = (uid || "").toString().trim();
  if (!safeUid) return null;
  return admin.firestore().doc(`users/${safeUid}`);
}

function uidFromBusinessData(data) {
  return (
    (data?.uid || "").toString().trim() ||
    (data?.userId || "").toString().trim() ||
    (data?.user_id || "").toString().trim() ||
    (data?.ownerUid || "").toString().trim()
  );
}

async function requireAdminContext(context) {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication is required.",
    );
  }

  const email = (context.auth.token?.email || "").toString().trim().toLowerCase();
  const userRef = admin.firestore().doc(`users/${context.auth.uid}`);
  let byFlag = false;

  try {
    const userSnap = await userRef.get();
    byFlag = userSnap.exists && userSnap.data()?.isAdmin === true;
  } catch (_) {}

  if (email !== kPrimaryAdminEmail && !byFlag) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Administrator permission is required.",
    );
  }

  return {
    uid: context.auth.uid,
    email,
    reviewer:
      email ||
      (context.auth.token?.name || "").toString().trim() ||
      context.auth.uid,
  };
}

function stripeSubscriptionIdFromData(data) {
  return (
    (data?.stripeSubscriptionId || "").toString().trim() ||
    (data?.subscriptionId || "").toString().trim()
  );
}

function addUrlCandidate(set, value) {
  const url = (value || "").toString().trim();
  if (!url || !/^https?:\/\//i.test(url) && !/^gs:\/\//i.test(url)) return;
  set.add(url);
}

function listMediaUrls(value) {
  if (!Array.isArray(value)) return [];
  return value
    .map((item) => (item || "").toString().trim())
    .filter((item) => item && (/^https?:\/\//i.test(item) || /^gs:\/\//i.test(item)));
}

function collectListingMediaUrls(targetData = {}, requestData = {}) {
  const urls = new Set();
  addUrlCandidate(urls, targetData.imagem);
  addUrlCandidate(urls, targetData.Imagem);
  addUrlCandidate(urls, targetData.uploadedPromoImage);
  addUrlCandidate(urls, targetData.homepageCreativeImage);
  addUrlCandidate(urls, requestData.uploadedPromoImage);
  addUrlCandidate(urls, requestData.creativeImageUrl);
  for (const url of listMediaUrls(targetData.galleryImages)) {
    urls.add(url);
  }
  return [...urls];
}

function parseStorageFileFromUrl(value) {
  const raw = (value || "").toString().trim();
  if (!raw) return null;

  if (raw.startsWith("gs://")) {
    const withoutPrefix = raw.slice(5);
    const slashIndex = withoutPrefix.indexOf("/");
    if (slashIndex <= 0) return null;
    return {
      bucket: withoutPrefix.slice(0, slashIndex),
      path: decodeURIComponent(withoutPrefix.slice(slashIndex + 1)),
    };
  }

  try {
    const parsed = new URL(raw);
    if (parsed.hostname === "firebasestorage.googleapis.com") {
      const match = parsed.pathname.match(/^\/v0\/b\/([^/]+)\/o\/(.+)$/);
      if (!match) return null;
      return {
        bucket: decodeURIComponent(match[1]),
        path: decodeURIComponent(match[2]),
      };
    }

    if (parsed.hostname === "storage.googleapis.com") {
      const cleanPath = parsed.pathname.replace(/^\/+/, "");
      const slashIndex = cleanPath.indexOf("/");
      if (slashIndex <= 0) return null;
      return {
        bucket: decodeURIComponent(cleanPath.slice(0, slashIndex)),
        path: decodeURIComponent(cleanPath.slice(slashIndex + 1)),
      };
    }
  } catch (_) {
    return null;
  }

  return null;
}

async function deleteStorageFilesByUrls(urls = []) {
  for (const url of urls) {
    const fileTarget = parseStorageFileFromUrl(url);
    if (!fileTarget?.bucket || !fileTarget?.path) continue;
    try {
      await admin
        .storage()
        .bucket(fileTarget.bucket)
        .file(fileTarget.path)
        .delete({ ignoreNotFound: true });
    } catch (error) {
      console.log(`deleteStorageFilesByUrls warning for ${url}: ${error}`);
    }
  }
}

async function deleteStoragePrefix(prefix) {
  const cleanPrefix = (prefix || "").toString().trim().replace(/^\/+/, "");
  if (!cleanPrefix) return;
  try {
    await admin.storage().bucket().deleteFiles({
      prefix: cleanPrefix,
      force: true,
    });
  } catch (error) {
    console.log(`deleteStoragePrefix warning for ${cleanPrefix}: ${error}`);
  }
}

function queueDocRefForDelete(queue, docRef) {
  if (!docRef?.path) return;
  queue.set(docRef.path, docRef);
}

function queueSnapshotDocsForDelete(snapshot, queue, onData) {
  if (!snapshot || snapshot.empty) return;
  for (const doc of snapshot.docs) {
    queueDocRefForDelete(queue, doc.ref);
    if (typeof onData === "function") {
      onData(doc.data() || {}, doc.ref);
    }
  }
}

async function collectDocsByReference({
  firestore,
  queue,
  collectionName,
  fieldName,
  refs = [],
  collectionGroup = false,
  onData,
}) {
  for (const targetRef of refs) {
    if (!targetRef?.path) continue;
    const query = collectionGroup
      ? firestore.collectionGroup(collectionName)
      : firestore.collection(collectionName);
    const snapshot = await query.where(fieldName, "==", targetRef).get();
    queueSnapshotDocsForDelete(snapshot, queue, onData);
  }
}

async function collectDocsByUserReference({
  firestore,
  queue,
  collectionName,
  userRef,
  fieldName = "userRef",
  onData,
}) {
  if (!userRef?.path) return;
  const snapshot = await firestore
    .collection(collectionName)
    .where(fieldName, "==", userRef)
    .get();
  queueSnapshotDocsForDelete(snapshot, queue, onData);
}

function collapseDocRefsForDelete(docRefs = [], rootRef = null) {
  const sorted = [...docRefs]
    .filter((ref) => !!ref?.path)
    .sort((a, b) => a.path.length - b.path.length);
  const kept = [];

  for (const ref of sorted) {
    const isDescendant = kept.some(
      (parentRef) =>
        ref.path === parentRef.path || ref.path.startsWith(`${parentRef.path}/`),
    );
    if (!isDescendant) kept.push(ref);
  }

  return kept.sort((a, b) => {
    if (rootRef?.path && a.path === rootRef.path) return 1;
    if (rootRef?.path && b.path === rootRef.path) return -1;
    return b.path.length - a.path.length;
  });
}

async function deleteDocumentRecursively(docRef) {
  if (!docRef?.path) return;
  try {
    await admin.firestore().recursiveDelete(docRef);
  } catch (error) {
    const code = (error?.code || "").toString().trim().toLowerCase();
    if (code === "5" || code === "not-found") return;
    throw error;
  }
}

async function settleHighlightRequestsForTarget(targetRef, finalStatus, adminMessage) {
  if (!targetRef) return;
  const firestore = admin.firestore();
  const refField = targetRef.path.startsWith("Eventos/") ? "eventRef" : "businessRef";
  const requestsSnapshot = await firestore
    .collection("admin_requests")
    .where(refField, "==", targetRef)
    .get();

  if (requestsSnapshot.empty) return;

  const batch = firestore.batch();
  let hasWrites = false;
  for (const requestDoc of requestsSnapshot.docs) {
    const requestData = requestDoc.data() || {};
    if (!isHighlightRequestType(requestData.type)) continue;

    const status = normalizeHighlightStatus(requestData.status);
    if (["rejected", "completed", "cancelled", "expired"].includes(status)) {
      continue;
    }

    batch.update(requestDoc.ref, {
      status: finalStatus,
      adminMessage,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    hasWrites = true;
  }

  if (hasWrites) {
    await batch.commit();
  }
}

function toDateFromFirestoreValue(value) {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (typeof value?.toDate === "function") {
    try {
      return value.toDate();
    } catch (_) {
      return null;
    }
  }
  if (typeof value === "number") {
    if (!Number.isFinite(value) || value <= 0) return null;
    if (value > 1000000000000) return new Date(value);
    return new Date(value * 1000);
  }
  if (typeof value === "string" && value.trim()) {
    const asNumber = Number(value.trim());
    if (Number.isFinite(asNumber) && asNumber > 0) {
      if (asNumber > 1000000000000) return new Date(asNumber);
      return new Date(asNumber * 1000);
    }
    const parsed = new Date(value.trim());
    if (!Number.isNaN(parsed.getTime())) return parsed;
  }
  return null;
}

function isHighlightRequestType(type) {
  const safeType = (type || "").toString().toLowerCase().trim();
  return (
    safeType === "highlight_banner" ||
    safeType === "highlight_normal" ||
    safeType === "highlight_request"
  );
}

function resolveHighlightRequestType(data) {
  const type = (data?.type || "").toString().toLowerCase().trim();
  if (type === "highlight_banner" || type === "highlight_normal") {
    return type;
  }
  const highlightType = (data?.highlightType || "")
    .toString()
    .toLowerCase()
    .trim();
  return highlightType === "banner" ? "highlight_banner" : "highlight_normal";
}

function normalizeHighlightStatus(status) {
  const safeStatus = (status || "").toString().toLowerCase().trim();
  if (safeStatus === "approved") return "active";
  return safeStatus;
}

function formatDatePtBr(date) {
  if (!date) return "data a confirmar";
  return new Intl.DateTimeFormat("pt-BR", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    timeZone: "Australia/Sydney",
  }).format(date);
}

function parseTimeOfDay(raw) {
  const value = (raw || "").toString().trim().toUpperCase();
  if (!value) return null;
  const twelve = value.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/);
  if (twelve) {
    const hourRaw = Number(twelve[1]);
    const minute = Number(twelve[2]);
    if (!Number.isFinite(hourRaw) || !Number.isFinite(minute)) return null;
    if (hourRaw < 1 || hourRaw > 12 || minute < 0 || minute > 59) return null;
    let hour = hourRaw % 12;
    if (twelve[3] === "PM") hour += 12;
    return { hour, minute };
  }
  const twentyFour = value.match(/^(\d{1,2}):(\d{2})$/);
  if (twentyFour) {
    const hour = Number(twentyFour[1]);
    const minute = Number(twentyFour[2]);
    if (!Number.isFinite(hour) || !Number.isFinite(minute)) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return { hour, minute };
  }
  return null;
}

function parseLegacyEventDateTime(data) {
  const rawDate = (data?.Data || "").toString().trim();
  const parsedDate = toDateFromFirestoreValue(rawDate);
  if (!parsedDate) return null;

  const parsedTime = parseTimeOfDay(data?.horario);
  if (!parsedTime) {
    return new Date(
      parsedDate.getFullYear(),
      parsedDate.getMonth(),
      parsedDate.getDate(),
      9,
      0,
      0,
      0,
    );
  }

  return new Date(
    parsedDate.getFullYear(),
    parsedDate.getMonth(),
    parsedDate.getDate(),
    parsedTime.hour,
    parsedTime.minute,
    0,
    0,
  );
}

function resolveEventStartDateTime(data) {
  return (
    toDateFromFirestoreValue(data?.startDateTime) ||
    parseLegacyEventDateTime(data)
  );
}

function resolveEventEndDateTime(data) {
  const end =
    toDateFromFirestoreValue(data?.endDateTime) ||
    toDateFromFirestoreValue(data?.activeUntil) ||
    toDateFromFirestoreValue(data?.featuredUntil);
  if (end) return end;
  const start = resolveEventStartDateTime(data);
  if (!start) return null;
  return new Date(start.getTime() + 60 * 60 * 1000);
}

function resolveEventVisibilityEndDateTime(data) {
  const end = resolveEventEndDateTime(data);
  if (!end) return null;
  // Keep the event visible for 1 extra hour after the scheduled end.
  return new Date(end.getTime() + 60 * 60 * 1000);
}

async function createInAppNotification({
  userRef,
  businessRef,
  eventRef,
  type,
  title,
  message,
}) {
  if (!userRef) return;
  await userRef.collection("notifications").add({
    type,
    title,
    message,
    businessRef: businessRef ?? null,
    eventRef: eventRef ?? null,
    isRead: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

async function createFavoriteUpdateNotification({
  userRef,
  updateRef,
  businessRef,
  eventRef,
  title,
  message,
  pushTitle,
  pushBody,
  pushDispatchKey,
  updateType,
  region,
  targetName,
  imageUrl,
  targetRef,
  targetType,
}) {
  if (!userRef || !updateRef) return;
  const notificationId = updateRef.id;
  await userRef.collection("update_notifications").doc(notificationId).set(
    {
      updateRef,
      businessRef: businessRef ?? null,
      eventRef: eventRef ?? null,
      title: (title || "").toString(),
      message: (message || "").toString(),
      pushTitle: (pushTitle || "").toString(),
      pushBody: (pushBody || "").toString(),
      pushDispatchKey: (pushDispatchKey || "").toString(),
      updateType: (updateType || "").toString(),
      targetName: (targetName || "").toString(),
      imageUrl: (imageUrl || "").toString(),
      region: (region || "").toString(),
      targetRef: targetRef ?? null,
      targetType: (targetType || "").toString(),
      // Reset previous push attempt state so a redispatch starts cleanly.
      pushSentKey: admin.firestore.FieldValue.delete(),
      pushLastAttemptAt: admin.firestore.FieldValue.delete(),
      pushLastDeliveryStatus: admin.firestore.FieldValue.delete(),
      pushLastDeliveryReason: admin.firestore.FieldValue.delete(),
      pushLastSentAt: admin.firestore.FieldValue.delete(),
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
}

async function deleteFavoriteUpdateNotificationsForUpdate({
  firestore,
  updateRef,
}) {
  if (!firestore || !updateRef) return 0;

  const notificationsSnapshot = await firestore
    .collectionGroup("update_notifications")
    .where("updateRef", "==", updateRef)
    .get();

  if (notificationsSnapshot.empty) return 0;

  let deletedCount = 0;
  let batch = firestore.batch();
  let ops = 0;

  for (const doc of notificationsSnapshot.docs) {
    batch.delete(doc.ref);
    ops += 1;
    deletedCount += 1;

    if (ops >= 400) {
      await batch.commit();
      batch = firestore.batch();
      ops = 0;
    }
  }

  if (ops > 0) {
    await batch.commit();
  }

  return deletedCount;
}

async function deactivateUpdateAndClearNotifications({
  firestore,
  updateDoc,
  reason,
}) {
  if (!firestore || !updateDoc?.exists) return 0;

  const data = updateDoc.data() || {};
  if (data.isActive === true) {
    await updateDoc.ref.set(
      {
        isActive: false,
        lastDeliveryStatus: reason || "expired",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  }

  return deleteFavoriteUpdateNotificationsForUpdate({
    firestore,
    updateRef: updateDoc.ref,
  });
}

async function findBusinessBySubscriptionId(subscriptionId) {
  const snapshot = await admin
    .firestore()
    .collection("Profissionais")
    .where("stripeSubscriptionId", "==", subscriptionId)
    .limit(1)
    .get();
  if (snapshot.empty) return null;
  return snapshot.docs[0];
}

async function applyPaymentFailedState({ invoice, stripe, isProd }) {
  const subscriptionId =
    typeof invoice?.subscription === "string"
      ? invoice.subscription
      : invoice?.subscription?.id || "";
  if (!subscriptionId) return;

  const businessDoc = await findBusinessBySubscriptionId(subscriptionId);
  if (!businessDoc) return;

  let subscriptionStatus = "past_due";
  try {
    const sub = await stripe.subscriptions.retrieve(subscriptionId);
    if (sub?.status) subscriptionStatus = sub.status;
  } catch (_) {}

  let failureReason =
    (invoice?.last_payment_error?.message || "").toString().trim();
  if (!failureReason) {
    const intentId =
      typeof invoice?.payment_intent === "string" ? invoice.payment_intent : "";
    if (intentId) {
      try {
        const intent = await stripe.paymentIntents.retrieve(intentId);
        failureReason =
          (intent?.last_payment_error?.message || "").toString().trim();
      } catch (_) {}
    }
  }
  if (!failureReason) {
    failureReason = "Falha na cobrança recorrente do Stripe.";
  }

  await businessDoc.ref.update({
    status: "paused_payment_issue",
    subscriptionStatus: subscriptionStatus,
    paymentAttention: true,
    paymentIssueMessage: "Business pausado devido à falha de pagamento.",
    lastPaymentFailureAt: admin.firestore.FieldValue.serverTimestamp(),
    lastPaymentFailureReason: failureReason,
    actionRequired: "update_payment_method",
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  const businessData = businessDoc.data() || {};
  const subUid =
    (invoice?.lines?.data?.[0]?.metadata?.firebaseUid || "").toString().trim();
  const userRef =
    userRefFromBusinessData(businessData) ||
    userRefFromUid(uidFromBusinessData(businessData)) ||
    userRefFromUid(subUid);
  const paymentTitle = "Atualize seu pagamento";
  const paymentMessage =
    "Seu business foi pausado devido a uma falha na cobrança. Atualize a forma de pagamento para reativá-lo.";

  await sendPushToUserRef({
    userRef,
    title: paymentTitle,
    body: paymentMessage,
    preferenceField: "paymentAlertsEnabled",
    data: {
      type: "payment_failed",
      businessRefPath: businessDoc.ref.path,
    },
  });

  await createInAppNotification({
    userRef,
    businessRef: businessDoc.ref,
    type: "payment_failed",
    title: paymentTitle,
    message: paymentMessage,
  });
}

async function applyPaymentRecoveredState({ invoice, stripe }) {
  const subscriptionId =
    typeof invoice?.subscription === "string"
      ? invoice.subscription
      : invoice?.subscription?.id || "";
  if (!subscriptionId) return;

  const businessDoc = await findBusinessBySubscriptionId(subscriptionId);
  if (!businessDoc) return;

  let subscription = null;
  try {
    subscription = await stripe.subscriptions.retrieve(subscriptionId);
  } catch (_) {}

  const subscriptionStatus = subscription?.status || "active";
  const currentPeriodEnd = toDateFromUnixSeconds(subscription?.current_period_end);
  const nextBillingDate = toDateFromUnixSeconds(
    subscriptionStatus === "trialing"
      ? subscription?.trial_end
      : subscription?.current_period_end,
  );

  const updateData = {
    status: "active",
    subscriptionStatus: subscriptionStatus,
    paymentAttention: false,
    paymentIssueMessage: admin.firestore.FieldValue.delete(),
    actionRequired: admin.firestore.FieldValue.delete(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  if (currentPeriodEnd) updateData.currentPeriodEnd = currentPeriodEnd;
  if (nextBillingDate) updateData.nextBillingDate = nextBillingDate;

  await businessDoc.ref.update(updateData);

  const businessData = businessDoc.data() || {};
  const subUid =
    (subscription?.metadata?.firebaseUid || "").toString().trim();
  const userRef =
    userRefFromBusinessData(businessData) ||
    userRefFromUid(uidFromBusinessData(businessData)) ||
    userRefFromUid(subUid);
  await createInAppNotification({
    userRef,
    businessRef: businessDoc.ref,
    type: "payment_recovered",
    title: "Pagamento regularizado",
    message: "Seu business foi reativado com sucesso.",
  });
}

function requestTargetRef(data) {
  if (data?.businessRef && typeof data.businessRef.path === "string") {
    return data.businessRef;
  }
  if (data?.eventRef && typeof data.eventRef.path === "string") {
    return data.eventRef;
  }

  const businessRefPath = normalizeDocRefPath(data?.businessRefPath);
  if (businessRefPath) return admin.firestore().doc(businessRefPath);

  const eventRefPath = normalizeDocRefPath(data?.eventRefPath);
  if (eventRefPath) return admin.firestore().doc(eventRefPath);

  return null;
}

function requestTargetKind(data) {
  const targetRef = requestTargetRef(data);
  if (targetRef?.path && targetRef.path.startsWith("Eventos/")) {
    return "event";
  }
  return "business";
}

function queuePositionFromRequest(data) {
  const raw = data?.queuePosition;
  if (typeof raw === "number" && Number.isFinite(raw)) return Math.trunc(raw);
  if (typeof raw === "string" && raw.trim()) {
    const parsed = Number(raw.trim());
    if (Number.isFinite(parsed)) return Math.trunc(parsed);
  }
  const createdAt = toDateFromFirestoreValue(data?.createdAt);
  if (createdAt) return createdAt.getTime();
  return Date.now();
}

function resolveCreativeImageUrl(data, targetData) {
  const fromCreative = (data?.creativeImageUrl || "").toString().trim();
  if (fromCreative) return fromCreative;

  const fromUpload = (data?.uploadedPromoImage || "").toString().trim();
  if (fromUpload) return fromUpload;

  const fromHomepage = (targetData?.homepageCreativeImage || "")
    .toString()
    .trim();
  if (fromHomepage) return fromHomepage;

  const fromImage = (targetData?.imagem || targetData?.Imagem || "")
    .toString()
    .trim();
  if (fromImage) return fromImage;

  return "";
}

function resolveCreativeMode(data, creativeImageUrl) {
  const existingMode = (data?.creativeMode || "").toString().trim();
  if (existingMode) return existingMode;
  const uploaded = (data?.uploadedPromoImage || "").toString().trim();
  if (uploaded) return "uploaded_banner_image";
  if (creativeImageUrl) return "default_banner_image";
  return "";
}

function resolveHighlightStartDateTime(data) {
  return (
    toDateFromFirestoreValue(data?.startDateTime) ||
    toDateFromFirestoreValue(data?.startDate)
  );
}

function resolveHighlightEndDateTime(data) {
  return (
    toDateFromFirestoreValue(data?.endDateTime) ||
    toDateFromFirestoreValue(data?.endDate)
  );
}

function normalizeRegionSlug(value) {
  const raw = (value || "").toString().trim().toLowerCase();
  if (!raw) return "sydney";
  if (raw === "gold coast") return "gold_coast";
  if (raw === "abu dhabi") return "abu_dhabi";
  return raw;
}

function resolveRegionSlug(data) {
  return normalizeRegionSlug(data?.region);
}

function normalizedRegionList(value) {
  if (Array.isArray(value)) {
    return Array.from(
      new Set(
        value
          .map((item) => normalizeRegionSlug(item))
          .filter((item) => !!item),
      ),
    );
  }
  if (typeof value === "string" && value.trim()) {
    return Array.from(
      new Set(
        value
          .split(",")
          .map((item) => item.trim())
          .filter((item) => item)
          .map((item) => normalizeRegionSlug(item)),
      ),
    );
  }
  return [];
}

function effectiveRegionSlugs(data) {
  const explicitEffective = normalizedRegionList(data?.effectiveRegions);
  if (explicitEffective.length) return explicitEffective;

  const coverageType = (data?.coverageType || "")
    .toString()
    .trim()
    .toLowerCase();

  if (coverageType === "international") {
    return [...kKnownRegionSlugs];
  }

  const explicitRegions = normalizedRegionList(data?.regions);
  if (explicitRegions.length) return explicitRegions;

  const region = (data?.region || "").toString().trim();
  if (region) return [normalizeRegionSlug(region)];

  return [];
}

exports.completeExpiredHighlights = functions.pubsub
  .schedule("every 5 minutes")
  .timeZone("Australia/Sydney")
  .onRun(async () => {
    const firestore = admin.firestore();
    const now = new Date();

    const compareByStartQueueCreated = (a, b) => {
      const aData = a.data() || {};
      const bData = b.data() || {};
      const aStart = resolveHighlightStartDateTime(aData);
      const bStart = resolveHighlightStartDateTime(bData);
      if (aStart && bStart && aStart.getTime() !== bStart.getTime()) {
        return aStart.getTime() - bStart.getTime();
      }
      const queueCompare =
        queuePositionFromRequest(aData) - queuePositionFromRequest(bData);
      if (queueCompare !== 0) return queueCompare;
      const aCreated = toDateFromFirestoreValue(aData.createdAt);
      const bCreated = toDateFromFirestoreValue(bData.createdAt);
      if (!aCreated && !bCreated) return 0;
      if (!aCreated) return 1;
      if (!bCreated) return -1;
      return aCreated.getTime() - bCreated.getTime();
    };

    const activeSnapshot = await firestore
      .collection("admin_requests")
      .where("status", "==", "active")
      .get();

    // 1) Encerrar itens vencidos (banner + normal).
    const activeHighlightDocs = activeSnapshot.docs.filter((doc) => {
      const data = doc.data() || {};
      const type = resolveHighlightRequestType(data);
      return type === "highlight_banner" || type === "highlight_normal";
    });

    for (const requestDoc of activeHighlightDocs) {
      const data = requestDoc.data() || {};
      const type = resolveHighlightRequestType(data);
      const startDate = resolveHighlightStartDateTime(data);
      const endDate = resolveHighlightEndDateTime(data);
      if (!endDate || endDate.getTime() > now.getTime()) continue;

      const targetRef = requestTargetRef(data);
      const requestTitle =
        (data.title || "").toString().trim() || "Destaque da homepage";
      const targetName =
        (data.targetName || data.nome || "").toString().trim() || requestTitle;
      const label = type === "highlight_banner" ? "Banner" : "Destaque";

      const batch = firestore.batch();
      batch.set(
        requestDoc.ref,
        {
          type: type,
          status: "completed",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          startDateTime:
            data.startDateTime ||
            (startDate ? admin.firestore.Timestamp.fromDate(startDate) : null),
          endDateTime:
            data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
          endDate: data.endDate || admin.firestore.Timestamp.fromDate(endDate),
        },
        { merge: true },
      );

      if (targetRef) {
        batch.set(
          targetRef,
          {
            homepage: false,
            homepageRequested: false,
            homepageType: type === "highlight_banner" ? "banner" : "highlight",
            homepageStatus: "completed",
            homepageCreativeImage: admin.firestore.FieldValue.delete(),
            homepageStartDate:
              data.startDate ||
              (startDate
                ? admin.firestore.Timestamp.fromDate(startDate)
                : null),
            homepageStartDateTime:
              data.startDateTime ||
              (startDate
                ? admin.firestore.Timestamp.fromDate(startDate)
                : null),
            homepageEndDate: admin.firestore.Timestamp.fromDate(endDate),
            homepageEndDateTime:
              data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
            highlightStatus: "completed",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }

      batch.set(
        firestore.collection("admin_notifications").doc(),
        {
          type: "highlight_completed",
          title: `${label} encerrado`,
          message: `O ${label.toLowerCase()} de ${targetName} foi encerrado.`,
          requestRef: requestDoc.ref,
          businessRef: data.businessRef || null,
          eventRef: data.eventRef || null,
          isRead: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      await batch.commit();
    }

    // 2) Banner: manter ate 4 ativos por regiao.
    const refreshedActiveSnapshot = await firestore
      .collection("admin_requests")
      .where("status", "==", "active")
      .get();

    const scheduledSnapshot = await firestore
      .collection("admin_requests")
      .where("status", "==", "scheduled")
      .get();

    const activeBannerCounts = new Map();
    const activeNormalCounts = new Map();
    const incrementCounter = (map, key) => {
      map.set(key, (map.get(key) || 0) + 1);
    };
    const normalRegionKey = (region, targetKind) => `${region}::${targetKind}`;

    refreshedActiveSnapshot.docs.forEach((doc) => {
      const data = doc.data() || {};
      const type = resolveHighlightRequestType(data);
      const regions = effectiveRegionSlugs(data);
      if (!regions.length) return;
      if (type === "highlight_banner") {
        regions.forEach((region) => incrementCounter(activeBannerCounts, region));
        return;
      }
      if (type === "highlight_normal") {
        const targetKind = requestTargetKind(data);
        regions.forEach((region) =>
          incrementCounter(activeNormalCounts, normalRegionKey(region, targetKind)),
        );
      }
    });

    const dueScheduledBanners = scheduledSnapshot.docs
      .filter((doc) => {
        const data = doc.data() || {};
        if (resolveHighlightRequestType(data) !== "highlight_banner") {
          return false;
        }
        const startDate = resolveHighlightStartDateTime(data);
        const endDate = resolveHighlightEndDateTime(data);
        if (!startDate || !endDate) return false;
        return (
          startDate.getTime() <= now.getTime() && endDate.getTime() > now.getTime()
        );
      })
      .sort(compareByStartQueueCreated);

    for (const nextDoc of dueScheduledBanners) {
      const data = nextDoc.data() || {};
      const regions = effectiveRegionSlugs(data);
      if (!regions.length) continue;
      const canActivate = regions.every(
        (region) => (activeBannerCounts.get(region) || 0) < kMaxActiveBannerSlotsPerRegion,
      );
      if (!canActivate) continue;

      const targetRef = requestTargetRef(data);
      const startDate = resolveHighlightStartDateTime(data);
      const endDate = resolveHighlightEndDateTime(data);
      if (!startDate || !endDate) continue;

      let targetData = {};
      if (targetRef) {
        const targetSnap = await targetRef.get();
        targetData = targetSnap.exists ? targetSnap.data() || {} : {};
      }

      const creativeImageUrl = resolveCreativeImageUrl(data, targetData);
      const creativeMode = resolveCreativeMode(data, creativeImageUrl);
      const primaryRegion = resolveRegionSlug(data);

      const batch = firestore.batch();
      const requestUpdate = {
        type: "highlight_banner",
        status: "active",
        region: primaryRegion,
        regions,
        effectiveRegions: regions,
        queuePosition: queuePositionFromRequest(data),
        startDate: data.startDate || admin.firestore.Timestamp.fromDate(startDate),
        endDate: data.endDate || admin.firestore.Timestamp.fromDate(endDate),
        startDateTime:
          data.startDateTime || admin.firestore.Timestamp.fromDate(startDate),
        endDateTime: data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (creativeMode) requestUpdate.creativeMode = creativeMode;
      if (creativeImageUrl) requestUpdate.creativeImageUrl = creativeImageUrl;
      batch.set(nextDoc.ref, requestUpdate, { merge: true });

      if (targetRef) {
        const targetUpdate = {
          homepageRequested: true,
          homepage: true,
          homepageType: "banner",
          homepageStatus: "active",
          homepageStartDate:
            data.startDate || admin.firestore.Timestamp.fromDate(startDate),
          homepageStartDateTime:
            data.startDateTime || admin.firestore.Timestamp.fromDate(startDate),
          homepageEndDate: data.endDate || admin.firestore.Timestamp.fromDate(endDate),
          homepageEndDateTime:
            data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
          highlightStatus: "active",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        };
        if (creativeImageUrl) {
          targetUpdate.homepageCreativeImage = creativeImageUrl;
        }
        batch.set(targetRef, targetUpdate, { merge: true });
      }

      const requestTitle =
        (data.title || "").toString().trim() || "Banner da homepage";
      const targetName =
        (data.targetName || data.nome || "").toString().trim() || requestTitle;
      batch.set(
        firestore.collection("admin_notifications").doc(),
        {
          type: "highlight_activated",
          title: "Banner ativado",
          message: `O banner de ${targetName} entrou no ar.`,
          requestRef: nextDoc.ref,
          businessRef: data.businessRef || null,
          eventRef: data.eventRef || null,
          isRead: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      await batch.commit();
      regions.forEach((region) => incrementCounter(activeBannerCounts, region));
    }

    // 3) Destaques normais: máximo de 5 ativos simultaneamente
    // por tipo de alvo (5 business + 5 eventos) por região.
    for (const targetKind of ["business", "event"]) {
      const dueScheduledNormals = scheduledSnapshot.docs
        .filter((doc) => {
          const data = doc.data() || {};
          if (resolveHighlightRequestType(data) !== "highlight_normal") return false;
          if (requestTargetKind(data) !== targetKind) return false;
          const startDate = resolveHighlightStartDateTime(data);
          const endDate = resolveHighlightEndDateTime(data);
          if (!startDate || !endDate) return false;
          return (
            startDate.getTime() <= now.getTime() && endDate.getTime() > now.getTime()
          );
        })
        .sort(compareByStartQueueCreated);

      for (const requestDoc of dueScheduledNormals) {
        const data = requestDoc.data() || {};
        const regions = effectiveRegionSlugs(data);
        if (!regions.length) continue;
        const canActivate = regions.every(
          (region) =>
            (activeNormalCounts.get(normalRegionKey(region, targetKind)) || 0) < 5,
        );
        if (!canActivate) continue;

        const targetRef = requestTargetRef(data);
        const startDate = resolveHighlightStartDateTime(data);
        const endDate = resolveHighlightEndDateTime(data);
        if (!startDate || !endDate) continue;

        const batch = firestore.batch();
        batch.set(
          requestDoc.ref,
          {
            type: "highlight_normal",
            status: "active",
            region: resolveRegionSlug(data),
            regions,
            effectiveRegions: regions,
            queuePosition: queuePositionFromRequest(data),
            startDate: data.startDate || admin.firestore.Timestamp.fromDate(startDate),
            endDate: data.endDate || admin.firestore.Timestamp.fromDate(endDate),
            startDateTime:
              data.startDateTime || admin.firestore.Timestamp.fromDate(startDate),
            endDateTime:
              data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );

        if (targetRef) {
          batch.set(
            targetRef,
            {
              homepageRequested: true,
              homepage: true,
              homepageType: "highlight",
              homepageStatus: "active",
              homepageCreativeImage: admin.firestore.FieldValue.delete(),
              homepageStartDate:
                data.startDate || admin.firestore.Timestamp.fromDate(startDate),
              homepageStartDateTime:
                data.startDateTime || admin.firestore.Timestamp.fromDate(startDate),
              homepageEndDate:
                data.endDate || admin.firestore.Timestamp.fromDate(endDate),
              homepageEndDateTime:
                data.endDateTime || admin.firestore.Timestamp.fromDate(endDate),
              highlightStatus: "active",
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            },
            { merge: true },
          );
        }

        await batch.commit();
        regions.forEach((region) =>
          incrementCounter(activeNormalCounts, normalRegionKey(region, targetKind)),
        );
      }
    }

    return null;
  });

function reminderMessageByType(reminderType, eventName, language = "") {
  const isEn = isEnglishLanguage(language);
  const safeName = (eventName || (isEn ? "Your event" : "Seu evento"))
    .toString()
    .trim();
  switch ((reminderType || "").toString().trim()) {
    case "1_day_before":
      return isEn
        ? `${safeName} is happening tomorrow.`
        : `${safeName} acontece amanhã.`;
    case "3_hours_before":
      return isEn
        ? `${safeName} starts in 3 hours.`
        : `${safeName} começa em 3 horas.`;
    case "1_hour_before":
      return isEn
        ? `${safeName} starts in 1 hour.`
        : `${safeName} começa em 1 hora.`;
    default:
      return isEn
        ? `${safeName} is coming up.`
        : `${safeName} está chegando.`;
  }
}

function validFcmTokensFromUserData(userData) {
  const raw = Array.isArray(userData?.fcmTokens) ? userData.fcmTokens : [];
  return Array.from(
    new Set(
      raw
        .map((t) => (t || "").toString().trim())
        .filter((t) => t.length > 0),
    ),
  );
}

async function sendPushToUserRef({
  userRef,
  title,
  body,
  data = {},
  preferenceField = "",
}) {
  if (!userRef) {
    return { sent: false, userData: null, reason: "missing_user_ref" };
  }

  const userSnap = await userRef.get();
  if (!userSnap.exists) {
    return { sent: false, userData: null, reason: "user_doc_missing" };
  }

  const userData = userSnap.data() || {};
  if (userData.notificationsEnabled === false) {
    return { sent: false, userData, reason: "notifications_disabled" };
  }
  if (preferenceField && userData[preferenceField] === false) {
    return { sent: false, userData, reason: "preference_disabled" };
  }

  const tokens = validFcmTokensFromUserData(userData);
  if (!tokens.length) {
    return { sent: false, userData, reason: "no_tokens" };
  }

  const response = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: {
      title: (title || "").toString(),
      body: (body || "").toString(),
    },
    data,
  });

  const invalidTokens = response.responses
    .map((result, idx) => ({ result, idx }))
    .filter(({ result }) => {
      const code = result?.error?.code || "";
      return (
        code === "messaging/registration-token-not-registered" ||
        code === "messaging/invalid-registration-token"
      );
    })
    .map(({ idx }) => tokens[idx]);

  if (invalidTokens.length) {
    await userRef.set(
      {
        fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
        lastFcmTokenUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  }

  if (response.failureCount > 0) {
    const errorCodes = response.responses
      .map((result) => result?.error?.code || "")
      .filter((code) => code);
    console.log(
      `[Push] sendPushToUserRef user=${userRef.path} successCount=${response.successCount} ` +
        `failureCount=${response.failureCount} errors=${JSON.stringify(errorCodes)}`,
    );
  }

  return {
    sent: response.successCount > 0,
    userData,
    reason: response.successCount > 0 ? "sent" : "fcm_failed",
  };
}

function normalizeRegionSlug(raw) {
  const value = (raw || "").toString().trim().toLowerCase();
  if (!value) return "sydney";
  if (value === "gold coast") return "gold_coast";
  if (value === "abu dhabi") return "abu_dhabi";
  return value;
}

function isEnglishLanguage(raw) {
  const value = (raw || "").toString().trim().toLowerCase();
  return value.startsWith("en");
}

function inferUserLanguage(data = {}) {
  return (
    data.selectedLanguage ||
    data.language ||
    data.locale ||
    data.preferredLanguage ||
    ""
  )
    .toString()
    .trim()
    .toLowerCase();
}

function updatePushMessage({ updateType, targetName, isEvent, language }) {
  const isEn = isEnglishLanguage(language);
  const safeName =
    (targetName || "").toString().trim() ||
    (isEvent
      ? isEn
        ? "your event"
        : "seu evento"
      : isEn
        ? "your business"
        : "seu business");
  const type = (updateType || "").toString().trim().toLowerCase();

  function labelForType() {
    if (!isEvent) {
      if (type === "promotion") return isEn ? "a promotion" : "uma promoção";
      return isEn ? "an update" : "um aviso";
    }

    if (type === "new_batch") {
      return isEn ? "a new ticket release" : "um novo lote";
    }
    if (type === "price_change") {
      return isEn ? "a price update" : "uma mudança de preço";
    }
    if (type === "last_tickets") {
      return isEn ? "last tickets" : "últimos ingressos";
    }
    return isEn ? "an event update" : "um aviso";
  }

  const updateLabel = labelForType();

  if (!isEvent) {
    if (isEn) {
      return {
        title: `📣 ${safeName} posted ${updateLabel}!`,
        body: "Come check it out on meuBR.",
      };
    }
    return {
      title: `📣 ${safeName} publicou ${updateLabel}!`,
      body: "Venha conferir no meuBR.",
    };
  }

  if (isEn) {
    return {
      title: `📣 ${safeName} posted ${updateLabel}!`,
      body: "Come check it out on meuBR.",
    };
  }
  return {
    title: `📣 ${safeName} publicou ${updateLabel}!`,
    body: "Venha conferir no meuBR.",
  };
}

function favoriteUpdatePushText(language, targetName) {
  const isEn = isEnglishLanguage(language);
  const safeName = (targetName || "").toString().trim();

  if (safeName) {
    if (isEn) {
      return {
        title: `"${safeName}" posted something new ✨`,
        body: "Come check it out! 👀",
      };
    }

    return {
      title: `"${safeName}" publicou uma novidade ✨`,
      body: "Corre aqui pra conferir! 👀",
    };
  }

  if (isEn) {
    return {
      title: "Something new is here 👀",
      body: "One of your favorites just posted an update. Check it out now!",
    };
  }

  return {
    title: "Tem novidade por aqui 👀",
    body: "Um dos seus favoritos acabou de publicar uma atualização. Confira agora!",
  };
}

function normalizePushSnippet(raw, maxLength = 120) {
  const text = (raw || "").toString().replace(/\s+/g, " ").trim();
  if (!text) return "";
  if (text.length <= maxLength) return text;
  return `${text.slice(0, Math.max(0, maxLength - 3)).trimEnd()}...`;
}

function resolveFavoriteUpdatePushContent({
  messagePack,
  customTitle,
  customDescription,
}) {
  const fallbackTitle = normalizePushSnippet(messagePack?.title || "", 90);
  const fallbackBody = normalizePushSnippet(messagePack?.body || "", 120);
  const cleanTitle = normalizePushSnippet(customTitle, 90);
  const cleanDescription = normalizePushSnippet(customDescription, 120);
  const fullDescription = (customDescription || "").toString().trim();

  return {
    // Keep the actual push short, stable, and localized for the user's device.
    pushTitle: fallbackTitle,
    pushBody: fallbackBody || cleanTitle || cleanDescription,
    storedTitle: cleanTitle || fallbackTitle,
    storedMessage: fullDescription || fallbackBody,
  };
}

function favoriteUpdateMeaningfullyChanged(beforeData = {}, afterData = {}) {
  const comparableKeys = [
    "title",
    "description",
    "imageUrl",
    "updateType",
    "region",
  ];

  for (const key of comparableKeys) {
    const beforeValue = (beforeData[key] || "").toString().trim();
    const afterValue = (afterData[key] || "").toString().trim();
    if (beforeValue !== afterValue) return true;
  }

  const beforeExpiresAt = toDateFromFirestoreValue(beforeData.expiresAt);
  const afterExpiresAt = toDateFromFirestoreValue(afterData.expiresAt);
  const beforeMillis = beforeExpiresAt ? beforeExpiresAt.getTime() : 0;
  const afterMillis = afterExpiresAt ? afterExpiresAt.getTime() : 0;
  if (beforeMillis !== afterMillis) return true;

  return false;
}

async function collectBusinessUpdateRecipients({ firestore, businessRef }) {
  const userPathSet = new Set();

  const favoritesByBusinessRef = await firestore
    .collectionGroup("favorites")
    .where("businessRef", "==", businessRef)
    .get();
  for (const doc of favoritesByBusinessRef.docs) {
    const userRef = doc.ref.parent.parent;
    if (userRef?.path) userPathSet.add(userRef.path);
  }

  const favoritesByProfRef = await firestore
    .collectionGroup("favorites")
    .where("profRef", "==", businessRef)
    .get();
  for (const doc of favoritesByProfRef.docs) {
    const userRef = doc.ref.parent.parent;
    if (userRef?.path) userPathSet.add(userRef.path);
  }

  console.log(
    `[Updates] collectBusinessUpdateRecipients businessRef=${businessRef?.path || "null"} ` +
      `favoritesByBusinessRef=${favoritesByBusinessRef.size} ` +
      `favoritesByProfRef=${favoritesByProfRef.size} ` +
      `uniqueUsers=${userPathSet.size}`,
  );

  return [...userPathSet].map((path) => firestore.doc(path));
}

async function collectEventUpdateRecipients({ firestore, eventRef }) {
  const userPathSet = new Set();

  const favoritesByEventRef = await firestore
    .collectionGroup("favorites")
    .where("eventRef", "==", eventRef)
    .get();
  for (const doc of favoritesByEventRef.docs) {
    const userRef = doc.ref.parent.parent;
    if (userRef?.path) userPathSet.add(userRef.path);
  }

  const reminderDocs = await firestore
    .collectionGroup("event_reminders")
    .where("eventRef", "==", eventRef)
    .get();
  for (const doc of reminderDocs.docs) {
    const data = doc.data() || {};
    if (data.isActive !== true) continue;
    const userRef = doc.ref.parent.parent;
    if (userRef?.path) userPathSet.add(userRef.path);
  }

  console.log(
    `[Updates] collectEventUpdateRecipients eventRef=${eventRef?.path || "null"} ` +
      `favoritesByEventRef=${favoritesByEventRef.size} ` +
      `activeReminders=${reminderDocs.docs.filter((doc) => (doc.data() || {}).isActive === true).length} ` +
      `uniqueUsers=${userPathSet.size}`,
  );

  return [...userPathSet].map((path) => firestore.doc(path));
}

async function dispatchFavoriteUpdateNotifications({
  firestore,
  updateSnap,
  logPrefix = "create",
}) {
  const data = updateSnap.data() || {};
  console.log(
    `[Updates] dispatchFavoriteUpdateNotifications(${logPrefix}) start updateId=${updateSnap.id} path=${updateSnap.ref.path} ` +
      `isActive=${data.isActive === true} updateType=${(data.updateType || "").toString().trim()} ` +
      `businessRef=${normalizeDocRefPath(data.businessRef) || "null"} ` +
      `eventRef=${normalizeDocRefPath(data.eventRef) || "null"} ` +
      `region=${normalizeRegionSlug(data.region)}`,
  );

  if (data.isActive !== true) {
    console.log(`[Updates] skip updateId=${updateSnap.id} because isActive != true`);
    return null;
  }

  const expiresAt = toDateFromFirestoreValue(data.expiresAt);
  if (expiresAt && expiresAt.getTime() <= Date.now()) {
    console.log(
      `[Updates] skip updateId=${updateSnap.id} because expiresAt=${expiresAt.toISOString()} is in the past`,
    );
    return null;
  }

  const businessRefPath = normalizeDocRefPath(data.businessRef);
  const eventRefPath = normalizeDocRefPath(data.eventRef);
  const businessRef = businessRefPath ? firestore.doc(businessRefPath) : null;
  const eventRef = eventRefPath ? firestore.doc(eventRefPath) : null;
  if (!businessRef && !eventRef) {
    console.log(`[Updates] skip updateId=${updateSnap.id} because no businessRef/eventRef was found`);
    return null;
  }

  const isEvent = !!eventRef;
  const targetRef = eventRef || businessRef;
  const targetSnap = await targetRef.get();
  if (!targetSnap.exists) {
    console.log(
      `[Updates] skip updateId=${updateSnap.id} because targetRef=${targetRef?.path || "null"} does not exist`,
    );
    return null;
  }
  const targetData = targetSnap.data() || {};

  const targetName = isEvent
    ? (targetData.Nome || targetData.nome || "").toString().trim()
    : (targetData.nome || "").toString().trim();
  const updateType = (data.updateType || "").toString().trim().toLowerCase();
  const customTitle = (data.title || "").toString().trim();
  const customDescription = (data.description || "").toString().trim();
  const imageUrl = (data.imageUrl || "").toString().trim();
  const updateRegion = normalizeRegionSlug(data.region || targetData.region);
  const pushDispatchKey = `${updateSnap.id}_${logPrefix}_${Date.now()}`;

  const recipients = isEvent
    ? await collectEventUpdateRecipients({ firestore, eventRef })
    : await collectBusinessUpdateRecipients({ firestore, businessRef });

  console.log(
    `[Updates] updateId=${updateSnap.id} targetType=${isEvent ? "event" : "business"} ` +
      `targetRef=${targetRef?.path || "null"} targetName=${targetName || "-"} recipients=${recipients.length}`,
  );

  if (!recipients.length) {
    console.log(`[Updates] no recipients found for updateId=${updateSnap.id}`);
  }

  for (const userRef of recipients) {
    try {
      const userSnap = await userRef.get();
      if (!userSnap.exists) {
        console.log(
          `[Updates] skip user=${userRef.path} for updateId=${updateSnap.id} because user doc does not exist`,
        );
        continue;
      }
      const userData = userSnap.data() || {};
      if (userData.notificationsEnabled === false) {
        console.log(
          `[Updates] skip user=${userRef.path} for updateId=${updateSnap.id} because notificationsEnabled=false`,
        );
        continue;
      }
      if (userData.requestUpdatesEnabled === false) {
        console.log(
          `[Updates] skip user=${userRef.path} for updateId=${updateSnap.id} because requestUpdatesEnabled=false`,
        );
        continue;
      }

      const userLanguage = inferUserLanguage(userData);
      const messagePack = updatePushMessage({
        updateType,
        targetName,
        isEvent,
        language: userLanguage,
      });
      const pushContent = resolveFavoriteUpdatePushContent({
        messagePack,
        customTitle,
        customDescription,
      });

      await createFavoriteUpdateNotification({
        userRef,
        updateRef: updateSnap.ref,
        businessRef: isEvent ? null : businessRef,
        eventRef: isEvent ? eventRef : null,
        title: pushContent.storedTitle,
        message: pushContent.storedMessage,
        pushTitle: pushContent.pushTitle,
        pushBody: pushContent.pushBody,
        pushDispatchKey,
        updateType,
        region: updateRegion,
        targetName,
        imageUrl,
        targetRef,
        targetType: isEvent ? "event" : "business",
      });
      console.log(
        `[Updates] internal favorite update notification saved for user=${userRef.path} updateId=${updateSnap.id}`,
      );
    } catch (error) {
      console.log(
        `[Updates] dispatchFavoriteUpdateNotifications(${logPrefix}) warning user=${userRef.path} updateId=${updateSnap.id}: ${error?.stack || error}`,
      );
    }
  }

  console.log(
    `[Updates] dispatchFavoriteUpdateNotifications(${logPrefix}) finished updateId=${updateSnap.id}`,
  );
  return null;
}

exports.sendPushForUpdateCreated = functions.firestore
  .document("updates/{updateId}")
  .onCreate(async (snap) => {
    return dispatchFavoriteUpdateNotifications({
      firestore: admin.firestore(),
      updateSnap: snap,
      logPrefix: "create",
    });
  });

exports.sendPushForUpdateActivated = functions.firestore
  .document("updates/{updateId}")
  .onUpdate(async (change) => {
    const beforeData = change.before.data() || {};
    const afterData = change.after.data() || {};
    const beforeActive = beforeData.isActive === true;
    const afterActive = afterData.isActive === true;
    const meaningfulChange = favoriteUpdateMeaningfullyChanged(
      beforeData,
      afterData,
    );

    if (!afterActive) {
      return null;
    }

    if (beforeActive && !meaningfulChange) {
      return null;
    }

    return dispatchFavoriteUpdateNotifications({
      firestore: admin.firestore(),
      updateSnap: change.after,
      logPrefix: beforeActive ? "edit_active" : "activate",
    });
  });

exports.sendPushOnFavoriteUpdateNotificationWrite = functions.firestore
  .document("users/{userId}/update_notifications/{notificationId}")
  .onWrite(async (change, context) => {
    if (!change.after.exists) return null;

    const beforeData = change.before.exists ? change.before.data() || {} : {};
    const afterData = change.after.data() || {};
    const dispatchKey = (afterData.pushDispatchKey || "").toString().trim();
    const previousDispatchKey = (beforeData.pushDispatchKey || "")
      .toString()
      .trim();
    const sentKey = (afterData.pushSentKey || "").toString().trim();

    if (!dispatchKey) {
      console.log(
        `[Updates] skip favorite update push user=${context.params.userId} ` +
          `notificationId=${context.params.notificationId} reason=missing_dispatch_key`,
      );
      return null;
    }
    if (dispatchKey == sentKey) {
      console.log(
        `[Updates] skip favorite update push user=${context.params.userId} ` +
          `notificationId=${context.params.notificationId} reason=already_sent dispatchKey=${dispatchKey}`,
      );
      return null;
    }
    if (change.before.exists && dispatchKey == previousDispatchKey) {
      console.log(
        `[Updates] skip favorite update push user=${context.params.userId} ` +
          `notificationId=${context.params.notificationId} reason=dispatch_key_unchanged dispatchKey=${dispatchKey}`,
      );
      return null;
    }

    const userRef = change.after.ref.parent.parent;
    if (!userRef) return null;

    const targetType = (afterData.targetType || "").toString().trim().toLowerCase();
    const userSnap = await userRef.get();
    const userData = userSnap.exists ? userSnap.data() || {} : {};
    const fixedPushText = favoriteUpdatePushText(
      inferUserLanguage(userData),
      afterData.targetName,
    );
    const pushTitle = fixedPushText.title;
    const pushBody = fixedPushText.body;
    const message = (afterData.message || pushBody || "").toString().trim();
    const title = (afterData.title || pushTitle || "").toString().trim();

    const pushResult = await sendPushToUserRef({
      userRef,
      title: pushTitle,
      body: pushBody,
      preferenceField: "requestUpdatesEnabled",
      data: {
        type: "listing_update",
      },
    });

    await change.after.ref.set(
      {
        pushLastAttemptAt: admin.firestore.FieldValue.serverTimestamp(),
        pushLastDeliveryStatus: pushResult.sent ? "sent" : "not_sent",
        pushLastDeliveryReason: (pushResult.reason || "").toString(),
        pushSentKey: pushResult.sent ? dispatchKey : admin.firestore.FieldValue.delete(),
        pushLastSentAt: pushResult.sent
          ? admin.firestore.FieldValue.serverTimestamp()
          : admin.firestore.FieldValue.delete(),
      },
      { merge: true },
    );

    console.log(
      `[Updates] sendPushOnFavoriteUpdateNotificationWrite user=${userRef.path} ` +
        `notificationId=${context.params.notificationId} dispatchKey=${dispatchKey} ` +
        `sent=${pushResult.sent} reason=${pushResult.reason || "unknown"}`,
    );

    if (!pushResult.sent) return null;

    await createInAppNotification({
      userRef,
      businessRef:
        targetType === "business" && afterData.businessRef?.path ? afterData.businessRef : null,
      eventRef:
        targetType === "event" && afterData.eventRef?.path ? afterData.eventRef : null,
      type: "listing_update",
      title,
      message,
    });

    return null;
  });

exports.cleanupFavoriteUpdateNotificationsOnUpdateWrite = functions.firestore
  .document("updates/{updateId}")
  .onWrite(async (change, context) => {
    const firestore = admin.firestore();
    const updateId = context.params.updateId;
    const afterExists = change.after.exists;

    if (!afterExists) {
      const deletedCount = await deleteFavoriteUpdateNotificationsForUpdate({
        firestore,
        updateRef: change.before.ref,
      });
      console.log(
        `[Updates] cleanup on delete updateId=${updateId} removedNotifications=${deletedCount}`,
      );
      return null;
    }

    const data = change.after.data() || {};
    const expiresAt = toDateFromFirestoreValue(data.expiresAt);
    const isExpired = expiresAt && expiresAt.getTime() <= Date.now();
    const shouldCleanup = data.isActive !== true || isExpired;

    if (!shouldCleanup) {
      return null;
    }

    const deletedCount = await deactivateUpdateAndClearNotifications({
      firestore,
      updateDoc: change.after,
      reason: isExpired ? "expired" : "inactive",
    });
    console.log(
      `[Updates] cleanup on write updateId=${updateId} ` +
        `isActive=${data.isActive === true} isExpired=${!!isExpired} removedNotifications=${deletedCount}`,
    );
    return null;
  });

exports.cleanupExpiredFavoriteUpdateNotifications = functions.pubsub
  .schedule("every 15 minutes")
  .timeZone("Australia/Sydney")
  .onRun(async () => {
    const firestore = admin.firestore();
    const nowTs = admin.firestore.Timestamp.now();

    const expiredUpdatesSnapshot = await firestore
      .collection("updates")
      .where("expiresAt", "<=", nowTs)
      .limit(250)
      .get();

    if (expiredUpdatesSnapshot.empty) return null;

    let cleanedCount = 0;
    for (const updateDoc of expiredUpdatesSnapshot.docs) {
      const data = updateDoc.data() || {};
      const expiresAt = toDateFromFirestoreValue(data.expiresAt);
      if (!expiresAt || expiresAt.getTime() > Date.now()) continue;

      cleanedCount += await deactivateUpdateAndClearNotifications({
        firestore,
        updateDoc,
        reason: "expired",
      });
    }

    console.log(
      `[Updates] cleanupExpiredFavoriteUpdateNotifications processed=${expiredUpdatesSnapshot.size} removedNotifications=${cleanedCount}`,
    );
    return null;
  });

exports.sendScheduledEventReminders = functions.pubsub
  .schedule("every 15 minutes")
  .timeZone("Australia/Sydney")
  .onRun(async () => {
    const firestore = admin.firestore();
    const nowTs = admin.firestore.Timestamp.now();

    const remindersSnapshot = await firestore
      .collectionGroup("event_reminders")
      .where("isActive", "==", true)
      .where("scheduledFor", "<=", nowTs)
      .limit(200)
      .get();

    if (remindersSnapshot.empty) return null;

    for (const reminderDoc of remindersSnapshot.docs) {
      const reminderData = reminderDoc.data() || {};
      if (reminderData.notifiedAt) continue;

      const userRef = reminderDoc.ref.parent.parent;
      if (!userRef) continue;

      const userSnap = await userRef.get();
      if (!userSnap.exists) continue;
      const userData = userSnap.data() || {};

      const notificationsEnabled = userData.notificationsEnabled !== false;
      const eventRemindersEnabled = userData.eventRemindersEnabled !== false;

      if (!notificationsEnabled || !eventRemindersEnabled) {
        await reminderDoc.ref.set(
          {
            isActive: false,
            lastDeliveryStatus: "skipped_preferences_disabled",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
        continue;
      }

      const tokens = validFcmTokensFromUserData(userData);
      if (!tokens.length) {
        await reminderDoc.ref.set(
          {
            isActive: false,
            lastDeliveryStatus: "skipped_no_tokens",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
        continue;
      }

      const eventName = (reminderData.eventName || "").toString().trim();
      const reminderType = (reminderData.reminderType || "").toString().trim();
      const eventRefPath = normalizeDocRefPath(reminderData.eventRef);
      if (eventRefPath) {
        const eventSnap = await firestore.doc(eventRefPath).get();
        if (!eventSnap.exists) {
          await reminderDoc.ref.set(
            {
              isActive: false,
              lastDeliveryStatus: "cancelled_event_missing",
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            },
            { merge: true },
          );
          continue;
        }

        const eventData = eventSnap.data() || {};
        const eventStatus = (eventData.status || "").toString().toLowerCase().trim();
        const isPublic = eventData.publico === true;
        const eventEnd = resolveEventEndDateTime(eventData);
        const eventExpired = eventEnd && eventEnd.getTime() <= nowTs.toDate().getTime();
        if (!isPublic || eventStatus === "expired" || eventStatus === "archived" || eventExpired) {
          await reminderDoc.ref.set(
            {
              isActive: false,
              lastDeliveryStatus: "cancelled_expired_event",
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            },
            { merge: true },
          );
          continue;
        }
      }

      const userLanguage = inferUserLanguage(userData);
      const isEn = isEnglishLanguage(userLanguage);
      const title = isEn
        ? "Your event is coming up 🔔"
        : "Seu evento está chegando 🔔";
      const body = reminderMessageByType(
        reminderType,
        eventName,
        userLanguage,
      );

      let sentOk = false;
      let invalidTokens = [];
      try {
        const response = await admin.messaging().sendEachForMulticast({
          tokens,
          notification: {
            title,
            body,
          },
          data: {
            type: "event_reminder",
            reminderType: reminderType || "",
            eventId: reminderDoc.id,
          },
        });

        sentOk = response.successCount > 0;
        invalidTokens = response.responses
          .map((result, idx) => ({ result, idx }))
          .filter(({ result }) => {
            const code = result?.error?.code || "";
            return (
              code === "messaging/registration-token-not-registered" ||
              code === "messaging/invalid-registration-token"
            );
          })
          .map(({ idx }) => tokens[idx]);
      } catch (error) {
        console.error(
          `sendScheduledEventReminders error for ${reminderDoc.ref.path}:`,
          error?.message || error,
        );
      }

      const updateData = {
        isActive: false,
        notifiedAt: admin.firestore.FieldValue.serverTimestamp(),
        lastDeliveryStatus: sentOk ? "sent" : "failed",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      await reminderDoc.ref.set(updateData, { merge: true });

      if (sentOk) {
        await createInAppNotification({
          userRef,
          businessRef: null,
          type: "event_reminder",
          title,
          message: body,
        });
      }

      if (invalidTokens.length) {
        await userRef.set(
          {
            fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
            lastFcmTokenUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }
    }

    return null;
  });

exports.processEventLifecycle = functions.pubsub
  .schedule("every 30 minutes")
  .timeZone("Australia/Sydney")
  .onRun(async () => {
    const firestore = admin.firestore();
    const now = new Date();

    // 1) Normalize approved/public events into active when still valid.
    const approvedSnapshot = await firestore
      .collection("Eventos")
      .where("status", "==", "approved")
      .get();

    for (const eventDoc of approvedSnapshot.docs) {
      const data = eventDoc.data() || {};
      const endDateTime = resolveEventEndDateTime(data);
      const visibilityEndDateTime = resolveEventVisibilityEndDateTime(data);
      if (!endDateTime || !visibilityEndDateTime) continue;

      if (visibilityEndDateTime.getTime() > now.getTime() && data.publico === true) {
        await eventDoc.ref.set(
          {
            status: "active",
            startDateTime: resolveEventStartDateTime(data) || null,
            endDateTime: endDateTime,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }
    }

    // 2) Expire active events when endDateTime has passed.
    const publicSnapshot = await firestore
      .collection("Eventos")
      .where("publico", "==", true)
      .get();

    for (const eventDoc of publicSnapshot.docs) {
      const data = eventDoc.data() || {};
      const status = (data.status || "").toString().toLowerCase().trim();
      if (!(status === "active" || status === "approved")) continue;

      const endDateTime = resolveEventEndDateTime(data);
      const visibilityEndDateTime = resolveEventVisibilityEndDateTime(data);
      if (!endDateTime || !visibilityEndDateTime) continue;
      if (visibilityEndDateTime.getTime() > now.getTime()) continue;

      const archiveUntil = new Date(endDateTime.getTime() + 30 * 24 * 60 * 60 * 1000);

      await eventDoc.ref.set(
        {
          status: "expired",
          publico: false,
          frontpage: false,
          endDateTime: endDateTime,
          archiveUntil: archiveUntil,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      // Cancel any active reminders for this event.
      const remindersSnapshot = await firestore
        .collectionGroup("event_reminders")
        .where("eventRef", "==", eventDoc.ref)
        .where("isActive", "==", true)
        .get();

      for (const reminderDoc of remindersSnapshot.docs) {
        await reminderDoc.ref.set(
          {
            isActive: false,
            lastDeliveryStatus: "cancelled_expired_event",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );
      }

      const eventUpdatesSnapshot = await firestore
        .collection("updates")
        .where("eventRef", "==", eventDoc.ref)
        .get();

      for (const updateDoc of eventUpdatesSnapshot.docs) {
        const updateData = updateDoc.data() || {};
        if (updateData.isActive !== true) continue;
        await deactivateUpdateAndClearNotifications({
          firestore,
          updateDoc,
          reason: "expired_event",
        });
      }
    }

    // 3) Archive expired events when archiveUntil is reached.
    const expiredSnapshot = await firestore
      .collection("Eventos")
      .where("status", "==", "expired")
      .get();

    for (const eventDoc of expiredSnapshot.docs) {
      const data = eventDoc.data() || {};
      const archiveUntil = toDateFromFirestoreValue(data.archiveUntil);
      if (!archiveUntil) continue;
      if (archiveUntil.getTime() > now.getTime()) continue;

      await eventDoc.ref.set(
        {
          status: "archived",
          publico: false,
          frontpage: false,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
    }

    return null;
  });

async function applySubscriptionUpdatedState({ subscription }) {
  const subscriptionId = (subscription?.id || "").toString().trim();
  if (!subscriptionId) return;

  const businessDoc = await findBusinessBySubscriptionId(subscriptionId);
  if (!businessDoc) return;

  const status = (subscription?.status || "").toString().trim();
  const currentPeriodEnd = toDateFromUnixSeconds(subscription?.current_period_end);
  const trialEnd = toDateFromUnixSeconds(subscription?.trial_end);
  const nextBillingDate = toDateFromUnixSeconds(
    status === "trialing" ? subscription?.trial_end : subscription?.current_period_end,
  );

  const needsAttention =
    status === "past_due" || status === "unpaid" || status === "incomplete_expired";
  const isHealthy = status === "active" || status === "trialing";

  const updateData = {
    subscriptionStatus: status || null,
    paymentAttention: needsAttention,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  if (currentPeriodEnd) updateData.currentPeriodEnd = currentPeriodEnd;
  if (trialEnd) updateData.trialEndDate = trialEnd;
  if (nextBillingDate) updateData.nextBillingDate = nextBillingDate;

  if (needsAttention) {
    updateData.status = "paused_payment_issue";
    updateData.paymentIssueMessage = "Business pausado devido à falha de pagamento.";
    updateData.actionRequired = "update_payment_method";
  }
  if (isHealthy) {
    updateData.status = "active";
    updateData.paymentIssueMessage = admin.firestore.FieldValue.delete();
    updateData.actionRequired = admin.firestore.FieldValue.delete();
  }

  await businessDoc.ref.update(updateData);

  const businessData = businessDoc.data() || {};
  const subUid = (subscription?.metadata?.firebaseUid || "").toString().trim();
  const userRef =
    userRefFromBusinessData(businessData) ||
    userRefFromUid(uidFromBusinessData(businessData)) ||
    userRefFromUid(subUid);

  if (needsAttention) {
    const paymentTitle = "Atualize seu pagamento";
    const paymentMessage =
      "Seu business foi pausado devido a uma falha na cobrança. Atualize a forma de pagamento para reativá-lo.";

    await sendPushToUserRef({
      userRef,
      title: paymentTitle,
      body: paymentMessage,
      preferenceField: "paymentAlertsEnabled",
      data: {
        type: "payment_failed",
        businessRefPath: businessDoc.ref.path,
      },
    });

    await createInAppNotification({
      userRef,
      businessRef: businessDoc.ref,
      type: "payment_failed",
      title: paymentTitle,
      message: paymentMessage,
    });
  } else if (isHealthy) {
    await createInAppNotification({
      userRef,
      businessRef: businessDoc.ref,
      type: "payment_recovered",
      title: "Pagamento regularizado",
      message: "Seu business foi reativado com sucesso.",
    });
  }
}

exports.handleStripeWebhook = functions.https.onRequest(async (req, res) => {
  if (req.method !== "POST") {
    res.status(405).send("Method Not Allowed");
    return;
  }

  const isProd = req.query?.isProd === "true";
  const whSecret = webhookSecret(isProd);
  if (!whSecret || !whSecret.trim()) {
    res.status(500).send("Stripe webhook secret not configured.");
    return;
  }

  const sig = req.headers["stripe-signature"];
  if (!sig) {
    res.status(400).send("Missing stripe-signature header.");
    return;
  }

  try {
    const stripe = createStripeClient(isProd);
    const event = stripe.webhooks.constructEvent(req.rawBody, sig, whSecret);

    switch (event.type) {
      case "invoice.payment_failed":
        await applyPaymentFailedState({
          invoice: event.data.object,
          stripe,
          isProd,
        });
        break;
      case "invoice.paid":
        await applyPaymentRecoveredState({
          invoice: event.data.object,
          stripe,
        });
        break;
      case "customer.subscription.updated":
        await applySubscriptionUpdatedState({
          subscription: event.data.object,
        });
        break;
      default:
        break;
    }

    res.status(200).json({ received: true });
  } catch (error) {
    console.error(`handleStripeWebhook error: ${error?.message || error}`);
    res.status(400).send(`Webhook Error: ${error?.message || "unknown error"}`);
  }
});

const BUSINESS_PLAN_LOCAL = "local_business";
const BUSINESS_PLAN_ONLINE_NATIONAL = "online_national_business";
const BUSINESS_PLAN_ONLINE_INTERNATIONAL = "online_international_business";

const BUSINESS_PLAN_CATALOG = {
  [BUSINESS_PLAN_LOCAL]: {
    internalKey: "meubr_business_local_monthly_v1",
    productName: "MeuBR Business Local Mensal",
    unitAmount: 799,
  },
  [BUSINESS_PLAN_ONLINE_NATIONAL]: {
    internalKey: "meubr_business_online_national_monthly_v1",
    productName: "MeuBR Business Online Nacional Mensal",
    unitAmount: 1499,
  },
  [BUSINESS_PLAN_ONLINE_INTERNATIONAL]: {
    internalKey: "meubr_business_online_international_monthly_v1",
    productName: "MeuBR Business Online Internacional Mensal",
    unitAmount: 2999,
  },
};

function normalizeBusinessPlanType(raw) {
  const value = (raw || "").toString().trim().toLowerCase();
  if (value === BUSINESS_PLAN_ONLINE_NATIONAL) return BUSINESS_PLAN_ONLINE_NATIONAL;
  if (value === BUSINESS_PLAN_ONLINE_INTERNATIONAL) {
    return BUSINESS_PLAN_ONLINE_INTERNATIONAL;
  }
  return BUSINESS_PLAN_LOCAL;
}

async function getOrCreateBusinessMonthlyPrice(stripe, rawPlanType) {
  const planType = normalizeBusinessPlanType(rawPlanType);
  const plan = BUSINESS_PLAN_CATALOG[planType] || BUSINESS_PLAN_CATALOG[BUSINESS_PLAN_LOCAL];

  const products = await stripe.products.list({ limit: 100 });
  let product = products.data.find(
    (p) => p?.metadata?.internalKey === plan.internalKey,
  );

  if (!product) {
    product = await stripe.products.create({
      name: plan.productName,
      metadata: {
        internalKey: plan.internalKey,
        planType,
      },
    });
  }

  const prices = await stripe.prices.list({
    product: product.id,
    active: true,
    limit: 100,
  });
  let price = prices.data.find(
    (p) =>
      p.currency === "aud" &&
      p.type === "recurring" &&
      p.unit_amount === plan.unitAmount &&
      p.recurring?.interval === "month",
  );

  if (!price) {
    price = await stripe.prices.create({
      currency: "aud",
      unit_amount: plan.unitAmount,
      recurring: { interval: "month" },
      product: product.id,
      metadata: {
        internalKey: plan.internalKey,
        planType,
      },
    });
  }

  return price.id;
}

/**
 *
 */
exports.initStripePayment = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    return "Unauthenticated calls are not allowed.";
  }
  return await initPayment(data, true);
});

/**
 *
 */
exports.initStripeTestPayment = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      return "Unauthenticated calls are not allowed.";
    }
    return await initPayment(data, false);
  },
);

async function initPayment(data, isProd) {
  try {
    const stripe = createStripeClient(isProd);
    const safeEmail = (data?.email || "").toString().trim();
    const safeName = (data?.name || "").toString().trim();

    const customers = await stripe.customers.list({
      email: safeEmail,
      limit: 1,
    });
    var customer = customers.data[0];
    if (!customer) {
      customer = await stripe.customers.create({
        email: safeEmail,
        ...(safeName && { name: safeName }),
      });
    } else if (
      customer.email !== safeEmail ||
      (safeName && customer.name !== safeName)
    ) {
      customer = await stripe.customers.update(customer.id, {
        email: safeEmail,
        ...(safeName && { name: safeName }),
      });
    }

    const ephemeralKey = await stripe.ephemeralKeys.create(
      { customer: customer.id },
      { apiVersion: "2020-08-27" },
    );
    const paymentIntent = await stripe.paymentIntents.create({
      amount: data.amount,
      currency: data.currency,
      customer: customer.id,
      receipt_email: safeEmail || undefined,
      setup_future_usage: "off_session",
      ...(data.description && { description: data.description }),
    });

    return {
      paymentId: paymentIntent.id,
      paymentIntent: paymentIntent.client_secret,
      ephemeralKey: ephemeralKey.secret,
      customer: customer.id,
      success: true,
    };
  } catch (error) {
    console.log(`Error: ${error}`);
    return { success: false, error: userFacingMessage(error) };
  }
}

exports.scheduleBusinessSubscriptionCancel = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication is required.",
      );
    }

    const stripeSubscriptionId = (data?.stripeSubscriptionId || "").trim();
    const isProd = data?.isProd === true;

    if (!stripeSubscriptionId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "stripeSubscriptionId is required.",
      );
    }

    try {
      const stripe = createStripeClient(isProd);
      const subscription = await stripe.subscriptions.update(
        stripeSubscriptionId,
        {
          cancel_at_period_end: true,
        },
      );

      const currentPeriodEnd = Number(subscription.current_period_end || 0);

      return {
        success: true,
        subscriptionId: subscription.id,
        cancelAtPeriodEnd: subscription.cancel_at_period_end === true,
        currentPeriodEndSeconds: currentPeriodEnd || null,
        currentPeriodEndMs: currentPeriodEnd ? currentPeriodEnd * 1000 : null,
        status: subscription.status || null,
      };
    } catch (error) {
      console.log(`scheduleBusinessSubscriptionCancel error: ${error}`);
      throw new functions.https.HttpsError(
        "internal",
        userFacingMessage(error),
      );
    }
  },
);

exports.resumeBusinessSubscriptionCancel = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication is required.",
      );
    }

    const stripeSubscriptionId = (data?.stripeSubscriptionId || "").trim();
    const isProd = data?.isProd === true;

    if (!stripeSubscriptionId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "stripeSubscriptionId is required.",
      );
    }

    try {
      const stripe = createStripeClient(isProd);
      const subscription = await stripe.subscriptions.update(
        stripeSubscriptionId,
        {
          cancel_at_period_end: false,
          pause_collection: "",
        },
      );

      const currentPeriodEnd = Number(subscription.current_period_end || 0);

      return {
        success: true,
        subscriptionId: subscription.id,
        cancelAtPeriodEnd: subscription.cancel_at_period_end === true,
        currentPeriodEndSeconds: currentPeriodEnd || null,
        currentPeriodEndMs: currentPeriodEnd ? currentPeriodEnd * 1000 : null,
        status: subscription.status || null,
      };
    } catch (error) {
      console.log(`resumeBusinessSubscriptionCancel error: ${error}`);
      throw new functions.https.HttpsError(
        "internal",
        userFacingMessage(error),
      );
    }
  },
);

exports.adminPauseListingRequest = functions.https.onCall(
  async (data, context) => {
    const adminUser = await requireAdminContext(context);

    const requestRefPath = normalizeDocRefPath(data?.requestRefPath);
    if (!requestRefPath) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "requestRefPath is required.",
      );
    }

    const firestore = admin.firestore();
    const requestRef = firestore.doc(requestRefPath);
    const requestSnap = await requestRef.get();
    if (!requestSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Request not found.");
    }

    const requestData = requestSnap.data() || {};
    const requestType = (requestData.type || "").toString().toLowerCase().trim();
    if (requestType !== "pause_request") {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "This request is not a pause_request.",
      );
    }

    const targetRef =
      requestTargetRef({ ...requestData, ...data }) ||
      (normalizeDocRefPath(data?.targetRefPath)
        ? firestore.doc(normalizeDocRefPath(data?.targetRefPath))
        : null);
    if (!targetRef) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Target document reference is missing.",
      );
    }

    const targetSnap = await targetRef.get();
    if (!targetSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Target not found.");
    }

    const targetData = targetSnap.data() || {};
    const stripeSubscriptionId =
      (data?.stripeSubscriptionId || "").toString().trim() ||
      stripeSubscriptionIdFromData(targetData);
    const isProd = data?.isProd === true;

    let stripeStatus = null;
    if (targetRef.path.startsWith("Profissionais/") && stripeSubscriptionId) {
      const stripe = createStripeClient(isProd);
      const subscription = await stripe.subscriptions.update(
        stripeSubscriptionId,
        {
          cancel_at_period_end: false,
          pause_collection: {
            behavior: "void",
          },
        },
      );
      stripeStatus = (subscription.status || "").toString().trim() || null;
    }

    const batch = firestore.batch();
    batch.update(targetRef, {
      status: "paused",
      publico: false,
      pauseRequested: false,
      cancelRequested: false,
      homepage: false,
      homepageRequested: false,
      frontpage: false,
      isFeatured: false,
      featuredRequested: false,
      featuredUntil: admin.firestore.FieldValue.delete(),
      homepageCreativeImage: admin.firestore.FieldValue.delete(),
      homepageStatus: "paused",
      highlightStatus: "paused",
      pauseApprovedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    batch.update(requestRef, {
      status: "approved",
      reviewedAt: admin.firestore.FieldValue.serverTimestamp(),
      reviewedBy: adminUser.reviewer,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    await batch.commit();

    await settleHighlightRequestsForTarget(
      targetRef,
      "completed",
      "Impulsionamento encerrado porque a publicação foi suspensa pelo administrador.",
    );

    return {
      success: true,
      targetStatus: "paused",
      stripeStatus,
    };
  },
);

exports.adminCancelListingRequest = functions.https.onCall(
  async (data, context) => {
    const adminUser = await requireAdminContext(context);

    const requestRefPath = normalizeDocRefPath(data?.requestRefPath);
    if (!requestRefPath) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "requestRefPath is required.",
      );
    }

    const firestore = admin.firestore();
    const requestRef = firestore.doc(requestRefPath);
    const requestSnap = await requestRef.get();
    if (!requestSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Request not found.");
    }

    const requestData = requestSnap.data() || {};
    const requestType = (requestData.type || "").toString().toLowerCase().trim();
    if (requestType !== "cancel_request") {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "This request is not a cancel_request.",
      );
    }

    const targetRef =
      requestTargetRef({ ...requestData, ...data }) ||
      (normalizeDocRefPath(data?.targetRefPath)
        ? firestore.doc(normalizeDocRefPath(data?.targetRefPath))
        : null);
    if (!targetRef) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Target document reference is missing.",
      );
    }

    const targetSnap = await targetRef.get();
    if (!targetSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Target not found.");
    }

    const targetData = targetSnap.data() || {};
    const stripeSubscriptionId =
      (data?.stripeSubscriptionId || "").toString().trim() ||
      stripeSubscriptionIdFromData(targetData);
    const isProd = data?.isProd === true;

    let subscriptionCanceled = false;
    if (targetRef.path.startsWith("Profissionais/") && stripeSubscriptionId) {
      const stripe = createStripeClient(isProd);
      try {
        if (typeof stripe.subscriptions.cancel === "function") {
          await stripe.subscriptions.cancel(stripeSubscriptionId);
        } else {
          await stripe.subscriptions.del(stripeSubscriptionId);
        }
        subscriptionCanceled = true;
      } catch (error) {
        const code = (error?.code || "").toString().trim();
        if (code !== "resource_missing") {
          throw error;
        }
      }
    }

    await deleteStorageFilesByUrls(
      collectListingMediaUrls(targetData, requestData),
    );

    const batch = firestore.batch();
    batch.update(targetRef, {
      status: "deleted",
      publico: false,
      pauseRequested: false,
      cancelRequested: false,
      homepage: false,
      homepageRequested: false,
      frontpage: false,
      isFeatured: false,
      featuredRequested: false,
      featuredUntil: admin.firestore.FieldValue.delete(),
      homepageCreativeImage: admin.firestore.FieldValue.delete(),
      homepageStatus: "cancelled",
      highlightStatus: "cancelled",
      paymentAttention: false,
      paymentIssueMessage: admin.firestore.FieldValue.delete(),
      actionRequired: admin.firestore.FieldValue.delete(),
      deletedAt: admin.firestore.FieldValue.serverTimestamp(),
      deletedByAdmin: adminUser.reviewer,
      cancelApprovedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      ...(stripeSubscriptionId
        ? {
            cancelledStripeSubscriptionId: stripeSubscriptionId,
            stripeSubscriptionId: admin.firestore.FieldValue.delete(),
          }
        : {}),
    });
    batch.update(requestRef, {
      status: "approved",
      reviewedAt: admin.firestore.FieldValue.serverTimestamp(),
      reviewedBy: adminUser.reviewer,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    await batch.commit();

    await settleHighlightRequestsForTarget(
      targetRef,
      "cancelled",
      "Impulsionamento cancelado porque a publicação foi encerrada pelo administrador.",
    );

    return {
      success: true,
      targetStatus: "deleted",
      subscriptionCanceled,
    };
  },
);

exports.initBusinessTrialSetup = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication is required.",
    );
  }

  const isProd = data?.isProd === true;
  const email = (data?.email || context.auth.token.email || "").trim();
  const name = (data?.name || "").trim();

  if (!email) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "email is required.",
    );
  }

  try {
    const stripe = createStripeClient(isProd);
    const customers = await stripe.customers.list({
      email: email,
      limit: 1,
    });
    let customer = customers.data[0];
    if (!customer) {
      customer = await stripe.customers.create({
        email: email,
        ...(name && { name: name }),
        metadata: {
          firebaseUid: context.auth.uid,
        },
      });
    } else if (customer.email !== email || (name && customer.name !== name)) {
      customer = await stripe.customers.update(customer.id, {
        email: email,
        ...(name && { name: name }),
        metadata: {
          firebaseUid: context.auth.uid,
        },
      });
    }

    const ephemeralKey = await stripe.ephemeralKeys.create(
      { customer: customer.id },
      { apiVersion: "2020-08-27" },
    );
    const setupIntent = await stripe.setupIntents.create({
      customer: customer.id,
      usage: "off_session",
      automatic_payment_methods: { enabled: true },
      metadata: {
        firebaseUid: context.auth.uid,
        purpose: "business_trial_autopay",
      },
    });

    return {
      success: true,
      customer: customer.id,
      ephemeralKey: ephemeralKey.secret,
      setupIntent: setupIntent.client_secret,
      setupIntentId: setupIntent.id,
    };
  } catch (error) {
    console.log(`initBusinessTrialSetup error: ${error}`);
    throw new functions.https.HttpsError(
      "internal",
      userFacingMessage(error),
    );
  }
});

exports.initApprovalPaymentSetup = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication is required.",
    );
  }

  const isProd = data?.isProd === true;
  const email = (data?.email || context.auth.token.email || "").trim();
  const name = (data?.name || "").trim();

  if (!email) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "email is required.",
    );
  }

  try {
    const stripe = createStripeClient(isProd);
    const customers = await stripe.customers.list({
      email: email,
      limit: 1,
    });
    let customer = customers.data[0];
    if (!customer) {
      customer = await stripe.customers.create({
        email: email,
        ...(name && { name: name }),
        metadata: {
          firebaseUid: context.auth.uid,
        },
      });
    } else if (customer.email !== email || (name && customer.name !== name)) {
      customer = await stripe.customers.update(customer.id, {
        email: email,
        ...(name && { name: name }),
        metadata: {
          firebaseUid: context.auth.uid,
        },
      });
    }

    const ephemeralKey = await stripe.ephemeralKeys.create(
      { customer: customer.id },
      { apiVersion: "2020-08-27" },
    );
    const setupIntent = await stripe.setupIntents.create({
      customer: customer.id,
      usage: "off_session",
      automatic_payment_methods: { enabled: true },
      metadata: {
        firebaseUid: context.auth.uid,
        purpose: "approval_deferred_charge",
      },
    });

    return {
      success: true,
      customer: customer.id,
      ephemeralKey: ephemeralKey.secret,
      setupIntent: setupIntent.client_secret,
      setupIntentId: setupIntent.id,
    };
  } catch (error) {
    console.log(`initApprovalPaymentSetup error: ${error}`);
    throw new functions.https.HttpsError(
      "internal",
      userFacingMessage(error),
    );
  }
});

async function resolvePaymentMethodForApproval({
  stripe,
  stripeCustomerId = "",
  setupIntentId = "",
  requestedPaymentMethodId = "",
}) {
  let paymentMethodId = (requestedPaymentMethodId || "").toString().trim();
  let customerId = (stripeCustomerId || "").toString().trim();

  if (!paymentMethodId && customerId) {
    const customer = await stripe.customers.retrieve(customerId);
    const defaultPmRaw = customer?.invoice_settings?.default_payment_method;
    paymentMethodId =
      typeof defaultPmRaw === "string" ? defaultPmRaw.toString().trim() : "";
  }

  if (!paymentMethodId && setupIntentId) {
    const setupIntent = await stripe.setupIntents.retrieve(setupIntentId);
    if (!customerId && typeof setupIntent?.customer === "string") {
      customerId = setupIntent.customer.toString().trim();
    }
    const setupPaymentMethodRaw = setupIntent?.payment_method;
    paymentMethodId =
      typeof setupPaymentMethodRaw === "string"
        ? setupPaymentMethodRaw.toString().trim()
        : "";
  }

  if (!paymentMethodId && customerId) {
    const customerPaymentMethods = await stripe.paymentMethods.list({
      customer: customerId,
      type: "card",
      limit: 1,
    });
    paymentMethodId = customerPaymentMethods?.data?.[0]?.id || "";
  }

  if (customerId && paymentMethodId) {
    await stripe.customers.update(customerId, {
      invoice_settings: {
        default_payment_method: paymentMethodId,
      },
    });
  }

  return {
    customerId,
    paymentMethodId,
  };
}

exports.activateApprovedRequestPayment = functions.https.onCall(async (data, context) => {
  const adminContext = await requireAdminContext(context);
  const requestRefPath = (data?.requestRefPath || "").toString().trim();
  const isProd = data?.isProd === true;

  if (!requestRefPath) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "requestRefPath is required.",
    );
  }

  const firestore = admin.firestore();
  const requestRef = firestore.doc(requestRefPath);
  const requestSnap = await requestRef.get();
  if (!requestSnap.exists) {
    throw new functions.https.HttpsError("not-found", "Request not found.");
  }

  const requestData = requestSnap.data() || {};
  const paymentMode = (requestData.approvalPaymentMode || "").toString().trim();
  const paymentStatus =
    (requestData.approvalPaymentStatus || "").toString().trim().toLowerCase();

  if (!paymentMode || paymentMode === "none" || paymentStatus === "not_required") {
    return { success: true, activationSkipped: true };
  }

  if (
    paymentMode === "subscription" &&
    paymentStatus === "subscription_created" &&
    (requestData.stripeSubscriptionId || "").toString().trim()
  ) {
    return {
      success: true,
      stripeCustomerId: (requestData.approvalStripeCustomerId || "").toString().trim(),
      stripeSubscriptionId: (requestData.stripeSubscriptionId || "").toString().trim(),
      subscriptionStatus: (requestData.subscriptionStatus || "").toString().trim(),
      trialStartDateMs: requestData.trialStartDateMs || null,
      trialEndDateMs: requestData.trialEndDateMs || null,
      currentPeriodEndMs: requestData.currentPeriodEndMs || null,
      nextBillingDateMs: requestData.nextBillingDateMs || null,
      billingCycle: (requestData.billingCycle || "monthly").toString(),
    };
  }

  if (
    paymentMode === "one_time" &&
    paymentStatus === "charged" &&
    (requestData.paymentId || "").toString().trim()
  ) {
    return {
      success: true,
      stripeCustomerId: (requestData.approvalStripeCustomerId || "").toString().trim(),
      paymentId: (requestData.paymentId || "").toString().trim(),
    };
  }

  const targetRef = requestTargetRef(requestData);
  const targetSnap = targetRef ? await targetRef.get() : null;
  const targetData = targetSnap?.exists ? targetSnap.data() || {} : {};

  const stripe = createStripeClient(isProd);
  const stripeCustomerId = (
    requestData.approvalStripeCustomerId ||
    targetData.stripeCustomerId ||
    ""
  )
    .toString()
    .trim();
  const setupIntentId = (
    requestData.approvalSetupIntentId ||
    targetData.approvalSetupIntentId ||
    targetData.pendingSetupIntentId ||
    ""
  )
    .toString()
    .trim();
  const requestedPaymentMethodId = (
    requestData.approvalPaymentMethodId ||
    targetData.approvalPaymentMethodId ||
    ""
  )
    .toString()
    .trim();

  const { customerId, paymentMethodId } = await resolvePaymentMethodForApproval({
    stripe,
    stripeCustomerId,
    setupIntentId,
    requestedPaymentMethodId,
  });

  if (!customerId || !paymentMethodId) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "No saved payment method is available for this request.",
    );
  }

  await requestRef.set(
    {
      status: "approved_pending_activation",
      approvalPaymentStatus: "processing",
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      reviewedBy:
        (requestData.reviewedBy || "").toString().trim() || adminContext.reviewer,
    },
    { merge: true },
  );

  if (paymentMode === "subscription") {
    const monthlyPriceId = await getOrCreateBusinessMonthlyPrice(
      stripe,
      requestData.planType,
    );
    const trialEndDate = new Date();
    trialEndDate.setMonth(trialEndDate.getMonth() + 3);
    const trialEndUnix = Math.floor(trialEndDate.getTime() / 1000);

    const subscription = await stripe.subscriptions.create({
      customer: customerId,
      items: [{ price: monthlyPriceId }],
      trial_end: trialEndUnix,
      collection_method: "charge_automatically",
      default_payment_method: paymentMethodId,
      payment_settings: { save_default_payment_method: "on_subscription" },
      metadata: {
        requestRefPath,
        firebaseUid: (requestData.uid || "").toString().trim(),
        planType: normalizeBusinessPlanType(requestData.planType),
        ...(targetRef ? { targetRefPath: targetRef.path } : {}),
      },
    });

    const trialStart = Number(subscription.trial_start || 0);
    const trialEnd = Number(subscription.trial_end || 0);
    const currentPeriodEnd = Number(subscription.current_period_end || 0);
    const status = (subscription.status || "").toString().trim() || null;
    const nextBillingUnix = status === "trialing" ? trialEnd : currentPeriodEnd;

    await requestRef.set(
      {
        approvalStripeCustomerId: customerId,
        approvalPaymentMethodId: paymentMethodId,
        approvalPaymentStatus: "subscription_created",
        stripeSubscriptionId: subscription.id,
        subscriptionStatus: status,
        trialStartDateMs: trialStart ? trialStart * 1000 : null,
        trialEndDateMs: trialEnd ? trialEnd * 1000 : null,
        currentPeriodEndMs: currentPeriodEnd ? currentPeriodEnd * 1000 : null,
        nextBillingDateMs: nextBillingUnix ? nextBillingUnix * 1000 : null,
        billingCycle: "monthly",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    return {
      success: true,
      stripeCustomerId: customerId,
      stripeSubscriptionId: subscription.id,
      subscriptionStatus: status,
      trialStartDateMs: trialStart ? trialStart * 1000 : null,
      trialEndDateMs: trialEnd ? trialEnd * 1000 : null,
      currentPeriodEndMs: currentPeriodEnd ? currentPeriodEnd * 1000 : null,
      nextBillingDateMs: nextBillingUnix ? nextBillingUnix * 1000 : null,
      billingCycle: "monthly",
    };
  }

  if (paymentMode === "one_time") {
    const amountCents = Number(requestData.approvalAmountCents || 0);
    if (!Number.isFinite(amountCents) || amountCents <= 0) {
      await requestRef.set(
        {
          approvalPaymentStatus: "not_required",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );
      return { success: true, activationSkipped: true };
    }

    const currency = (requestData.approvalCurrency || "AUD").toString().toLowerCase();
    const description = (requestData.approvalDescription || "MeuBR approval charge")
      .toString()
      .trim();

    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amountCents),
      currency,
      customer: customerId,
      payment_method: paymentMethodId,
      off_session: true,
      confirm: true,
      description,
      metadata: {
        requestRefPath,
        reviewer: adminContext.reviewer,
        ...(targetRef ? { targetRefPath: targetRef.path } : {}),
      },
    });

    await requestRef.set(
      {
        approvalStripeCustomerId: customerId,
        approvalPaymentMethodId: paymentMethodId,
        approvalPaymentStatus: "charged",
        approvalPaymentCaptured: true,
        paymentId: paymentIntent.id,
        chargedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    return {
      success: true,
      stripeCustomerId: customerId,
      paymentId: paymentIntent.id,
    };
  }

  return { success: true, activationSkipped: true };
});

async function createBusinessSubscriptionWithTrialHandler(data, context) {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication is required.",
      );
    }

    const isProd = data?.isProd === true;
    const email = (data?.email || context.auth.token.email || "").trim();
    const name = (data?.name || "").trim();
    const businessRefPath = (data?.businessRefPath || "").trim();
    const setupIntentId = (data?.setupIntentId || "").trim();
    const requestedCustomerId = (data?.stripeCustomerId || "").trim();
    const requestedPaymentMethodId = (data?.defaultPaymentMethodId || "").trim();
    const trialMonthsRaw = Number(data?.trialMonths || 3);
    const trialMonths = Number.isFinite(trialMonthsRaw)
      ? Math.max(1, Math.min(12, Math.floor(trialMonthsRaw)))
      : 3;
    const planType = normalizeBusinessPlanType(data?.planType);

    if (!email) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "email is required.",
      );
    }

    try {
      const stripe = createStripeClient(isProd);
      const monthlyPriceId = await getOrCreateBusinessMonthlyPrice(
        stripe,
        planType,
      );

      let customer = null;
      if (requestedCustomerId) {
        customer = await stripe.customers.retrieve(requestedCustomerId);
      } else {
        const customers = await stripe.customers.list({
          email: email,
          limit: 1,
        });
        customer = customers.data[0];
        if (!customer) {
          customer = await stripe.customers.create({
            email: email,
            ...(name && { name: name }),
            metadata: {
              firebaseUid: context.auth.uid,
            },
          });
        }
      }
      const customerId = customer.id;

      if (customer.email !== email || (name && customer.name !== name)) {
        customer = await stripe.customers.update(customer.id, {
          email: email,
          ...(name && { name: name }),
          metadata: {
            ...(customer.metadata || {}),
            firebaseUid: context.auth.uid,
          },
        });
      }

      let paymentMethodId = requestedPaymentMethodId;
      if (!paymentMethodId) {
        const defaultPmRaw = customer?.invoice_settings?.default_payment_method;
        paymentMethodId =
          typeof defaultPmRaw === "string" ? defaultPmRaw : "";
      }
      if (!paymentMethodId && setupIntentId) {
        const setupIntent = await stripe.setupIntents.retrieve(setupIntentId);
        if (setupIntent?.customer && setupIntent.customer !== customerId) {
          customer = await stripe.customers.retrieve(setupIntent.customer);
        }
        const paymentMethodRaw = setupIntent?.payment_method;
        paymentMethodId =
          typeof paymentMethodRaw === "string" ? paymentMethodRaw : "";
      }
      if (!paymentMethodId) {
        const customerPaymentMethods = await stripe.paymentMethods.list({
          customer: customer.id,
          type: "card",
          limit: 1,
        });
        paymentMethodId = customerPaymentMethods?.data?.[0]?.id || "";
      }

      if (paymentMethodId) {
        await stripe.customers.update(customer.id, {
          invoice_settings: {
            default_payment_method: paymentMethodId,
          },
        });
      }

      const trialEndDate = new Date();
      trialEndDate.setMonth(trialEndDate.getMonth() + trialMonths);
      const trialEndUnix = Math.floor(trialEndDate.getTime() / 1000);

      const subscriptionPayload = {
        customer: customer.id,
        items: [
          {
            price: monthlyPriceId,
          },
        ],
        trial_end: trialEndUnix,
        collection_method: "charge_automatically",
        ...(paymentMethodId
          ? {
              default_payment_method: paymentMethodId,
              payment_settings: { save_default_payment_method: "on_subscription" },
            }
          : {}),
        metadata: {
          firebaseUid: context.auth.uid,
          planType,
          ...(businessRefPath && { businessRefPath }),
        },
      };

      const subscription = await stripe.subscriptions.create(subscriptionPayload);

      const trialStart = Number(subscription.trial_start || 0);
      const trialEnd = Number(subscription.trial_end || 0);
      const currentPeriodEnd = Number(subscription.current_period_end || 0);
      const status = subscription.status || null;
      const nextBillingUnix = status === "trialing" ? trialEnd : currentPeriodEnd;

      return {
        success: true,
        stripeCustomerId: customer.id,
        stripeSubscriptionId: subscription.id,
        subscriptionStatus: status,
        trialStartDateSeconds: trialStart || null,
        trialStartDateMs: trialStart ? trialStart * 1000 : null,
        trialEndDateSeconds: trialEnd || null,
        trialEndDateMs: trialEnd ? trialEnd * 1000 : null,
        currentPeriodEndSeconds: currentPeriodEnd || null,
        currentPeriodEndMs: currentPeriodEnd ? currentPeriodEnd * 1000 : null,
        nextBillingDateSeconds: nextBillingUnix || null,
        nextBillingDateMs: nextBillingUnix ? nextBillingUnix * 1000 : null,
        billingCycle: "monthly",
      };
    } catch (error) {
      console.log(`createBusinessSubscriptionWithTrial error: ${error}`);
      throw new functions.https.HttpsError(
        "internal",
        userFacingMessage(error),
      );
    }
}

exports.createBusinessSubscriptionWithTrial = functions.https.onCall(
  createBusinessSubscriptionWithTrialHandler,
);
exports.createBusinessSubscriptionWithTrialV2 = functions.https.onCall(
  createBusinessSubscriptionWithTrialHandler,
);

exports.createCustomerPortalSessionForBusiness = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication is required.",
      );
    }

    const businessRefPath = (data?.businessRefPath || "").toString().trim();
    const requestedReturnUrl = (data?.returnUrl || "").toString().trim();
    const isProd = data?.isProd === true;

    if (!businessRefPath) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "businessRefPath is required.",
      );
    }

    let businessRef = null;
    try {
      businessRef = admin.firestore().doc(businessRefPath);
    } catch (_) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Invalid businessRefPath.",
      );
    }

    const businessSnap = await businessRef.get();
    if (!businessSnap.exists) {
      throw new functions.https.HttpsError(
        "not-found",
        "Business not found.",
      );
    }

    const businessData = businessSnap.data() || {};
    const signedUserRef = admin.firestore().doc(`users/${context.auth.uid}`);
    const ownerRef = userRefFromBusinessData(businessData);
    const ownerUid = uidFromBusinessData(businessData);
    const belongsToUser =
      (ownerRef && ownerRef.path === signedUserRef.path) ||
      (ownerUid && ownerUid === context.auth.uid);

    if (!belongsToUser) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "You do not have permission to manage this business payment.",
      );
    }

    const stripeCustomerId = (businessData.stripeCustomerId || "")
      .toString()
      .trim();
    if (!stripeCustomerId) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "This business has no Stripe customer configured.",
      );
    }

    const returnUrl =
      requestedReturnUrl || "meubr3://meubr3.com/primeirapag?fromPortal=1";

    try {
      const stripe = createStripeClient(isProd);
      let session;
      try {
        session = await stripe.billingPortal.sessions.create({
          customer: stripeCustomerId,
          return_url: returnUrl,
          flow_data: {
            type: "payment_method_update",
            after_completion: {
              type: "redirect",
              redirect: {
                return_url: returnUrl,
              },
            },
          },
        });
      } catch (flowError) {
        const message = `${flowError?.message || ""}`.toLowerCase();
        if (
          message.includes("flow_data") ||
          message.includes("after_completion")
        ) {
          session = await stripe.billingPortal.sessions.create({
            customer: stripeCustomerId,
            return_url: returnUrl,
          });
        } else {
          throw flowError;
        }
      }

      return {
        success: true,
        url: session.url || "",
      };
    } catch (error) {
      console.log(`createCustomerPortalSessionForBusiness error: ${error}`);
      throw new functions.https.HttpsError(
        "internal",
        userFacingMessage(error),
      );
    }
  },
);

exports.syncBusinessSubscriptionAfterPortal = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication is required.",
      );
    }

    const businessRefPath = (data?.businessRefPath || "").toString().trim();
    const isProd = data?.isProd === true;

    if (!businessRefPath) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "businessRefPath is required.",
      );
    }

    const businessRef = admin.firestore().doc(businessRefPath);
    const businessSnap = await businessRef.get();
    if (!businessSnap.exists) {
      throw new functions.https.HttpsError("not-found", "Business not found.");
    }

    const businessData = businessSnap.data() || {};
    const signedUserRef = admin.firestore().doc(`users/${context.auth.uid}`);
    const ownerRef = userRefFromBusinessData(businessData);
    const ownerUid = uidFromBusinessData(businessData);
    const belongsToUser =
      (ownerRef && ownerRef.path === signedUserRef.path) ||
      (ownerUid && ownerUid === context.auth.uid);

    if (!belongsToUser) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "You do not have permission to manage this business payment.",
      );
    }

    const stripeSubscriptionId = (businessData.stripeSubscriptionId || "")
      .toString()
      .trim();
    if (!stripeSubscriptionId) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "This business has no Stripe subscription configured.",
      );
    }

    const stripe = createStripeClient(isProd);

    try {
      let subscription = await stripe.subscriptions.retrieve(
        stripeSubscriptionId,
      );

      const latestInvoiceId =
        typeof subscription.latest_invoice === "string"
          ? subscription.latest_invoice
          : subscription.latest_invoice?.id || "";

      if (latestInvoiceId) {
        try {
          const latestInvoice = await stripe.invoices.retrieve(latestInvoiceId);
          const invoiceStatus = (latestInvoice?.status || "").toString().trim();
          const amountRemaining = Number(
            latestInvoice?.amount_remaining ?? latestInvoice?.amount_due ?? 0,
          );
          const shouldRetry =
            ["open", "past_due", "uncollectible"].includes(invoiceStatus) &&
            amountRemaining > 0;

          if (shouldRetry) {
            await stripe.invoices.pay(latestInvoiceId);
          }
        } catch (_) {}
      }

      subscription = await stripe.subscriptions.retrieve(stripeSubscriptionId);

      const status = (subscription?.status || "").toString().trim();
      const currentPeriodEnd = toDateFromUnixSeconds(subscription?.current_period_end);
      const trialEnd = toDateFromUnixSeconds(subscription?.trial_end);
      const nextBillingDate = toDateFromUnixSeconds(
        status === "trialing"
          ? subscription?.trial_end
          : subscription?.current_period_end,
      );

      const needsAttention =
        status === "past_due" ||
        status === "unpaid" ||
        status === "incomplete_expired";
      const isHealthy = status === "active" || status === "trialing";

      const updateData = {
        subscriptionStatus: status || null,
        paymentAttention: needsAttention,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      };
      if (currentPeriodEnd) updateData.currentPeriodEnd = currentPeriodEnd;
      if (trialEnd) updateData.trialEndDate = trialEnd;
      if (nextBillingDate) updateData.nextBillingDate = nextBillingDate;

      if (needsAttention) {
        updateData.status = "paused_payment_issue";
        updateData.paymentIssueMessage = "Business pausado devido à falha de pagamento.";
        updateData.actionRequired = "update_payment_method";
      }
      if (isHealthy) {
        updateData.status = "active";
        updateData.paymentIssueMessage = admin.firestore.FieldValue.delete();
        updateData.actionRequired = admin.firestore.FieldValue.delete();
      }

      await businessRef.update(updateData);

      return {
        success: true,
        status: status || null,
        paymentAttention: needsAttention,
        nextBillingDateMs: nextBillingDate ? nextBillingDate.getTime() : null,
      };
    } catch (error) {
      console.log(`syncBusinessSubscriptionAfterPortal error: ${error}`);
      throw new functions.https.HttpsError(
        "internal",
        userFacingMessage(error),
      );
    }
  },
);

exports.sendPushOnAdminRequestStatusChange = functions.firestore
  .document("admin_requests/{requestId}")
  .onUpdate(async (change, context) => {
    const beforeData = change.before.data() || {};
    const afterData = change.after.data() || {};

    const beforeStatus = (beforeData.status || "").toString().toLowerCase().trim();
    const afterStatus = (afterData.status || "").toString().toLowerCase().trim();
    if (!afterStatus || beforeStatus === afterStatus) return null;

    let userRef = null;
    if (afterData.userRef && typeof afterData.userRef.path === "string") {
      userRef = afterData.userRef;
    }

    if (!userRef) {
      const businessRefPath = normalizeDocRefPath(afterData.businessRef);
      const eventRefPath = normalizeDocRefPath(afterData.eventRef);

      if (businessRefPath) {
        const businessSnap = await admin.firestore().doc(businessRefPath).get();
        if (businessSnap.exists) {
          const businessData = businessSnap.data() || {};
          userRef =
            userRefFromBusinessData(businessData) ||
            userRefFromUid(uidFromBusinessData(businessData));
        }
      } else if (eventRefPath) {
        const eventSnap = await admin.firestore().doc(eventRefPath).get();
        if (eventSnap.exists) {
          const eventData = eventSnap.data() || {};
          const eventUserRefPath =
            normalizeDocRefPath(eventData.userRef) ||
            normalizeDocRefPath(eventData.userref);
          if (eventUserRefPath) userRef = admin.firestore().doc(eventUserRefPath);
        }
      }
    }

    if (!userRef) return null;

    const requestType = (afterData.type || "").toString().toLowerCase().trim();
    const userSnap = await userRef.get();
    const userData = userSnap.exists ? userSnap.data() || {} : {};
    const inferredLanguage =
      inferUserLanguage(userData) ||
      (afterData.language || "").toString().trim().toLowerCase();
    const isEn = inferredLanguage.startsWith("en");
    const title = isEn ? "Request status updated" : "Status da solicitação atualizado";
    const message = isEn
      ? 'Your request has been updated. Check "My Ads".'
      : 'Sua solicitação foi atualizada. Confira em "Meus anúncios".';

    const pushResult = await sendPushToUserRef({
      userRef,
      title,
      body: message,
      preferenceField: "requestUpdatesEnabled",
      data: {
        type: "request_status_update",
        requestId: (context.params.requestId || "").toString(),
        requestType,
        status: afterStatus,
      },
    });

    if (pushResult.sent) {
      await createInAppNotification({
        userRef,
        businessRef:
          afterData.businessRef && typeof afterData.businessRef.path === "string"
            ? afterData.businessRef
            : null,
        eventRef:
          afterData.eventRef && typeof afterData.eventRef.path === "string"
            ? afterData.eventRef
            : null,
        type: "request_status_update",
        title,
        message,
      });
    }

    return null;
  });

exports.sendPushOnSupportReplyUpdate = functions.firestore
  .document("support_requests/{requestId}")
  .onUpdate(async (change, context) => {
    const beforeData = change.before.data() || {};
    const afterData = change.after.data() || {};

    const beforeReply = (beforeData.adminReply || "").toString().trim();
    const afterReply = (afterData.adminReply || "").toString().trim();
    const beforeUnread =
      beforeData.hasUnreadReply === true || beforeData.hasNewAdminReply === true;
    const afterUnread =
      afterData.hasUnreadReply === true || afterData.hasNewAdminReply === true;
    const beforeStatus = (beforeData.status || "").toString().trim().toLowerCase();
    const afterStatus = (afterData.status || "").toString().trim().toLowerCase();

    const hasNewReplyText = !!afterReply && beforeReply !== afterReply;
    const justMarkedUnread = !beforeUnread && afterUnread;
    const becameAnswered =
      (afterStatus === "answered" || afterStatus === "responded") &&
      afterStatus !== beforeStatus;

    // Notify only when there's an actual new admin reply event.
    if (!afterUnread || (!hasNewReplyText && !justMarkedUnread && !becameAnswered)) {
      return null;
    }

    let userRef = null;
    if (afterData.userRef && typeof afterData.userRef.path === "string") {
      userRef = afterData.userRef;
    } else {
      const uid =
        (afterData.uid || "").toString().trim() ||
        (afterData.userUid || "").toString().trim() ||
        (afterData.userId || "").toString().trim();
      if (uid) userRef = userRefFromUid(uid);
    }

    if (!userRef) return null;

    const userSnap = await userRef.get();
    const userData = userSnap.exists ? userSnap.data() || {} : {};
    const userLanguage =
      inferUserLanguage(userData) ||
      (afterData.language || "").toString().trim();
    const isEn = isEnglishLanguage(userLanguage);
    const title = isEn
      ? "You have a new reply"
      : "Você recebeu uma resposta";
    const message = isEn
      ? "meuBR replied to your message. Tap to view."
      : "O meuBR respondeu sua mensagem. Toque para ver.";
    const requestId = (context.params.requestId || "").toString().trim();

    const pushResult = await sendPushToUserRef({
      userRef,
      title,
      body: message,
      preferenceField: "requestUpdatesEnabled",
      data: {
        type: "support_reply",
        requestId,
        supportRequestRefPath: change.after.ref.path,
      },
    });

    // Keep an in-app trail even if push is blocked by preferences.
    await createInAppNotification({
      userRef,
      type: "support_reply",
      title,
      message,
    });

    if (!pushResult.sent) {
      console.log(
        `sendPushOnSupportReplyUpdate: no push sent for ${userRef.path} (preferences/tokens).`,
      );
    }

    return null;
  });

exports.syncBusinessCreateRequestStatus = functions.firestore
  .document("Profissionais/{businessId}")
  .onWrite(async (change) => {
    if (!change.after.exists) return null;

    const afterData = change.after.data() || {};
    const beforeData = change.before.exists ? change.before.data() || {} : {};

    const afterStatus = (afterData.status || "").toString().toLowerCase().trim();
    const beforeStatus = (beforeData.status || "").toString().toLowerCase().trim();
    const afterPublico = afterData.publico === true;
    const beforePublico = beforeData.publico === true;

    const isApprovedNow = afterStatus === "active" || afterPublico;
    const wasApprovedBefore = beforeStatus === "active" || beforePublico;

    // Only react when a business becomes approved/active.
    if (!isApprovedNow || wasApprovedBefore) return null;

    const firestore = admin.firestore();
    const requestsSnapshot = await firestore
      .collection("admin_requests")
      .where("businessRef", "==", change.after.ref)
      .where("type", "==", "business_create")
      .get();

    if (!requestsSnapshot.empty) {
      const batch = firestore.batch();
      for (const requestDoc of requestsSnapshot.docs) {
        const requestData = requestDoc.data() || {};
        const requestStatus = (requestData.status || "")
          .toString()
          .toLowerCase()
          .trim();

        if (requestStatus === "approved") continue;

        batch.update(requestDoc.ref, {
          status: "approved",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return null;
    }

    // Safety net: if the creation request does not exist, create it already approved.
    const fallbackUserRef =
      userRefFromBusinessData(afterData) || userRefFromUid(uidFromBusinessData(afterData));

    await firestore.collection("admin_requests").add({
      type: "business_create",
      status: "approved",
      userRef: fallbackUserRef,
      businessRef: change.after.ref,
      seenByAdmin: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return null;
  });

/**
 * Sanitize the error message for the user.
 */
function userFacingMessage(error) {
  return error.type
    ? error.message
    : "An error occurred, developers have been alerted";
}
exports.onUserDeleted = functions.auth.user().onDelete(async (user) => {
  const firestore = admin.firestore();
  const userRef = firestore.doc(`users/${user.uid}`);
  const docsToDelete = new Map();
  const storageUrls = new Set();

  queueDocRefForDelete(docsToDelete, userRef);

  const userSnap = await userRef.get().catch(() => null);
  if (userSnap?.exists) {
    const userData = userSnap.data() || {};
    addUrlCandidate(storageUrls, userData.photo_url);
    addUrlCandidate(storageUrls, userData.photoUrl);
  }

  const businessSnapshot = await firestore
    .collection("Profissionais")
    .where("userref", "==", userRef)
    .get();
  const businessRefs = [];
  queueSnapshotDocsForDelete(businessSnapshot, docsToDelete, (data, ref) => {
    businessRefs.push(ref);
    for (const url of collectListingMediaUrls(data, {})) {
      storageUrls.add(url);
    }
  });

  const eventSnapshot = await firestore
    .collection("Eventos")
    .where("userRef", "==", userRef)
    .get();
  const eventRefs = [];
  queueSnapshotDocsForDelete(eventSnapshot, docsToDelete, (data, ref) => {
    eventRefs.push(ref);
    for (const url of collectListingMediaUrls(data, {})) {
      storageUrls.add(url);
    }
  });

  await collectDocsByUserReference({
    firestore,
    queue: docsToDelete,
    collectionName: "admin_requests",
    userRef,
  });
  await collectDocsByUserReference({
    firestore,
    queue: docsToDelete,
    collectionName: "support_requests",
    userRef,
    onData: (data) => {
      addUrlCandidate(storageUrls, data.attachmentUrl);
    },
  });
  await collectDocsByUserReference({
    firestore,
    queue: docsToDelete,
    collectionName: "Assinaturas",
    userRef,
  });
  await collectDocsByUserReference({
    firestore,
    queue: docsToDelete,
    collectionName: "ComprasUsuario",
    userRef,
  });
  await collectDocsByUserReference({
    firestore,
    queue: docsToDelete,
    collectionName: "banner",
    userRef,
    fieldName: "userref",
    onData: (data) => {
      addUrlCandidate(storageUrls, data.imagem);
    },
  });

  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "admin_requests",
    fieldName: "businessRef",
    refs: businessRefs,
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "admin_requests",
    fieldName: "eventRef",
    refs: eventRefs,
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "updates",
    fieldName: "businessRef",
    refs: businessRefs,
    onData: (data) => {
      addUrlCandidate(storageUrls, data.imageUrl);
    },
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "updates",
    fieldName: "eventRef",
    refs: eventRefs,
    onData: (data) => {
      addUrlCandidate(storageUrls, data.imageUrl);
    },
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "favorites",
    fieldName: "businessRef",
    refs: businessRefs,
    collectionGroup: true,
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "favorites",
    fieldName: "profRef",
    refs: businessRefs,
    collectionGroup: true,
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "favorites",
    fieldName: "eventRef",
    refs: eventRefs,
    collectionGroup: true,
  });
  await collectDocsByReference({
    firestore,
    queue: docsToDelete,
    collectionName: "event_reminders",
    fieldName: "eventRef",
    refs: eventRefs,
    collectionGroup: true,
  });

  await deleteStorageFilesByUrls([...storageUrls]);
  await deleteStoragePrefix(`users/${user.uid}/uploads`);
  await deleteStoragePrefix(`support_requests/${user.uid}`);

  const refsToDelete = collapseDocRefsForDelete(
    [...docsToDelete.values()],
    userRef,
  );

  for (const docRef of refsToDelete) {
    console.log(`Deleting document tree ${docRef.path}`);
    await deleteDocumentRecursively(docRef);
  }
});
