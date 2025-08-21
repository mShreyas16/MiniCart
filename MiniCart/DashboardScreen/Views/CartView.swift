//
//  CartView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var authService: AuthenticationService
    @StateObject private var cartService = CartService()
    @State private var showingCheckout = false
    @State private var refreshTrigger = false // Force view refresh
    @State private var showingEmptyCart = false
    
    var body: some View {
        NavigationView {
            VStack {
                if cartService.cartItems.isEmpty {
                    emptyCartView
                } else {
                    cartContentView
                }
            }
            .navigationTitle("Shopping Cart")
            .onAppear {
                if let user = authService.currentUser {
                    cartService.loadCart(for: user)
                }
            }
            .onChange(of: cartService.cartItems.count) { _ in
                // Force view refresh when cart items change
                print("DEBUG: CartView detected cart items count change")
            }
        }
    }
    
     var emptyCartView: some View {
        VStack(spacing: 24) {
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            Text("Your cart is empty")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Add some products to get started")
                .foregroundColor(.secondary)
            
            Button("Browse Products") {
                // This will be handled by the tab bar
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private var cartContentView: some View {
        VStack {
            // Cart items list
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(Array(cartService.cartItems.enumerated()), id: \.element.id) { index, cartItem in
                        CartItemRow(
                            cartItem: cartItem,
                            cartService: cartService
                        )
                        .id("\(cartItem.id)-\(cartService.cartUpdateId)-\(refreshTrigger)") // Unique ID for each row
                    }
                }
                .onReceive(cartService.$cartItems) { _ in
                    // Force view refresh when cart items change
                    print("DEBUG: CartView received cart items update, count: \(cartService.cartItems.count)")
                    refreshTrigger.toggle() // Force view refresh
                }
                .padding()
            }
            
            // Cart summary and checkout
            VStack(spacing: 16) {
                Divider()
                
                // Summary
                VStack(spacing: 12) {
                    HStack {
                        Text("Total Items:")
                            .fontWeight(.medium)
                        Spacer()
                        Text("\(cartService.totalItems)")
                            .fontWeight(.semibold)
                    }
                    
                    HStack {
                        Text("Total Price:")
                            .font(.headline)
                            .fontWeight(.bold)
                        Spacer()
                        Text("₹\(String(format: "%.2f", cartService.totalPrice))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal)
                
                // Checkout button
                Button(action: {
                    showingCheckout = true
                }) {
                    HStack {
                        Image(systemName: "creditcard")
                        Text("Proceed to Checkout")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingCheckout) {
            if let user = authService.currentUser {
                CheckoutView(cartService: cartService, user: user)
            }
        }
    }
}

struct CartItemRow: View {
    let cartItem: CartItem
    let cartService: CartService
    
    @State private var currentQuantity: Int32
    
    init(cartItem: CartItem, cartService: CartService) {
        self.cartItem = cartItem
        self.cartService = cartService
        self._currentQuantity = State(initialValue: cartItem.quantity)
    }
    
    var body: some View {
        // Safety check - if item no longer exists, don't render
        if !cartService.cartItems.contains(where: { $0.id == cartItem.id }) {
            EmptyView()
        } else {
            HStack(spacing: 16) {
                // Product image
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray6))
                        .frame(width: 60, height: 60)
                    
                    Image(cartItem.product.imageName)
                        .resizable()
                        .frame(width: 50, height: 40)
                        .scaledToFill()
                        .font(.system(size: 24))
                        .foregroundColor(.secondary)
                }
                
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(cartItem.product.name)
                        .font(.headline)
                        .lineLimit(2)
                    
                    Text("₹\(String(format: "%.2f", cartItem.product.price))")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        Button(action: {
                            let newQuantity = currentQuantity - 1
                            currentQuantity = newQuantity
                            cartService.updateQuantity(for: cartItem, quantity: newQuantity)
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        .disabled(currentQuantity <= 1)
                        
                        Text("\(currentQuantity)")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .frame(minWidth: 30)
                        
                        Button(action: {
                            let newQuantity = currentQuantity + 1
                            currentQuantity = newQuantity
                            cartService.updateQuantity(for: cartItem, quantity: newQuantity)
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    
                    
                    Button(action: {
                        print("DEBUG: Remove button pressed for item: \(cartItem.product.name)")
                        cartService.removeFromCart(cartItem)
                    }) {
                        Text("Remove")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(radius: 1)
            .onReceive(cartService.$cartItems) { _ in
                if let updatedItem = cartService.cartItems.first(where: { $0.id == cartItem.id }) {
                    currentQuantity = updatedItem.quantity
                }
            }
        }
    }
}

#Preview {
    CartView()
        .environmentObject(AuthenticationService())
}
