import { initializeApp } from "firebase-admin/app";
import { acceptRide } from "./ride/acceptRide.js";
import { cancelRide } from "./ride/cancelRide.js";
import { requestRide } from "./ride/requestRide.js";
import { updateRideStatus } from "./ride/updateRideStatus.js";
import { dispatchRequestedRide } from "./dispatch/dispatchRequestedRide.js";

initializeApp();

export {
  acceptRide,
  cancelRide,
  dispatchRequestedRide,
  requestRide,
  updateRideStatus,
};
