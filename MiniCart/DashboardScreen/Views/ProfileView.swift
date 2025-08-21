//
//  ProfileView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var showingLogoutAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Profile header
                    VStack(spacing: 20) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.blue)
                        
                        VStack(spacing: 8) {
                            Text(authService.currentUser?.name ?? "User")
                                .font(.title)
                                .fontWeight(.bold)
                            
                            Text(authService.currentUser?.email ?? "email@example.com")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.top)
                    
                    // Profile information
                    VStack(spacing: 20) {
                        ProfileSection(title: "Account Information") {
                            ProfileRow(title: "Full Name", value: authService.currentUser?.name ?? "N/A")
                            ProfileRow(title: "Email", value: authService.currentUser?.email ?? "N/A")
                            ProfileRow(title: "Member Since", value: "Today")
                        }
                        
                        ProfileSection(title: "App Settings") {
                            ProfileRow(title: "Notifications", value: "Enabled")
                            ProfileRow(title: "Dark Mode", value: "System")
                            ProfileRow(title: "Language", value: "English")
                        }
                        
                        ProfileSection(title: "Support") {
                            Button(action: {
                                // Handle contact support
                            }) {
                                ProfileRow(title: "Contact Support", value: "Get Help", isButton: true)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: {
                                // Handle about
                            }) {
                                ProfileRow(title: "About App", value: "Version 1.0", isButton: true)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    // Logout button
                    Button(action: {
                        showingLogoutAlert = true
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign Out")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .padding()
            }
            .navigationTitle("Profile")
            .alert("Sign Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authService.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

struct ProfileSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 0) {
                content
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(radius: 1)
        }
    }
}

struct ProfileRow: View {
    let title: String
    let value: String
    let isButton: Bool
    
    init(title: String, value: String, isButton: Bool = false) {
        self.title = title
        self.value = value
        self.isButton = isButton
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(isButton ? .blue : .secondary)
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthenticationService())
}
