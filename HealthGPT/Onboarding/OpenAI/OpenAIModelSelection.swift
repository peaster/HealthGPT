//
// This source file is part of the Stanford HealthGPT project
//
// SPDX-FileCopyrightText: 2023 Stanford University & Project Contributors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import Security
import SpeziOnboarding
import SpeziViews
import SwiftUI


struct OpenAIModelSelection: View {
    @Environment(ManagedNavigationStack.Path.self) private var onboardingNavigationPath
    @AppStorage(StorageKeys.openAIModel) private var openAIModel = StorageKeys.Defaults.openAIModel
    @AppStorage(StorageKeys.useCustomOpenAIEndpoint) private var useCustomEndpoint = StorageKeys.Defaults.useCustomOpenAIEndpoint
    @AppStorage(StorageKeys.customOpenAIEndpoint) private var customEndpoint = StorageKeys.Defaults.customOpenAIEndpoint

    @State private var models: [String] = []
    @State private var isLoading = true
    @State private var fetchFailed = false
    @State private var manualModelId = ""

    private var baseURL: String {
        useCustomEndpoint ? customEndpoint : StorageKeys.Defaults.customOpenAIEndpoint
    }

    var body: some View {
        OnboardingView(
            content: {
                VStack {
                    OnboardingTitleView(
                        title: "Select Model",
                        subtitle: "Choose the AI model to use for health data analysis."
                    )
                    if isLoading {
                        Spacer()
                        ProgressView("Fetching models...")
                        Spacer()
                    } else if fetchFailed {
                        manualEntryView
                    } else {
                        modelListView
                    }
                }
            },
            footer: {
                OnboardingActionsView("OPEN_AI_MODEL_SAVE_ACTION") {
                    if fetchFailed && !manualModelId.isEmpty {
                        openAIModel = manualModelId
                    }
                    onboardingNavigationPath.nextStep()
                }
            }
        )
        .task {
            await loadModels()
        }
    }

    private var modelListView: some View {
        List(models, id: \.self) { model in
            Button {
                openAIModel = model
            } label: {
                HStack {
                    Text(model)
                    Spacer()
                    if model == openAIModel {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.accent)
                            .accessibilityLabel(Text("Selected"))
                    }
                }
            }
            .foregroundStyle(.primary)
        }
        .listStyle(.insetGrouped)
    }

    private var manualEntryView: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("Could not fetch models from the API. Enter a model ID manually.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            TextField("Model ID (e.g. gpt-4o)", text: $manualModelId)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.horizontal)
            Spacer()
        }
        .onAppear {
            manualModelId = openAIModel
        }
    }

    private func loadModels() async {
        guard let apiKey = readAPIKeyFromKeychain() else {
            fetchFailed = true
            isLoading = false
            return
        }

        do {
            let fetched = try await OpenAIModelService.fetchModels(baseURL: baseURL, apiKey: apiKey)
            models = fetched
            if !fetched.contains(openAIModel), let first = fetched.first {
                openAIModel = first
            }
        } catch {
            fetchFailed = true
        }

        isLoading = false
    }

    private func readAPIKeyFromKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "openai.com",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let password = String(data: data, encoding: .utf8) else {
            return nil
        }

        return password
    }
}
