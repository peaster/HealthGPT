//
// This source file is part of the Stanford HealthGPT project
//
// SPDX-FileCopyrightText: 2023 Stanford University & Project Contributors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import HealthKit
import Spezi
import SpeziHealthKit
import SpeziKeychainStorage
import SpeziLLM
import SpeziLLMFog
import SpeziLLMLocal
import SpeziLLMOpenAI
import SpeziSpeechSynthesizer
import SwiftUI


class HealthGPTAppDelegate: SpeziAppDelegate {
    override var configuration: Configuration {
        Configuration(standard: HealthGPTStandard()) {
            if HKHealthStore.isHealthDataAvailable() {
                self.healthKit
            }
            LLMRunner {
                LLMOpenAIPlatform(configuration: .init(
                    serverUrl: Self.openAIServerURL,
                    authToken: .keychain(tag: .openAIKey, username: "edu.stanford.healthgpt")
                ))
                LLMFogPlatform(configuration: .init(host: "spezillmfog.local", connectionType: .http, authToken: .none))
                LLMLocalPlatform()
                LLMMockPlatform()
            }
            HealthDataInterpreter()
            HealthDataFetcher()
            KeychainStorage()
        }
    }
    
    
    /// OpenAI-compatible server URL — reads from user defaults or uses default OpenAI endpoint.
    nonisolated static var openAIServerURL: URL {
        let useCustom = UserDefaults.standard.bool(forKey: StorageKeys.useCustomOpenAIEndpoint)
        
        if useCustom,
           let customURLString = UserDefaults.standard.string(forKey: StorageKeys.customOpenAIEndpoint),
           let customURL = URL(string: customURLString) {
            return customURL
        }
        
        // Default to standard OpenAI endpoint
        // swiftlint:disable:next force_unwrapping
        return URL(string: "https://api.openai.com/v1")!
    }

    private var healthKit: HealthKit {
        HealthKit {
            RequestReadAccess(
                quantity:
                    [
                        .activeEnergyBurned,
                        .appleExerciseTime,
                        .bodyMass,
                        .heartRate,
                        .stepCount
                    ]
            )
            RequestReadAccess(category: [.sleepAnalysis])
        }
    }
}
