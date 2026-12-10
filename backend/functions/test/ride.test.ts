import assert from "node:assert/strict";
import test from "node:test";
import { validateRideRequest } from "@nduthi/ride-service";

test("accepts a valid ride request", () => {
  const input = {
    origin: {
      latitude: -1.2676,
      longitude: 36.8064,
      address: "Westlands",
    },
    destination: {
      latitude: -1.2864,
      longitude: 36.8233,
      address: "CBD",
    },
  };

  assert.deepEqual(validateRideRequest(input), input);
});

test("rejects invalid coordinates", () => {
  assert.throws(
    () =>
      validateRideRequest({
        origin: {
          latitude: 91,
          longitude: 36,
          address: "Invalid",
        },
        destination: {
          latitude: -1.2864,
          longitude: 36.8233,
          address: "CBD",
        },
      }),
    /origin is invalid/,
  );
});
