import { getFirestore, Timestamp } from "firebase-admin/firestore";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { chooseNearestDriver } from "@nduthi/dispatch-service";

export const dispatchRequestedRide = onDocumentCreated(
  {
    document: "rides/{rideId}",
    region: "us-central1",
  },
  async (event) => {
    const ride = event.data?.data();
    if (!ride || ride.status !== "requested") {
      return;
    }

    const firestore = getFirestore();
    const driversSnapshot = await firestore
      .collection("drivers")
      .where("available", "==", true)
      .limit(25)
      .get();
    const drivers = driversSnapshot.docs
      .map((document) => {
        const data = document.data();
        const location = data.location;
        if (
          !location ||
          !Number.isFinite(location.latitude) ||
          !Number.isFinite(location.longitude)
        ) {
          return undefined;
        }
        return {
          id: document.id,
          location: {
            latitude: location.latitude,
            longitude: location.longitude,
          },
        };
      })
      .filter((driver) => driver !== undefined);
    const driver = chooseNearestDriver(ride.origin, drivers);
    if (!driver) {
      return;
    }

    const rideRef = firestore.collection("rides").doc(event.params.rideId);
    const driverRef = firestore.collection("drivers").doc(driver.id);
    await firestore.runTransaction(async (transaction) => {
      const [rideSnapshot, driverSnapshot] = await Promise.all([
        transaction.get(rideRef),
        transaction.get(driverRef),
      ]);
      if (
        rideSnapshot.data()?.status !== "requested" ||
        !driverSnapshot.data()?.available
      ) {
        return;
      }

      transaction.update(rideRef, {
        assignedDriverId: driver.id,
        status: "accepted",
        updatedAt: Timestamp.now(),
      });
      transaction.update(driverRef, {
        available: false,
        updatedAt: Timestamp.now(),
      });
    });
  },
);
