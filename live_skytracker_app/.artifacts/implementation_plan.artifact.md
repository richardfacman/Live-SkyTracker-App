# Implementation Plan - Production-Ready Refinement & AI Resilience

This plan transforms "Live SkyTracker" into a professional-grade open-source project. It prioritizes resilience against AI quota limits (429 errors), eliminates the "white screen of death" at startup, and adopts industry-standard engineering practices for interview readiness.

## User Review Required

> [!IMPORTANT]
> **Gemini API Usage**: We are adding `google_generative_ai`. You will need to add `GEMINI_API_KEY` to your `.env` file.
> **Offline Fallback**: If Gemini hits a 429 error, the app will gracefully switch to the local rule-based engine (`prediction_service.dart`).
> **Clean Architecture**: We will enforce strict separation between the AI service (infrastructure) and the Prediction logic (domain).

## Proposed Changes

### 1. Resilience & Stability (The "Fix")
- **[NEW] [gemini_service.dart](file:///C:/Live-SkyTracker-App/live_skytracker_app/lib/ai/gemini_service.dart)**:
    - Implements **Exponential Backoff** (2s, 4s, 8s, 16s, 32s).
    - Maximum 5 retries for `RESOURCE_EXHAUSTED` (429) errors.
    - Graceful fallback to `OfflineMode` when all retries fail.
- **[NEW] [loading_screen.dart](file:///C:/Live-SkyTracker-App/live_skytracker_app/lib/presentation/screens/loading_screen.dart)**:
    - Replaces the blank white screen with a branded loading experience.
    - Shows initialization stages: "Waking up AI...", "Syncing Radar...", etc.
- **[MODIFY] [main.dart](file:///C:/Live-SkyTracker-App/live_skytracker_app/lib/main.dart)**:
    - Decouples UI mounting from heavy async initialization.
    - Implements a global error boundary to catch and display initialization failures.

### 2. Architectural Refinement (The "Staff Reviewer" Pass)
- **[REFACTOR] [prediction_service.dart](file:///C:/Live-SkyTracker-App/live_skytracker_app/lib/ai/prediction_service.dart)**:
    - Adopts the **Strategy Pattern** to swap between `OnlineGemini` and `OfflineRules` strategies based on availability.
- **[MODIFY] [dependency_injection.dart](file:///C:/Live-SkyTracker-App/live_skytracker_app/lib/core/di/dependency_injection.dart)**:
    - Registers the new `GeminiService`.
- **[DOCUMENT] All Public APIs**: Add triple-slash `///` Dart documentation for every public class and method to demonstrate senior-level standards.

### 3. Open-Source & Interview Readiness
- **[NEW] [README.md](file:///C:/Live-SkyTracker-App/live_skytracker_app/README.md)**:
    - Professional badges (Flutter, License, Build).
    - **Architecture Diagram** (Mermaid).
    - Detailed Installation & Contribution guides.
- **[NEW] [LICENSE](file:///C:/Live-SkyTracker-App/live_skytracker_app/LICENSE)**: MIT License.
- **[TEST] Improved Coverage**:
    - Add mock-based tests for the retry logic and fallback mechanisms.

## Engineering Justification
- **SOLID (Dependency Inversion)**: By injecting `GeminiService` into `PredictionService`, we make the AI layer swappable and testable.
- **DRY (Don't Repeat Yourself)**: Centralizing the retry logic prevents 429-handling boilerplate from leaking into multiple files.
- **Availability over Consistency**: Switching to offline AI ensures the app remains functional for the user even when cloud quotas are hit.

## Verification Plan

### Automated Tests
- Run `flutter test` to verify the new retry sequences using `mockito`.
- Run `flutter analyze` to ensure zero warnings.

### Manual Verification
- Verify the `LoadingScreen` appears immediately upon app launch.
- Spoof a 429 error in the `GeminiService` to verify the "Using offline AI mode" notification.
- Check that the app runs smoothly on Web (Edge) without crashing.
