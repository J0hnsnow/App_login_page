import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

export const cancelRide = onCall({
  region: "us-central1",
  enforceAppCheck: true,
  consumeAppCheckToken: true,
}, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in to cancel a ride.");
  }

  const rideId = request.data?.rideId;
  if (typeof rideId !== "string" || rideId.length === 0) {
    throw new HttpsError("invalid-argument", "A rideId is required.");
  }

  const rideRef = getFirestore().collection("rides").doc(rideId);
  await getFirestore().runTransaction(async (transaction) => {
    const snapshot = await transaction.get(rideRef);
    if (!snapshot.exists) {
      throw new HttpsError("not-found", "Ride not found.");
    }
    if (snapshot.data()?.riderId !== request.auth!.uid) {
      throw new HttpsError("permission-denied", "This ride is not yours.");
    }
    if (!["requested", "accepted"].includes(snapshot.data()?.status)) {
      throw new HttpsError("failed-precondition", "The ride cannot be cancelled.");
    }

    const ride = snapshot.data()!;
    transaction.update(rideRef, {
      status: "cancelled",
      updatedAt: Timestamp.now(),
    });
    if (ride.status === "accepted" && ride.assignedDriverId) {
      transaction.update(
        getFirestore().collection("drivers").doc(ride.assignedDriverId),
        {
          available: true,
          updatedAt: Timestamp.now(),
        },
      );
    }
  });

  return { rideId };
});
