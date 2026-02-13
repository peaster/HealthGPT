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
                    serverUrl: Self.litellmServerURL,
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
    
    
    /// LiteLLM proxy server URL — change this to your VPS address.
    // swiftlint:disable:next force_unwrapping
    static let litellmServerURL = URL(string: "https://your-litellm-server.example.com:4000/v1")!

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
