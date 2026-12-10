import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

export const acceptRide = onCall({
  region: "us-central1",
  enforceAppCheck: true,
  consumeAppCheckToken: true,
}, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in as a driver.");
  }

  const rideId = request.data?.rideId;
  if (typeof rideId !== "string" || rideId.length === 0) {
    throw new HttpsError("invalid-argument", "A rideId is required.");
  }

  const firestore = getFirestore();
  const rideRef = firestore.collection("rides").doc(rideId);
  const driverRef = firestore.collection("drivers").doc(request.auth.uid);

  await firestore.runTransaction(async (transaction) => {
    const [rideSnapshot, driverSnapshot] = await Promise.all([
      transaction.get(rideRef),
      transaction.get(driverRef),
    ]);
    if (!rideSnapshot.exists || !driverSnapshot.exists) {
      throw new HttpsError("not-found", "Ride or driver not found.");
    }
    if (rideSnapshot.data()?.status !== "requested") {
      throw new HttpsError("failed-precondition", "Ride is no longer available.");
    }
    if (!driverSnapshot.data()?.available) {
      throw new HttpsError("failed-precondition", "Driver is unavailable.");
    }

    transaction.update(rideRef, {
      assignedDriverId: request.auth!.uid,
      status: "accepted",
      updatedAt: Timestamp.now(),
    });
    transaction.update(driverRef, {
      available: false,
      updatedAt: Timestamp.now(),
    });
  });

  return { rideId };
});
