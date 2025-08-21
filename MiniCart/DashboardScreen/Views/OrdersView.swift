//
//  OrdersView.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var orders: [Order] = []
    
    var body: some View {
        NavigationView {
            VStack {
                if orders.isEmpty {
                    emptyOrdersView
                } else {
                    ordersListView
                }
            }
            .navigationTitle("Order History")
            .onAppear {
                loadOrders()
            }
        }
    }
    
    private var emptyOrdersView: some View {
        VStack(spacing: 24) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            Text("No orders yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Your order history will appear here")
                .foregroundColor(.secondary)
            
            Button("Browse Products") {
                // This will be handled by the tab bar
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private var ordersListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(orders, id: \.id) { order in
                    OrderRow(order: order)
                }
            }
            .padding()
        }
    }
    
    private func loadOrders() {
        if let user = authService.currentUser {
            orders = CoreDataManager.shared.getOrders(for: user)
        }
    }
}

struct OrderRow: View {
    let order: Order
    @State private var showingOrderDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Order header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Order #\(order.id.prefix(8))")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(order.orderDate, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("₹\(String(format: "%.2f", order.totalAmount * 1.085))")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text(order.status)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.2))
                        .foregroundColor(statusColor)
                        .cornerRadius(8)
                }
            }
            
            // Order items preview
            if let orderItems = order.orderItems?.allObjects as? [OrderItem], !orderItems.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Items:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    ForEach(Array(orderItems.prefix(3)), id: \.id) { orderItem in
                        HStack {
                            Text("• \(orderItem.product.name)")
                                .font(.caption)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Text("Qty: \(orderItem.quantity)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if orderItems.count > 3 {
                        Text("+ \(orderItems.count - 3) more items")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            
            // View details button
            Button(action: {
                showingOrderDetail = true
            }) {
                Text("View Details")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 1)
        .sheet(isPresented: $showingOrderDetail) {
            OrderDetailView(order: order)
        }
    }
    
    private var statusColor: Color {
        switch order.status.lowercased() {
        case "confirmed":
            return .green
        case "shipped":
            return .blue
        case "delivered":
            return .green
        case "cancelled":
            return .red
        default:
            return .secondary
        }
    }
}

struct OrderDetailView: View {
    let order: Order
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Order header
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Order Details")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Order #\(order.id.prefix(8))")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Order information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Order Information")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Order Date:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text(order.orderDate, style: .date)
                            }
                            
                            HStack {
                                Text("Status:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text(order.status)
                                    .foregroundColor(.green)
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("Total Amount:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("₹\(String(format: "%.2f", order.totalAmount * 1.085))")
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Order items
                    if let orderItems = order.orderItems?.allObjects as? [OrderItem], !orderItems.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Order Items")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            ForEach(orderItems, id: \.id) { orderItem in
                                HStack(spacing: 16) {
                                    // Product image
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color(.systemGray6))
                                            .frame(width: 50, height: 50)
                                        
                                        Image(systemName: "photo")
                                            .font(.system(size: 20))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    // Product info
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(orderItem.product.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        
                                        Text("Qty: \(orderItem.quantity)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text("₹\(String(format: "%.2f", orderItem.totalPrice))")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                }
                                .padding(.vertical, 8)
                                
                                if orderItem.id != orderItems.last?.id {
                                    Divider()
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 1)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Order Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    OrdersView()
        .environmentObject(AuthenticationService())
}
