//
//  PermissionManager.swift
//  PermissionKitDemo
//
//  Created by Itsuki on 2026/03/14.
//

import DeclaredAgeRange
import PermissionKit
import SwiftUI

@Observable
class PermissionManager {
    var response: [PermissionResponse<CommunicationTopic>] = []

    init() {
        Task {
            await watchForResponses()
        }
    }

    private func watchForResponses() async {
        let responses = AskCenter.shared.responses(for: CommunicationTopic.self)
        for await response in responses {
            print("Received a communication permission response: \(response)")
            self.response.append(response)
        }
    }

    func isMessagingPermitted(for email: String) async -> Bool {
        // or knownHandles to check which handles in a given set are known to the system
        // let knownHandles = await CommunicationLimits.current.knownHandles(in: [.init(value: email,kind: .emailAddress)])
        let isPermitted = await CommunicationLimits.current.isKnownHandle(
            .init(value: email, kind: .emailAddress)
        )
        return isPermitted
    }

    func askForMessagingPermission(to email: String) async throws {
        // Create a permission question
        let question = PermissionQuestion<CommunicationTopic>(
            handle: .init(value: email, kind: .emailAddress)
        )
        print(question.id)
        try await AskCenter.shared.ask(
            question,
            in: UIApplication.shared.rootViewController ?? UIViewController()
        )
    }
}

extension PermissionResponse<CommunicationTopic> {
    var email: String? {
        guard let personInfo = self.question.topic.personInformation.first
        else {
            return nil
        }
        return personInfo.handle.value
    }
}

extension UIApplication {
    var keyWindow: UIWindow? {
        // Get all connected scenes
        return UIApplication.shared.connectedScenes
            // Filter for foreground active scenes and cast to UIWindowScene
            .compactMap { $0 as? UIWindowScene }
            // Find the first scene that is active
            .filter { $0.activationState == .foregroundActive }
            .first?
            // Get the key window from that scene
            .keyWindow
    }

    var rootViewController: UIViewController? {
        return keyWindow?.rootViewController
    }
}
