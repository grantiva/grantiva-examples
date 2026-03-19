# Grantiva SDK Example — Landmarks

> **Internal development example.** This repo is not intended for public distribution. Credentials and Team IDs in the source code are placeholder values — do not use them in production.

This example app demonstrates how to integrate the [Grantiva SDK](https://github.com/grantiva/GrantivaSDK) into an iOS app using Apple's sample Landmarks project as a base.

## What this shows

- Initializing `Grantiva(teamId:)` with your Apple Developer Team ID
- Calling `grantiva.validateAttestation()` to verify the device and receive a signed JWT
- Displaying device intelligence data (risk score, attestation count, environment)
- Handling attestation errors gracefully with user-facing messages
- Using `grantiva.refreshToken()` to keep tokens fresh

## Setup

1. Clone this repo
2. Open `Landmarks.xcodeproj` in Xcode
3. Replace the placeholder `teamId` in `LandmarksApp.swift` with your Apple Developer Team ID
4. Replace the placeholder `apiKey` with a dev key from your Grantiva dashboard (used for simulator fallback only — real devices use App Attest, not API keys)
5. Build and run on a **physical device** (App Attest is not available in the simulator)

For simulator testing, set up the API key fallback as described in the [simulator setup guide](https://docs.grantiva.io/simulator-setup).

> **Note on placeholder values:** `LandmarksApp.swift` contains example values for `teamId` and `apiKey`. These are not real credentials — they are internal placeholders used for development and testing of this example. Replace them with your own values before running.

## VRT configuration

The `grantiva.yml` file configures Visual Regression Testing screens for this app. Run `grantiva ci run` after installing the [Grantiva CLI](https://docs.grantiva.io/quickstart-vrt) to capture and compare screenshots.

## Learn more

- [Grantiva SDK documentation](https://docs.grantiva.io/sdk/installation)
- [Attestation quickstart](https://docs.grantiva.io/quickstart)
- [Error handling](https://docs.grantiva.io/sdk/error-handling)
