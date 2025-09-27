//
//  SearchItem.swift
//  GreenSmoothies
//
//  Created by Ian Shimabukuro on 9/26/25.
//
import Foundation
import SwiftData

/*
{
  "foodSearchCriteria": { ... },
  "totalHits": 1034,
  "currentPage": 0,
  "totalPages": 0,
  "foods": [
    {
      "fdcId": 45001529,
      "dataType": "Branded",
      "description": "BROCCOLI",
      "foodCode": "string",
      "foodNutrients": [ ... ],
      "publicationDate": "4/1/2019",
      "scientificName": "string",
      "brandOwner": "Supervalu, Inc.",
      "gtinUpc": "041303020937",
      "ingredients": "string",
      "ndbNumber": 0,
      "additionalDescriptions": "Coon; sharp cheese; Tillamook; Hoop; Pioneer; New York; Wisconsin; Longhorn",
      "allHighlightFields": "string",
      "score": 0
    }
  ]
}
*/

// Top-level response that contains the foods array
struct SearchItem: Decodable {
    let foods: [Food]
}

// Individual food item from the foods array
struct Food: Decodable, Identifiable {
    let fdcId: Int
    let description: String
    
    // Convenience to use Food in SwiftUI Lists, etc.
    var id: Int { fdcId }
}

/*
 Details endpoint example (note the nested "nutrient" object):
 {
   "fdcId": 534358,
   "description": "NUT 'N BERRY MIX",
   "foodNutrients": [
     {
       "amount": 0.53,
       "nutrient": {
         "id": 303,
         "number": "303",
         "name": "Iron, Fe",
         "unitName": "mg"
       }
     }
   ]
 }
 */
struct CompleteFood: Decodable, Identifiable {
    let fdcId: Int
    let foodNutrients: [FoodNutrient]
    var id: Int { fdcId }
}

// A flexible nutrient model that supports both shapes:
// - Search results sometimes have top-level fields: number/name/unitName/amount
// - Details endpoint nests those under "nutrient": { number/name/unitName } + top-level amount
struct FoodNutrient: Decodable, Identifiable {
    // Commonly needed fields
    let number: String
    let name: String
    let amount: Double?
    let unitName: String
    // Optional nutrient ID if present in nested form
    let nutrientId: Int?
    
    // Provide a reasonably unique ID for SwiftUI use
    var id: String { "\(number)_\(name)" }
    
    private enum CodingKeys: String, CodingKey {
        case number, name, amount, unitName, nutrient
    }
    private enum NutrientKeys: String, CodingKey {
        case id, number, name, unitName
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Try the "search" style first: top-level fields
        if let topNumberString = try? container.decode(String.self, forKey: .number) {
            self.number = topNumberString
            self.name = (try? container.decode(String.self, forKey: .name)) ?? ""
            self.unitName = (try? container.decode(String.self, forKey: .unitName)) ?? ""
            self.amount = try? container.decodeIfPresent(Double.self, forKey: .amount)
            self.nutrientId = nil
            return
        } else if let topNumberInt = try? container.decode(Int.self, forKey: .number) {
            self.number = String(topNumberInt)
            self.name = (try? container.decode(String.self, forKey: .name)) ?? ""
            self.unitName = (try? container.decode(String.self, forKey: .unitName)) ?? ""
            self.amount = try? container.decodeIfPresent(Double.self, forKey: .amount)
            self.nutrientId = nil
            return
        }
        
        // Fallback to the "details" style: nested under "nutrient"
        let nested = try container.nestedContainer(keyedBy: NutrientKeys.self, forKey: .nutrient)
        self.nutrientId = try? nested.decodeIfPresent(Int.self, forKey: .id)
        if let numString = try? nested.decode(String.self, forKey: .number) {
            self.number = numString
        } else if let numInt = try? nested.decode(Int.self, forKey: .number) {
            self.number = String(numInt)
        } else {
            // If "number" is truly absent, set a safe fallback
            self.number = ""
        }
        self.name = (try? nested.decode(String.self, forKey: .name)) ?? ""
        self.unitName = (try? nested.decode(String.self, forKey: .unitName)) ?? ""
        self.amount = try? container.decodeIfPresent(Double.self, forKey: .amount)
    }
}
