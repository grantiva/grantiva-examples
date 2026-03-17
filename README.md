# Grantiva SDK Example — Landmarks

This example app demonstrates how to integrate the [Grantiva SDK](https://github.com/grantiva/GrantivaSDK) into an iOS app using Apple's sample Landmarks project as a base.

## What this shows

- Initializing `Grantiva(teamId:)` with your Apple Developer Team ID
- Calling `grantiva.attest()` to verify the device and receive a signed JWT
- Displaying device intelligence data (risk score, attestation count, environment)
- Handling attestation errors gracefully with user-facing messages
- Using `grantiva.refreshToken()` to keep tokens fresh

## Setup

1. Clone this repo
2. Open `Landmarks.xcodeproj` in Xcode
3. Replace `YOUR_TEAM_ID` in `GrantivaApp.swift` with your Apple Developer Team ID
4. Build and run on a **physical device** (App Attest is not available in the simulator)

For simulator testing, set up the API key fallback as described in the [simulator setup guide](https://docs.grantiva.io/simulator-setup).

## VRT configuration

The `grantiva.yml` file configures Visual Regression Testing screens for this app. Run `grantiva ci run` after installing the [Grantiva CLI](https://docs.grantiva.io/quickstart-vrt) to capture and compare screenshots.

## Learn more

- [Grantiva SDK documentation](https://docs.grantiva.io/sdk/installation)
- [Attestation quickstart](https://docs.grantiva.io/quickstart)
- [Error handling](https://docs.grantiva.io/sdk/error-handling)
