//
//  GrantivaView.swift
//  Landmarks
//
//  Demonstrates GrantivaSDK integration: attestation, feature flags, and identity.
//

import SwiftUI
import Grantiva

struct GrantivaView: View {
    let grantiva: Grantiva

    @State private var attestationResult: AttestationResult?
    @State private var flags: [String: FlagValue] = [:]
    @State private var isAttesting = false
    @State private var isFetchingFlags = false
    @State private var error: String?
    @State private var identityInput = ""

    var body: some View {
        List {
            attestationSection
            deviceIntelligenceSection
            identitySection
            flagsSection
        }
        .navigationTitle("Grantiva SDK")
        .refreshable {
            await refresh()
        }
    }

    // MARK: - Attestation

    @ViewBuilder
    private var attestationSection: some View {
        Section {
            if let result = attestationResult {
                LabeledContent("Status") {
                    Label(result.isValid ? "Valid" : "Invalid",
                          systemImage: result.isValid ? "checkmark.seal.fill" : "xmark.seal.fill")
                    .foregroundStyle(result.isValid ? .green : .red)
                }

                LabeledContent("Token") {
                    Text(String(result.token.prefix(24)) + "...")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                LabeledContent("Expires") {
                    Text(result.expiresAt, style: .relative)
                }
            } else if isAttesting {
                HStack {
                    ProgressView()
                    Text("Attesting device...")
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Not attested")
                    .foregroundStyle(.secondary)
            }

            if let error {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.caption)
            }
        } header: {
            Text("Attestation")
        } footer: {
            HStack {
                Button("Validate") {
                    Task { await attest() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isAttesting)
                .accessibilityIdentifier("grantiva-button-validate")

                Button("Refresh") {
                    Task { await refreshToken() }
                }
                .buttonStyle(.bordered)
                .disabled(isAttesting)
                .accessibilityIdentifier("grantiva-button-refresh")

                Button("Clear", role: .destructive) {
                    grantiva.clearStoredData()
                    attestationResult = nil
                    error = nil
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("grantiva-button-clear")
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Device Intelligence

    @ViewBuilder
    private var deviceIntelligenceSection: some View {
        if let intel = attestationResult?.deviceIntelligence {
            Section("Device Intelligence") {
                LabeledContent("Risk Score") {
                    Text("\(intel.riskScore)")
                        .foregroundStyle(riskColor(intel.riskScore))
                        .fontWeight(.semibold)
                }

                LabeledContent("Risk Level") {
                    Text(riskLevel(intel.riskScore))
                        .foregroundStyle(riskColor(intel.riskScore))
                }

                LabeledContent("Integrity") {
                    Text(intel.deviceIntegrity)
                        .font(.caption.monospaced())
                }

                LabeledContent("Jailbreak") {
                    Label(intel.jailbreakDetected ? "Detected" : "Clean",
                          systemImage: intel.jailbreakDetected ? "exclamationmark.shield.fill" : "checkmark.shield.fill")
                    .foregroundStyle(intel.jailbreakDetected ? .red : .green)
                }

                LabeledContent("Device ID") {
                    Text(String(intel.deviceId.prefix(16)) + "...")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                LabeledContent("Attestation Count") {
                    Text("\(intel.attestationCount)")
                }
            }
        }
    }

    // MARK: - Identity

    private var identitySection: some View {
        Section {
            if let userId = grantiva.currentUserId {
                LabeledContent("User ID") {
                    Text(userId)
                        .font(.caption.monospaced())
                }
                Button("Clear Identity") {
                    Task { await grantiva.clearIdentity() }
                }
                .accessibilityIdentifier("grantiva-button-clear-identity")
            } else {
                HStack {
                    TextField("User ID", text: $identityInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("grantiva-textfield-user-id")

                    Button("Identify") {
                        guard !identityInput.isEmpty else { return }
                        Task {
                            await grantiva.identify(identityInput)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(identityInput.isEmpty)
                    .accessibilityIdentifier("grantiva-button-identify")
                }
            }
        } header: {
            Text("Identity")
        } footer: {
            Text("Associates a user with SDK requests for scoped feedback and flag targeting.")
        }
    }

    // MARK: - Feature Flags

    @ViewBuilder
    private var flagsSection: some View {
        Section {
            if isFetchingFlags {
                HStack {
                    ProgressView()
                    Text("Fetching flags...")
                        .foregroundStyle(.secondary)
                }
            } else if flags.isEmpty {
                Text("No flags configured")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(flags.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                    LabeledContent(key) {
                        flagValueView(value)
                    }
                }
            }
        } header: {
            Text("Feature Flags")
        } footer: {
            Button("Fetch Flags") {
                Task { await fetchFlags() }
            }
            .buttonStyle(.bordered)
            .disabled(isFetchingFlags)
            .accessibilityIdentifier("grantiva-button-fetch-flags")
            .padding(.top, 4)
        }
    }

    @ViewBuilder
    private func flagValueView(_ value: FlagValue) -> some View {
        switch value.valueType {
        case .boolean:
            if let b = value.boolValue {
                Image(systemName: b ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(b ? .green : .red)
            }
        default:
            Text(value.stringValue)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Actions

    private func attest() async {
        isAttesting = true
        error = nil
        do {
            attestationResult = try await grantiva.validateAttestation()
        } catch {
            self.error = error.localizedDescription
        }
        isAttesting = false
    }

    private func refreshToken() async {
        isAttesting = true
        error = nil
        do {
            attestationResult = try await grantiva.refreshToken()
        } catch {
            self.error = error.localizedDescription
        }
        isAttesting = false
    }

    private func fetchFlags() async {
        isFetchingFlags = true
        do {
            flags = try await grantiva.flags.getFlags()
        } catch {
            self.error = error.localizedDescription
        }
        isFetchingFlags = false
    }

    private func refresh() async {
        await attest()
        await fetchFlags()
    }

    // MARK: - Helpers

    private func riskColor(_ score: Int) -> Color {
        switch score {
        case 0...20: .green
        case 21...50: .yellow
        case 51...75: .orange
        default: .red
        }
    }

    private func riskLevel(_ score: Int) -> String {
        switch score {
        case 0...20: "Low (Trusted)"
        case 21...50: "Medium"
        case 51...75: "High"
        default: "Critical"
        }
    }
}
