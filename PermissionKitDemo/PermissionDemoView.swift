//
//  PermissionDemoView.swift
//  PermissionKitDemo
//
//  Created by Itsuki on 2026/03/16.
//

import DeclaredAgeRange
import PermissionKit
import SwiftUI

struct PermissionDemoView: View {
    @State private var manager = PermissionManager()
    @Environment(\.requestAgeRange) var requestAgeRange

    private let email: String = "itsuki@email.com"
    @State private var errorMessage: String? = nil
    @State private var approvalState: Bool? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Text("Can I message \n`\(email)`? ")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .lineSpacing(16)

                let message =
                    switch approvalState {
                    case true:
                        "Of course!"
                    case false:
                        "Nope!"
                    case .none:
                        "I don't know!"
                    }
                Text("►►► \(message)")
                    .font(.headline)

                Button(
                    action: {
                        Task {
                            do {
                                self.errorMessage = nil
                                // step 1: check if already approved
                                if await self.manager.isMessagingPermitted(
                                    for: email
                                ) {
                                    self.approvalState = true
                                    return
                                }
                                // step 2 : check if there is communication Limit with declare age range api
                                let response = try await requestAgeRange(
                                    ageGates: 18
                                )
                                guard case .sharing(let ageRange) = response
                                else {
                                    self.errorMessage =
                                        "Age range request denied."
                                    return
                                }

                                guard
                                    ageRange.activeParentalControls.contains(
                                        .communicationLimits
                                    )
                                else {
                                    self.approvalState = true
                                    return
                                }
                                // step 3 : ask for permission
                                try await manager.askForMessagingPermission(
                                    to: self.email
                                )
                            } catch (let error) {
                                print(error)
                                self.errorMessage = error.localizedDescription
                            }
                        }
                    },
                    label: {
                        Text("Ask for Messaging Permission")
                            .padding(.vertical, 8)
                    }
                )
                .buttonStyle(.borderedProminent)
                .buttonSizing(.flexible)

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

            }
            .onChange(
                of: self.manager.response.count,
                {
                    // note:
                    // not using the id of the response.question,
                    // because the parent may also revoke the permission to a specific contact later.
                    guard
                        let last = self.manager.response.last(where: {
                            $0.email == self.email
                        })
                    else {
                        return
                    }
                    self.approvalState = last.choice == .approve
                }
            )
            .padding(.all, 64)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .center
            )
            .background(.yellow.opacity(0.1))
            .navigationTitle("PermissionKit Demo")

        }
    }
}
