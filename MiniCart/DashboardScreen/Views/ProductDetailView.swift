//
//  ProductDetailView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct ProductDetailView: View {
    let product: Product
    let cartService: CartService
    let user: User
    
    @Environment(\.dismiss) private var dismiss
    @State private var quantity: Int32 = 1
    @State private var showingAddedToCart = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Product image
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemGray6))
                            .frame(height: 300)
                        
                        Image(product.imageName)
                            .resizable()
                            .frame(width: 250)
                            .frame(height: 250)
                            .scaledToFill()
                            .font(.system(size: 80))
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 20) {
                        // Product name and price
                        VStack(alignment: .leading, spacing: 8) {
                            Text(product.name)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text("₹\(String(format: "%.2f", product.price))")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        
                        // Category
                        HStack {
                            Text("Category:")
                                .fontWeight(.semibold)
                            Text(product.category)
                                .foregroundColor(.secondary)
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text(product.productDescription)
                                .foregroundColor(.secondary)
                                .lineLimit(nil)
                        }
                        
                        // Quantity selector
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quantity")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            HStack {
                                Button(action: {
                                    if quantity > 1 {
                                        quantity -= 1
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.blue)
                                }
                                .disabled(quantity <= 1)
                                
                                Text("\(quantity)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .frame(minWidth: 50)
                                
                                Button(action: {
                                    quantity += 1
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        
                        // Add to cart button
                        Button(action: {
                            cartService.addToCart(product: product, quantity: quantity, user: user)
                            showingAddedToCart = true
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                showingAddedToCart = false
                            }
                        }) {
                            HStack {
                                Image(systemName: "cart.badge.plus")
                                Text("Add to Cart")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(!product.isAvailable)
                        
                        if !product.isAvailable {
                            Text("Product currently unavailable")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Product Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .overlay(
                // Added to cart notification
                Group {
                    if showingAddedToCart {
                        VStack {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Added to cart!")
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(radius: 4)
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .animation(.easeInOut(duration: 0.3), value: showingAddedToCart)
                        .zIndex(1)
                    }
                }
                , alignment: .top
            )
        }
    }
}

#Preview {
    let context = CoreDataManager.shared.context
    let product = Product(context: context)
    product.id = "1"
    product.name = "iPhone 15 Pro"
    product.price = 999.99
    product.productDescription = "Latest iPhone with advanced camera system"
    product.category = "Electronics"
    product.isAvailable = true
    
    return ProductDetailView(
        product: product,
        cartService: CartService(),
        user: User(context: context)
    )
}
