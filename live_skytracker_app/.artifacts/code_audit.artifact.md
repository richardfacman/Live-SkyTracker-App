# Phase 1: Code Audit Report - Live SkyTracker

## 1. Architectural Issues
- **Tight Coupling**: `FlightProvider` is responsible for state, business logic (path tracking), and data orchestration.
- **Service Responsibility**: `ApiService` handles proxy rotation, JSON parsing, and cache interaction directly.
- **Missing Domain Layer**: No abstract entities or repository interfaces, making unit testing and swapping data sources (e.g., to ADS-B) difficult.

## 2. Performance Bottlenecks
- **Main Thread JSON Parsing**: `json.decode` and model mapping for 200+ flights happen on the main thread, causing frames to drop.
- **Frequent Full Rebuilds**: `Consumer<FlightProvider>` at the top of the `MapScreen` build method causes the entire map (TileLayer, MarkerLayer) to rebuild even for minor search query changes.
- **Marker Rendering**: Thousands of `Marker` widgets are recreated every 40 seconds. No interpolation exists, resulting in "teleporting" aircraft.
- **Memory Leak Risk**: `_flightPaths` map tracks every flight's history. While limited to 30 points, it never purges old flights that have left the radar range.

## 3. Code Quality & Bugs
- **Brittle Parsing**: `Flight.fromRawList` uses hardcoded indices (e.g., `list[0]`, `list[5]`). Any API change will break the model.
- **Error Handling**: Proxy rotation is reactive but lacks health checking. A dead proxy remains in the rotation until a timeout occurs.
- **State Management**: `isLoading` is only set if `_flights` is empty. If the user has cached data, they get no visual feedback that a sync is in progress.

## 4. Proposed Fixes (Phase 2 & 3 Focus)
- **[Architecture]**: Introduce `FlightRepository` and separate `TrackingUseCase`.
- **[Performance]**: Implement `compute()` for background parsing.
- **[UI]**: Use `Selector` for granular rebuilds and `AnimationController` for smooth marker movement.
- **[Logic]**: Add TTL (Time-to-Live) for flight paths and implement a more robust API client with `Dio` interceptors for proxy management.

## 5. Security & Stability
- **API Keys**: OpenWeatherMap API key is hardcoded in the UI (currently placeholder).
- **Environment**: No configuration for different environments (Dev/Prod).
