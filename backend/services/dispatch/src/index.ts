export interface Location {
  latitude: number;
  longitude: number;
}

export interface AvailableDriver {
  id: string;
  location: Location;
}

export function chooseNearestDriver(
  origin: Location,
  drivers: AvailableDriver[],
): AvailableDriver | undefined {
  return [...drivers].sort(
    (left, right) =>
      distanceKm(origin, left.location) - distanceKm(origin, right.location),
  )[0];
}

export function distanceKm(from: Location, to: Location): number {
  const earthRadiusKm = 6371;
  const latitudeDelta = degreesToRadians(to.latitude - from.latitude);
  const longitudeDelta = degreesToRadians(to.longitude - from.longitude);
  const fromLatitude = degreesToRadians(from.latitude);
  const toLatitude = degreesToRadians(to.latitude);

  const haversine =
    Math.sin(latitudeDelta / 2) ** 2 +
    Math.cos(fromLatitude) *
      Math.cos(toLatitude) *
      Math.sin(longitudeDelta / 2) ** 2;

  return earthRadiusKm * 2 * Math.atan2(Math.sqrt(haversine), Math.sqrt(1 - haversine));
}

function degreesToRadians(degrees: number): number {
  return (degrees * Math.PI) / 180;
}
