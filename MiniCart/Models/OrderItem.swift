import Foundation
import CoreData

@objc(OrderItem)
public class OrderItem: NSManagedObject {
    
}

extension OrderItem {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<OrderItem> {
        return NSFetchRequest<OrderItem>(entityName: "OrderItem")
    }
    
    @NSManaged public var id: String
    @NSManaged public var quantity: Int32
    @NSManaged public var product: Product
    @NSManaged public var order: Order
}

extension OrderItem {
    var totalPrice: Double {
        return Double(quantity) * product.price
    }
}
