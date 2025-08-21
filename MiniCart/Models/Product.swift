import Foundation
import CoreData

@objc(Product)
public class Product: NSManagedObject {
    
}

extension Product {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Product> {
        return NSFetchRequest<Product>(entityName: "Product")
    }
    
    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var price: Double
    @NSManaged public var productDescription: String
    @NSManaged public var imageName: String
    @NSManaged public var category: String
    @NSManaged public var isAvailable: Bool
    @NSManaged public var cartItems: NSSet?
    @NSManaged public var orderItems: NSSet?
}

extension Product {
    @objc(addCartItemsObject:)
    @NSManaged public func addToCartItems(_ value: CartItem)
    
    @objc(removeCartItemsObject:)
    @NSManaged public func removeFromCartItems(_ value: CartItem)
    
    @objc(addCartItems:)
    @NSManaged public func addToCartItems(_ values: NSSet)
    
    @objc(removeCartItems:)
    @NSManaged public func removeFromCartItems(_ values: NSSet)
}

extension Product {
    @objc(addOrderItemsObject:)
    @NSManaged public func addToOrderItems(_ value: OrderItem)
    
    @objc(removeOrderItemsObject:)
    @NSManaged public func removeFromOrderItems(_ value: OrderItem)
    
    @objc(addOrderItems:)
    @NSManaged public func addToOrderItems(_ values: NSSet)
    
    @objc(removeOrderItems:)
    @NSManaged public func removeFromOrderItems(_ values: NSSet)
}
