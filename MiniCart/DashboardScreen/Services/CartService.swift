//
//  CartService.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//


import Foundation
import Combine

class CartService: ObservableObject {
    @Published var cartItems: [CartItem] = []
    @Published var totalItems: Int = 0
    @Published var totalPrice: Double = 0.0
    @Published var cartUpdateId = UUID() // Unique identifier
    
    private let coreDataManager = CoreDataManager.shared
    
    func loadCart(for user: User) {
        print("DEBUG: CartService loading cart for user: \(user.email)")
        cartItems = coreDataManager.getCartItems(for: user)
        print("DEBUG: CartService loaded \(cartItems.count) cart items")
        updateTotals()
        
        // Update the cart update ID to force UI refresh
        cartUpdateId = UUID()
        print("DEBUG: CartService cartUpdateId updated to: \(cartUpdateId)")
        
        print("DEBUG: CartService updated totals - items: \(totalItems), price: \(totalPrice)")
    }
    
    
    
    func addToCart(product: Product, quantity: Int32, user: User) {
        _ = coreDataManager.addToCart(product: product, quantity: quantity, user: user)
        loadCart(for: user)
    }
    
    
    
    
    
    func updateQuantity(for cartItem: CartItem, quantity: Int32) {
        // Store the user reference before updating the quantity
        guard let user = cartItem.user else { return }
        
        // Update the quantity in Core Data
        coreDataManager.updateCartItemQuantity(cartItem, quantity: quantity)
        
        // Reload the cart to reflect changes
        loadCart(for: user)
    }
    
    
    
    
    func removeFromCart(_ cartItem: CartItem) {
        print("DEBUG: CartService removeFromCart called for item: \(cartItem.product.name)")
        
        // Store user reference before removing
        guard let user = cartItem.user else {
            print("DEBUG: CartService removeFromCart failed - no user found")
            return
        }
        
        print("DEBUG: CartService removing item from Core Data")
        coreDataManager.removeFromCart(cartItem)
        
        // Immediately remove from local array for instant UI update
        if let index = cartItems.firstIndex(where: { $0.id == cartItem.id }) {
            cartItems.remove(at: index)
            print("DEBUG: CartService removed item from local array at index: \(index)")
            
            // Update totals immediately
            updateTotals()
            print("DEBUG: CartService updated totals immediately - items: \(totalItems), price: \(totalPrice)")
        }
        
        print("DEBUG: CartService reloading cart for user: \(user.email)")
        loadCart(for: user)
        
        // Force UI update by manually triggering objectWillChange
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        
        print("DEBUG: CartService removeFromCart completed")
    }
    
    
    
    
    func clearCart(for user: User) {
        coreDataManager.clearCart(for: user)
        loadCart(for: user)
    }
    
    
    
    
    private func updateTotals() {
        totalItems = cartItems.reduce(0) { $0 + Int($1.quantity) }
        totalPrice = cartItems.reduce(0.0) { $0 + $1.totalPrice }
    }
    
    
    
    
    func checkout(user: User) -> Order? {
        guard !cartItems.isEmpty else { return nil }
        
        let order = coreDataManager.createOrder(from: cartItems, user: user)
        clearCart(for: user)
        return order
    }
}
