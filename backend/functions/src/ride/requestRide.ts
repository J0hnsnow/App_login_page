import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { calculateFare } from "@nduthi/pricing-service";
import { distanceKm } from "@nduthi/dispatch-service";
import { validateRideRequest } from "@nduthi/ride-service";

export const requestRide = onCall({
  region: "us-central1",
  enforceAppCheck: true,
  consumeAppCheckToken: true,
}, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in to request a ride.");
  }

  let input;
  try {
    input = validateRideRequest(request.data);
  } catch (error) {
    throw new HttpsError(
      "invalid-argument",
      error instanceof Error ? error.message : "Invalid ride request.",
    );
  }

  const routeDistanceKm = distanceKm(
    input.origin,
    input.destination,
  );
  const durationMinutes = Math.max(1, Math.ceil(routeDistanceKm / 0.45));
  const estimate = calculateFare({
    distanceKm: routeDistanceKm,
    durationMinutes,
  });
  const rideRef = getFirestore().collection("rides").doc();
  const now = Timestamp.now();

  await rideRef.set({
    riderId: request.auth.uid,
    origin: input.origin,
    destination: input.destination,
    estimate,
    status: "requested",
    createdAt: now,
    updatedAt: now,
  });

  return { rideId: rideRef.id };
});
