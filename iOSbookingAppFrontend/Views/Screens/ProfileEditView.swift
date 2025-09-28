//
//  ProfileEditView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-13.
//

import SwiftUI

struct ProfileEditView: View {

    @State private var name = KeychainHelper.shared.getUserName() ?? ""
    @State private var email = KeychainHelper.shared.getUserEmail() ?? ""
    @State private var currentPassword = ""
    @State private var newPassword = ""

    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Profile Information")
                            .font(.headline)
                            .foregroundColor(.white)

                        CustomInputField(
                            icon: "person.fill",
                            placeholder: "Full Name",
                            text: $name
                        )

                        CustomInputField(
                            icon: "envelope.fill",
                            placeholder: "Email",
                            text: $email
                        )
                    }

                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Change Password")
                            .font(.headline)
                            .foregroundColor(.white)

                        CustomSecureField(
                            icon: "lock.fill",
                            placeholder: "Current Password",
                            text: $currentPassword
                        )

                        CustomSecureField(
                            icon: "key.fill",
                            placeholder: "New Password",
                            text: $newPassword
                        )
                    }

                   
                    Button(action: {
                        KeychainHelper.shared.saveUserName(name)
                        KeychainHelper.shared.saveUserEmail(email)
                        dismiss()
                    }) {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(14)
                    }
                    .padding(.top, 10)

                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct CustomInputField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)

            TextField(placeholder, text: $text)
                .foregroundColor(.white)
                .tint(.green) // cursor color
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding()
        .background(Color(.darkGray).opacity(0.3))
        .cornerRadius(14)
    }
}


struct CustomSecureField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.yellow)

            SecureField(placeholder, text: $text)
                .foregroundColor(.white)
                .tint(.green)
        }
        .padding()
        .background(Color(.darkGray).opacity(0.3))
        .cornerRadius(14)
    }
}

#Preview {
    ProfileEditView()
}
