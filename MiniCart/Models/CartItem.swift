
import Foundation
import CoreData

@objc(CartItem)
public class CartItem: NSManagedObject {
    
}

extension CartItem {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CartItem> {
        return NSFetchRequest<CartItem>(entityName: "CartItem")
    }
    
    @NSManaged public var id: String
    @NSManaged public var quantity: Int32
    @NSManaged public var product: Product
    @NSManaged public var user: User?
}

extension CartItem {
    var totalPrice: Double {
        return Double(quantity) * product.price
    }
}
