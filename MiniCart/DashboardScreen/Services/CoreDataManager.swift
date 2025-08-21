//
//  CoreDataManager.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//


import Foundation
import CoreData
import UIKit


class CoreDataManager {
    static let shared = CoreDataManager()
    
    private init() {}
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MiniCart")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data store failed to load: \(error)")
            }
        }
        return container
    }()
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
    
    // MARK: Product Operations
    func createProduct(id: String, name: String, price: Double, description: String, imageName: String, category: String) -> Product {
        let product = Product(context: context)
        product.id = id
        product.name = name
        product.price = price
        product.productDescription = description
        product.imageName = imageName
        product.category = category
        product.isAvailable = true
        saveContext()
        return product
    }
    
    func fetchProducts() -> [Product] {
        let request: NSFetchRequest<Product> = Product.fetchRequest()
        request.predicate = NSPredicate(format: "isAvailable == true")
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching products: \(error)")
            return []
        }
    }
    
    func fetchProduct(by id: String) -> Product? {
        let request: NSFetchRequest<Product> = Product.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Error fetching product: \(error)")
            return nil
        }
    }
    
    // MARK: User Operations
    func createUser(email: String, password: String, name: String) -> User {
        let user = User(context: context)
        user.id = UUID().uuidString
        user.email = email
        user.password = password
        user.name = name
        user.isLoggedIn = false
        saveContext()
        return user
    }
    
    func fetchUser(by email: String) -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", email)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Error fetching user: \(error)")
            return nil
        }
    }
    
    func getCurrentUser() -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isLoggedIn == true")
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Error fetching current user: \(error)")
            return nil
        }
    }
    
    func logoutAllUsers() {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isLoggedIn == true")
        
        do {
            let users = try context.fetch(request)
            users.forEach { $0.isLoggedIn = false }
            saveContext()
        } catch {
            print("Error logging out users: \(error)")
        }
    }
    
    // MARK: Cart Operations
    func addToCart(product: Product, quantity: Int32, user: User) -> CartItem? {
        let existingItem = getCartItem(for: product, user: user)
        
        if let existingItem = existingItem { //existing item in the cart? check?
            existingItem.quantity += quantity
            saveContext()
            return existingItem
        } else {
            let cartItem = CartItem(context: context)
            cartItem.id = UUID().uuidString
            cartItem.quantity = quantity
            cartItem.product = product
            cartItem.user = user
            saveContext()
            return cartItem
        }
    }
    
    func getCartItem(for product: Product, user: User) -> CartItem? {
        let request: NSFetchRequest<CartItem> = CartItem.fetchRequest()
        request.predicate = NSPredicate(format: "product == %@ AND user == %@", product, user)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Error fetching cart item: \(error)")
            return nil
        }
    }
    
    func getCartItems(for user: User) -> [CartItem] {
        let request: NSFetchRequest<CartItem> = CartItem.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@", user)
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching cart items: \(error)")
            return []
        }
    }
    
    func updateCartItemQuantity(_ cartItem: CartItem, quantity: Int32) {
        print("DEBUG: CoreDataManager updating cart item quantity from \(cartItem.quantity) to \(quantity)")
        
        if quantity <= 0 {
            print("DEBUG: CoreDataManager deleting cart item due to quantity <= 0")
            context.delete(cartItem)
        } else {
            print("DEBUG: CoreDataManager setting cart item quantity to \(quantity)")
            cartItem.quantity = quantity
        }
        
        saveContext()
        print("DEBUG: CoreDataManager cart item update completed")
    }
    
    func removeFromCart(_ cartItem: CartItem) {
        print("DEBUG: CoreDataManager removeFromCart called for item: \(cartItem.product.name)")
        context.delete(cartItem)
        saveContext()
        print("DEBUG: CoreDataManager removeFromCart completed")
    }
    
    func clearCart(for user: User) {
        let cartItems = getCartItems(for: user)
        cartItems.forEach { context.delete($0) }
        saveContext()
    }
    
    // MARK: - Order Operations
    func createOrder(from cartItems: [CartItem], user: User) -> Order {
        let order = Order(context: context)
        order.id = UUID().uuidString
        order.orderDate = Date()
        order.status = "Confirmed"
        order.user = user
        
        var totalAmount: Double = 0
        
        for cartItem in cartItems {
            let orderItem = OrderItem(context: context)
            orderItem.id = UUID().uuidString
            orderItem.quantity = cartItem.quantity
            orderItem.product = cartItem.product
            orderItem.order = order
            totalAmount += cartItem.totalPrice
        }
        
        order.totalAmount = totalAmount
        saveContext()
        return order
    }
    
    func getOrders(for user: User) -> [Order] {
        let request: NSFetchRequest<Order> = Order.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@", user)
        request.sortDescriptors = [NSSortDescriptor(key: "orderDate", ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching orders: \(error)")
            return []
        }
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    //SAMPLE DATA BELOW
    //=========================================================================
    
    
    
    // MARK: - Sample Data
    func loadSampleProducts() {
        let products = [
            ("1", "iPhone 15 Pro", 999.99, "Latest iPhone with advanced camera system", "iphone15pro", "Electronics"),
            ("2", "MacBook Air M2", 1199.99, "Powerful laptop with M2 chip", "macbook_air", "Electronics"),
            ("3", "AirPods Pro", 249.99, "Wireless earbuds with noise cancellation", "airpods_pro", "Electronics"),
            ("4", "iPad Air", 599.99, "Versatile tablet for work and creativity", "ipad_air", "Electronics"),
            ("5", "Apple Watch Series 9", 399.99, "Smartwatch with health monitoring", "apple_watch", "Electronics"),
            ("6", "HomePod mini", 99.99, "Smart speaker with Siri", "homepod_mini", "Electronics"),
            ("7", "Magic Keyboard", 99.99, "Wireless keyboard with Touch ID", "magic_keyboard", "Accessories"),
            ("8", "Apple Pencil", 129.99, "Precision stylus for iPad", "apple_pencil", "Accessories")
        ]
        
        for (id, name, price, description, imageName, category) in products {
            if fetchProduct(by: id) == nil {
                _ = createProduct(id: id, name: name, price: price, description: description, imageName: imageName, category: category)
            }
        }
    }
}
