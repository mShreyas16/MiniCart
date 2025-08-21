//
//  DashboardSwiftUI.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import Foundation
import SwiftUI


struct DashboardSwiftUI: View {
    @EnvironmentObject var viewModel : CartService
    @EnvironmentObject var authService : AuthenticationService
    
    var body: some View {
        NavigationView {
            
            VStack {
                
            TabView {
                ProductsView()
                    .environmentObject(authService)
                    .tabItem {
                        Image(systemName: "bag")
                        Text("Products")
                    }
                
                CartView()
                    .environmentObject(authService)
                    .tabItem {
                        Image(systemName: "cart")
                        Text("Cart")
                    }
                
                OrdersView()
                    .environmentObject(authService)
                    .tabItem {
                        Image(systemName: "list.bullet")
                        Text("Orders")
                    }
                
                ProfileView()
                    .environmentObject(authService)
                    .tabItem {
                        Image(systemName: "person")
                        Text("Profile")
                    }
            }
        }
            
        }
    }
}
