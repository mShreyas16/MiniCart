import Foundation
import CoreData

@objc(Order)
public class Order: NSManagedObject {
    
}

extension Order {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Order> {
        return NSFetchRequest<Order>(entityName: "Order")
    }
    
    @NSManaged public var id: String
    @NSManaged public var orderDate: Date
    @NSManaged public var totalAmount: Double
    @NSManaged public var status: String
    @NSManaged public var user: User?
    @NSManaged public var orderItems: NSSet?
}

extension Order {
    @objc(addOrderItemsObject:)
    @NSManaged public func addToOrderItems(_ value: OrderItem)
    
    @objc(removeOrderItemsObject:)
    @NSManaged public func removeFromOrderItems(_ value: OrderItem)
    
    @objc(addOrderItems:)
    @NSManaged public func addToOrderItems(_ values: NSSet)
    
    @objc(removeOrderItems:)
    @NSManaged public func removeFromOrderItems(_ values: NSSet)
}
