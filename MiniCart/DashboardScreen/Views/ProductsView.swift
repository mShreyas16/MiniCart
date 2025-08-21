//
//  ProductsView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct ProductsView: View {
    @EnvironmentObject var authService: AuthenticationService
    @StateObject private var cartService = CartService()
    @State private var products: [Product] = []
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    
    private let categories = ["All", "Electronics", "Accessories"]
    
    var body: some View {
        NavigationView {
            VStack {
                // Search and filter
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search products...", text: $searchText)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(categories, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    Text(category)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedCategory == category ? Color.blue : Color(.systemGray5))
                                        .foregroundColor(selectedCategory == category ? .white : .primary)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.horizontal)
                
                
                
                
                // Products grid
                if let user = authService.currentUser {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(filteredProducts, id: \.id) { product in
                                ProductCard(product: product, cartService: cartService, user: user)
                            }
                        }
                        .padding()
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        Text("Please log in to view products")
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                    .padding()
                }
            }
            .navigationTitle("Products")
            .onAppear {
                loadProducts()
                if let user = authService.currentUser {
                    cartService.loadCart(for: user)
                }
            }
        }
    }
    
    private var filteredProducts: [Product] {
        var filtered = products
        
        if selectedCategory != "All" {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        return filtered
    }
    
    private func loadProducts() {
        products = CoreDataManager.shared.fetchProducts()
        if products.isEmpty {
            CoreDataManager.shared.loadSampleProducts()
            products = CoreDataManager.shared.fetchProducts()
        }
    }
}

struct ProductCard: View {
    let product: Product
    let cartService: CartService
    let user: User
    
    @State private var showingDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Product image
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(height: 120)
                
                Image(product.imageName)
                    .resizable()
                    .frame(width: 70, height: 60)
                    .scaledToFill()
                    .font(.system(size: 40))
                    .foregroundColor(.secondary)
            }
            
            // Product info
            VStack(alignment: .leading, spacing: 8) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                
                Text("₹\(String(format: "%.2f", product.price))")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                HStack {
                    Button("Add to Cart") {
                        cartService.addToCart(product: product, quantity: 1, user: user)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    
                    Spacer()
                    
                    Button("Details") {
                        showingDetail = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 2)
        .sheet(isPresented: $showingDetail) {
            ProductDetailView(product: product, cartService: cartService, user: user)
        }
    }
}

#Preview {
    ProductsView()
        .environmentObject(AuthenticationService())
}
