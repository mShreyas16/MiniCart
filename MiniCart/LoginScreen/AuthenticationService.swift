//
//  AuthenticationService.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import Foundation
import Combine

extension Notification.Name {
    static let userDidSignIn = Notification.Name("userDidSignIn")
}

class AuthenticationService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let coreDataManager = CoreDataManager.shared
    
    init() {
        print("DEBUG: AuthenticationService init called")
        // Don't check authentication status immediately - let the coordinator control this
    }
    
    func checkAuthenticationStatus() {
        print("DEBUG: AuthenticationService checkAuthenticationStatus called")
        
        // Only update if the state actually needs to change
        if let user = coreDataManager.getCurrentUser() {
            print("DEBUG: AuthenticationService found logged in user: \(user.email)")
            
            // Only update if the state is different
            if self.currentUser?.id != user.id || !self.isAuthenticated {
                self.currentUser = user
                self.isAuthenticated = true
                print("DEBUG: AuthenticationService updated state - user: \(user.email), authenticated: true")
            } else {
                print("DEBUG: AuthenticationService state already correct, no update needed")
            }
        } else {
            print("DEBUG: AuthenticationService no logged in user found")
            
            // Only update if the state is different
            if self.currentUser != nil || self.isAuthenticated {
                self.currentUser = nil
                self.isAuthenticated = false
                print("DEBUG: AuthenticationService updated state - user: nil, authenticated: false")
            } else {
                print("DEBUG: AuthenticationService state already correct, no update needed")
            }
        }
    }
    
    func signUp(email: String, password: String, name: String) {
        isLoading = true
        errorMessage = nil
        
        // Check if user already exists
        if let existingUser = coreDataManager.fetchUser(by: email) {
            errorMessage = "User with this email already exists"
            isLoading = false
            return
        }
        
        // Create new user
        let user = coreDataManager.createUser(email: email, password: password, name: name)
        user.isLoggedIn = true
        coreDataManager.saveContext()
        
        self.currentUser = user
        self.isAuthenticated = true
        self.isLoading = false
    }
    
    func signIn(email: String, password: String) {
        isLoading = true
        errorMessage = nil
        
        guard let user = coreDataManager.fetchUser(by: email) else {
            errorMessage = "User not found"
            isLoading = false
            return
        }
        
        guard user.password == password else {
            errorMessage = "Invalid password"
            isLoading = false
            return
        }
        
        // Logout all users first
        coreDataManager.logoutAllUsers()
        
        // Login current user
        user.isLoggedIn = true
        coreDataManager.saveContext()
        
        print("DEBUG: User signed in successfully - \(user.email)")
        print("DEBUG: Setting isAuthenticated to true")
        
        self.currentUser = user
        self.isLoading = false
        
        // Force the published property to trigger
        DispatchQueue.main.async {
            self.isAuthenticated = true
            print("DEBUG: Authentication state updated on main queue - isAuthenticated: \(self.isAuthenticated)")
            print("DEBUG: Current user set to: \(self.currentUser?.email ?? "nil")")
            
            // Add a small delay to ensure state is properly set
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                print("DEBUG: Posting userDidSignIn notification")
                NotificationCenter.default.post(name: .userDidSignIn, object: self)
            }
        }
    }
    
    func signOut() {
        guard let user = currentUser else { return }
        
        user.isLoggedIn = false
        coreDataManager.saveContext()
        
        self.currentUser = nil
        self.isAuthenticated = false
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func initializeAuthenticationStatus() {
        print("DEBUG: AuthenticationService initializeAuthenticationStatus called")
        checkAuthenticationStatus()
    }
}
