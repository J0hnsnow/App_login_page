import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

const allowedTransitions = new Map([
  ["accepted", "enRoute"],
  ["enRoute", "arrived"],
  ["arrived", "completed"],
]);

export const updateRideStatus = onCall(
  {
    region: "us-central1",
    enforceAppCheck: true,
    consumeAppCheckToken: true,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in as a driver.");
    }

    const rideId = request.data?.rideId;
    const nextStatus = request.data?.status;
    if (typeof rideId !== "string" || typeof nextStatus !== "string") {
      throw new HttpsError("invalid-argument", "Ride and status are required.");
    }

    const rideRef = getFirestore().collection("rides").doc(rideId);
    await getFirestore().runTransaction(async (transaction) => {
      const snapshot = await transaction.get(rideRef);
      if (!snapshot.exists) {
        throw new HttpsError("not-found", "Ride not found.");
      }
      const ride = snapshot.data()!;
      if (ride.assignedDriverId !== request.auth!.uid) {
        throw new HttpsError("permission-denied", "You are not assigned to this ride.");
      }
      if (allowedTransitions.get(ride.status) !== nextStatus) {
        throw new HttpsError("failed-precondition", "Invalid status transition.");
      }

      transaction.update(rideRef, {
        status: nextStatus,
        updatedAt: Timestamp.now(),
      });
      if (nextStatus === "completed") {
        transaction.update(
          getFirestore().collection("drivers").doc(request.auth!.uid),
          {
            available: true,
            updatedAt: Timestamp.now(),
          },
        );
      }
    });

    return { rideId, status: nextStatus };
  },
);
