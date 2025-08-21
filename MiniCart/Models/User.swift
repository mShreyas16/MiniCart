import Foundation
import CoreData

@objc(User)
public class User: NSManagedObject {
    
}

extension User {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<User> {
        return NSFetchRequest<User>(entityName: "User")
    }
    
    @NSManaged public var id: String
    @NSManaged public var email: String
    @NSManaged public var password: String
    @NSManaged public var name: String
    @NSManaged public var isLoggedIn: Bool
    @NSManaged public var cartItems: NSSet?
    @NSManaged public var orders: NSSet?
}

extension User {
    @objc(addCartItemsObject:)
    @NSManaged public func addToCartItems(_ value: CartItem)
    
    @objc(removeCartItemsObject:)
    @NSManaged public func removeFromCartItems(_ value: CartItem)
    
    @objc(addCartItems:)
    @NSManaged public func addToCartItems(_ values: NSSet)
    
    @objc(removeCartItems:)
    @NSManaged public func removeFromCartItems(_ values: NSSet)
}

extension User {
    @objc(addOrdersObject:)
    @NSManaged public func addToOrders(_ value: Order)
    
    @objc(removeOrdersObject:)
    @NSManaged public func removeFromOrders(_ value: Order)
    
    @objc(addOrders:)
    @NSManaged public func addToOrders(_ values: NSSet)
    
    @objc(removeOrders:)
    @NSManaged public func removeFromOrders(_ values: NSSet)
}
