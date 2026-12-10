import assert from "node:assert/strict";
import test from "node:test";
import { calculateFare } from "@nduthi/pricing-service";

test("calculates server-side fare", () => {
  assert.deepEqual(
    calculateFare({ distanceKm: 4.2, durationMinutes: 12 }),
    {
      distanceKm: 4.2,
      durationMinutes: 12,
      fareKes: 447,
    },
  );
});
