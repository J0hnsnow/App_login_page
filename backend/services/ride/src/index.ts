export interface RideLocationInput {
  latitude: number;
  longitude: number;
  address: string;
}

export interface RideRequestInput {
  origin: RideLocationInput;
  destination: RideLocationInput;
}

export function validateRideRequest(input: unknown): RideRequestInput {
  if (!input || typeof input !== "object") {
    throw new Error("Ride request is required");
  }

  const request = input as Partial<RideRequestInput>;
  validateLocation(request.origin, "origin");
  validateLocation(request.destination, "destination");
  return {
    origin: request.origin!,
    destination: request.destination!,
  };
}

function validateLocation(
  location: RideLocationInput | undefined,
  field: "origin" | "destination",
): asserts location is RideLocationInput {
  if (
    !location ||
    !Number.isFinite(location.latitude) ||
    !Number.isFinite(location.longitude) ||
    location.latitude < -90 ||
    location.latitude > 90 ||
    location.longitude < -180 ||
    location.longitude > 180 ||
    typeof location.address !== "string" ||
    location.address.trim().length === 0
  ) {
    throw new Error(`${field} is invalid`);
  }
}
