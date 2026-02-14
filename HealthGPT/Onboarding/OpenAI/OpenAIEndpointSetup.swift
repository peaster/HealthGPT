//
// This source file is part of the Stanford HealthGPT project
//
// SPDX-FileCopyrightText: 2025 Stanford University & Project Contributors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import SpeziOnboarding
import SpeziViews
import SwiftUI


struct OpenAIEndpointSetup: View {
    @Environment(ManagedNavigationStack.Path.self) private var onboardingNavigationPath
    @AppStorage(StorageKeys.useCustomOpenAIEndpoint) private var useCustomEndpoint = StorageKeys.Defaults.useCustomOpenAIEndpoint
    @AppStorage(StorageKeys.customOpenAIEndpoint) private var customEndpoint = StorageKeys.Defaults.customOpenAIEndpoint

    var body: some View {
        OnboardingView(
            content: {
                VStack(spacing: 16) {
                    OnboardingTitleView(
                        title: "API Endpoint",
                        subtitle: "Configure the OpenAI-compatible API endpoint to use."
                    )
                    Spacer()
                    endpointForm
                    Spacer()
                }
            },
            footer: {
                OnboardingActionsView("Continue") {
                    onboardingNavigationPath.append(customView: OpenAIAPIKey())
                }
            }
        )
    }

    private var endpointForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Use Custom Endpoint", isOn: $useCustomEndpoint)

            if useCustomEndpoint {
                VStack(alignment: .leading, spacing: 4) {
                    Text("API Endpoint URL")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("https://api.openai.com/v1", text: $customEndpoint)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                }

                Text("Enter the base URL for any OpenAI-compatible API (e.g., LiteLLM, Ollama, Azure OpenAI).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
    }
}


#if DEBUG
#Preview {
    OpenAIEndpointSetup()
}
#endif
