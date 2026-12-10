export interface FareInput {
  distanceKm: number;
  durationMinutes: number;
}

export interface FareEstimate {
  distanceKm: number;
  durationMinutes: number;
  fareKes: number;
}

export function calculateFare(input: FareInput): FareEstimate {
  if (!Number.isFinite(input.distanceKm) || input.distanceKm < 0) {
    throw new Error("distanceKm must be a non-negative number");
  }
  if (!Number.isInteger(input.durationMinutes) || input.durationMinutes < 0) {
    throw new Error("durationMinutes must be a non-negative integer");
  }

  const fareKes =
    180 +
    Math.round(input.distanceKm * 55) +
    input.durationMinutes * 3;

  return {
    distanceKm: input.distanceKm,
    durationMinutes: input.durationMinutes,
    fareKes,
  };
}
