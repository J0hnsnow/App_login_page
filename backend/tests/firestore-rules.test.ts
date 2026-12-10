import { readFileSync } from "node:fs";
import {
  assertFails,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { after, before, beforeEach, test } from "node:test";

const projectId = "demo-nduthi";
let environment: RulesTestEnvironment;

before(async () => {
  environment = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules: readFileSync("../firestore.rules", "utf8"),
    },
  });
});

beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await firestore.collection("rides").doc("ride-1").set({
      riderId: "rider-1",
      assignedDriverId: "driver-1",
      status: "accepted",
    });
  });
});

after(async () => {
  await environment.cleanup();
});

test("riders cannot read rides without App Check", async () => {
  await assertFails(
    environment.authenticatedContext("rider-1").firestore()
      .collection("rides")
      .doc("ride-1")
      .get(),
  );
});

test("riders cannot read another rider's ride without App Check", async () => {
  await assertFails(
    environment.authenticatedContext("rider-2").firestore()
      .collection("rides")
      .doc("ride-1")
      .get(),
  );
});

test("clients cannot create or update rides without App Check", async () => {
  const firestore = environment.authenticatedContext("rider-1").firestore();
  await assertFails(
    firestore.collection("rides").doc("ride-2").set({
      riderId: "rider-1",
      status: "requested",
    }),
  );
  await assertFails(
    firestore.collection("rides").doc("ride-1").update({
      status: "cancelled",
    }),
  );
});

test("users cannot update profiles without App Check", async () => {
  const firestore = environment.authenticatedContext("rider-1").firestore();
  await assertFails(
    firestore.collection("users").doc("rider-1").set({
      name: "Amina",
      phone: "+254700000000",
      nationalId: "12345678",
      saccoName: "Test Sacco",
      saccoRegistrationNumber: "SACCO-1",
      updatedAt: "2026-12-10T00:00:00Z",
    }),
  );
  await assertFails(
    environment.authenticatedContext("rider-2").firestore()
      .collection("users")
      .doc("rider-1")
      .update({ name: "Not allowed" }),
  );
});

test("clients cannot create or update driver records without App Check", async () => {
  const firestore = environment.authenticatedContext("driver-1").firestore();
  await assertFails(
    firestore.collection("drivers").doc("driver-1").set({
      available: true,
      location: { latitude: -1.28, longitude: 36.82 },
      updatedAt: "2026-12-10T00:00:00Z",
    }),
  );
});
