//
//  CheckoutView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct CheckoutView: View {
    let cartService: CartService
    let user: User
    
    @Environment(\.dismiss) private var dismiss
    @State private var showingOrderConfirmation = false
    @State private var order: Order?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Order summary header
                    VStack(spacing: 16) {
                        Image(systemName: "creditcard.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Order Summary")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Review your order before confirming")
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Cart items summary
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Items in Cart")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        ForEach(cartService.cartItems, id: \.id) { cartItem in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(cartItem.product.name)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    Text("Qty: \(cartItem.quantity)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("₹\(String(format: "%.2f", cartItem.totalPrice))")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            .padding(.vertical, 8)
                            
                            if cartItem.id != cartService.cartItems.last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Total calculation
                    VStack(spacing: 12) {
                        HStack {
                            Text("Subtotal:")
                                .fontWeight(.medium)
                            Spacer()
                            Text("₹\(String(format: "%.2f", cartService.totalPrice))")
                                .fontWeight(.semibold)
                        }
                        
                        HStack {
                            Text("Tax (8.5%):")
                                .fontWeight(.medium)
                            Spacer()
                            Text("₹\(String(format: "%.2f", cartService.totalPrice * 0.085))")
                                .fontWeight(.semibold)
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("Total:")
                                .font(.headline)
                                .fontWeight(.bold)
                            Spacer()
                            Text("₹\(String(format: "%.2f", cartService.totalPrice * 1.085))")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(radius: 1)
                    
                    // Shipping information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Shipping Information")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Name: \(user.name)")
                                .font(.subheadline)
                            Text("Email: \(user.email)")
                                .font(.subheadline)
                            Text("Address: kanjurMarg, Mumbai")
                                .font(.subheadline)
                            Text("Shipping Method: Standard (3-5 business days)")
                                .font(.subheadline)
                        }
                        .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Confirm order button
                    Button(action: {
                        confirmOrder()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle")
                            Text("Confirm Order")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .padding()
            }
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingOrderConfirmation) {
                OrderConfirmationView(order: order!, dismiss: dismiss)
            }
        }
    }
    
    private func confirmOrder() {
        order = cartService.checkout(user: user)
        showingOrderConfirmation = true
    }
}

struct OrderConfirmationView: View {
    let order: Order
    let dismiss: DismissAction
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Success icon
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.green)
                
                // Order confirmation
                VStack(spacing: 16) {
                    Text("Order Confirmed!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Thank you for your purchase")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                
                // Order details
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Order ID:")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(order.id.prefix(8))
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.systemGray6))
                                .cornerRadius(6)
                        }
                        
                        HStack {
                            Text("Order Date:")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(order.orderDate, style: .date)
                        }
                        
                        HStack {
                            Text("Total Amount:")
                                .fontWeight(.semibold)
                            Spacer()
                            Text("₹\(String(format: "%.2f", order.totalAmount * 1.085))")
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        
                        HStack {
                            Text("Status:")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(order.status)
                                .foregroundColor(.green)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                Spacer()
                
                // Done button
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
            .navigationTitle("Order Confirmation")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
        }
    }
}

#Preview {
    let context = CoreDataManager.shared.context
    let user = User(context: context)
    user.name = "shreyas Mandhare"
    user.email = "shreyas@gmail.com"
    
    return CheckoutView(
        cartService: CartService(),
        user: user
    )
}
