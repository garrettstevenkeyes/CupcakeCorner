//
//  Order.swift
//  CupcakeCorner
//
//  Created by Garrett Keyes on 12/6/25.
//

import Foundation

@Observable
class Order: Codable {
    static let userDefaultsKey = "OrderSavedState"
    
    private func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.userDefaultsKey)
        }
    }

    private static func loadSaved() -> Order? {
        guard let data = UserDefaults.standard.data(forKey: Self.userDefaultsKey) else { return nil }
        return try? JSONDecoder().decode(Order.self, from: data)
    }
    
    init() {
        if let saved = Self.loadSaved() {
            self.type = saved.type
            self.quantity = saved.quantity
            self.specialRequestEnabled = saved.specialRequestEnabled
            self.extraFrosting = saved.extraFrosting
            self.addSprinkles = saved.addSprinkles
            self.name = saved.name
            self.streetAddress = saved.streetAddress
            self.city = saved.city
            self.zip = saved.zip
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case _type = "type"
        case _quantity = "quantity"
        case _specialRequestEnabled = "specialRequestEnabled"
        case _extraFrosting = "extraFrosting"
        case _addSprinkles = "addSprinkles"
        case _name = "name"
        case _streetAddress = "streetAddress"
        case _city = "city"
        case _zip = "zip"
    }
    
    static let types = ["Vanilla", "Strawberry", "Chocolate", "Rainbow"]
    
    var type = 0 { didSet { save() } }
    var quantity = 3 { didSet { save() } }
    
    var specialRequestEnabled = false {
        didSet {
            if specialRequestEnabled == false {
                extraFrosting = false
                addSprinkles = false
            }
            save()
        }
    }
    var extraFrosting = false { didSet { save() } }
    var addSprinkles = false { didSet { save() } }
    
    var name = "" { didSet { save() } }
    var streetAddress = "" { didSet { save() } }
    var city = "" { didSet { save() } }
    var zip = "" { didSet { save() } }
    var hasValidAddress: Bool {
        let fields = [name, streetAddress, city, zip]
        return fields.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
    
    var cost: Decimal {
        // $2 per cake
        var cost = Decimal(quantity) * 2
        
        cost += Decimal(type) / 2
        
        // $1 per cake for extra frosting
        if extraFrosting {
            cost += Decimal(quantity)
        }
        
        // $0.50/cake for sprinkles
        if addSprinkles {
            cost += Decimal(quantity) / 2
        }
        
        return cost
    }
}

