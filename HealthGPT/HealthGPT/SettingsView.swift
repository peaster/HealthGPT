//
// This source file is part of the Stanford HealthGPT project
//
// SPDX-FileCopyrightText: 2023 Stanford University & Project Contributors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import OSLog
import SpeziChat
import SpeziLLMOpenAI
import SpeziViews
import SwiftUI

struct SettingsView: View {
    @Environment(HealthDataInterpreter.self) private var healthDataInterpreter
    @Environment(\.dismiss) private var dismiss

    @AppStorage(StorageKeys.enableTextToSpeech) private var enableTextToSpeech = StorageKeys.Defaults.enableTextToSpeech
    @AppStorage(StorageKeys.llmSource) private var llmSource = StorageKeys.Defaults.llmSource
    @AppStorage(StorageKeys.useCustomOpenAIEndpoint) private var useCustomEndpoint = StorageKeys.Defaults.useCustomOpenAIEndpoint
    @AppStorage(StorageKeys.customOpenAIEndpoint) private var customEndpoint = StorageKeys.Defaults.customOpenAIEndpoint

    @State private var path = ManagedNavigationStack.Path()
    @State private var didComplete = false
    @Binding var modelSettingRefreshId: UUID

    
    var body: some View {
        ManagedNavigationStack(didComplete: self.$didComplete, path: self.path) {
            List {
                self.changeModelSettings
                if llmSource == .openai {
                    self.openAIEndpointSettings
                }
                self.chatSettings
                self.speechSettings
                self.disclaimer
            }
            .navigationTitle("SETTINGS_TITLE")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("SETTINGS_DONE") {
                        dismiss()
                    }
                }
            }
            .accessibilityIdentifier("settingsList")
        }
            .onChange(of: self.didComplete) { _, newValue in
                if newValue {
                    self.modelSettingRefreshId = UUID()      // fresh refresh main view
                    dismiss()
                }
            }
    }
    
    private var changeModelSettings: some View {
        Section("LLM Settings") {
            Button("Select Execution Type & Model") {
                self.path.append(customView: LLMSourceSelection())
            }
                .accessibilityIdentifier("changeModelButton")
        }
    }
    
    private var openAIEndpointSettings: some View {
        Section("OpenAI API Settings") {
            Toggle("Use Custom Endpoint", isOn: $useCustomEndpoint)
                .onChange(of: useCustomEndpoint) { _, _ in
                    // Note: App restart required for endpoint changes to take effect
                }
            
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
                
                // swiftlint:disable:next line_length
                Text("Enter the base URL for any OpenAI-compatible API (e.g., LocalAI, Ollama, Azure OpenAI). **Restart the app** for changes to take effect.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private var chatSettings: some View {
        Section("SETTINGS_CHAT") {
            Button("SETTINGS_CHAT_RESET") {
                Task {
                    await healthDataInterpreter.resetChat()
                    dismiss()
                }
            }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("resetButton")
        }
    }
    
    private var speechSettings: some View {
        Section("SETTINGS_SPEECH") {
            Toggle(isOn: $enableTextToSpeech) {
                Text("SETTINGS_SPEECH_TEXT_TO_SPEECH")
            }
        }
    }
    
    private var disclaimer: some View {
        Section("SETTINGS_DISCLAIMER_TITLE") {
            Text("SETTINGS_DISCLAIMER_TEXT")
        }
    }
}


#if DEBUG
#Preview {
    SettingsView(modelSettingRefreshId: .constant(UUID()))
}
#endif
