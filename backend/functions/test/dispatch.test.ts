import assert from "node:assert/strict";
import test from "node:test";
import { chooseNearestDriver } from "@nduthi/dispatch-service";

test("selects the nearest available driver", () => {
  const driver = chooseNearestDriver(
    { latitude: -1.2864, longitude: 36.8233 },
    [
      {
        id: "far",
        location: { latitude: -1.1, longitude: 36.9 },
      },
      {
        id: "near",
        location: { latitude: -1.285, longitude: 36.822 },
      },
    ],
  );

  assert.equal(driver?.id, "near");
});
