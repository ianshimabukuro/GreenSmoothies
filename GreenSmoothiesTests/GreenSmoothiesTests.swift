//
//  GreenSmoothiesTests.swift
//  GreenSmoothiesTests
//
//  Created by Ian Shimabukuro on 9/26/25.
//

import Testing
@testable import GreenSmoothies

struct GreenSmoothiesTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }
}

@Suite("dbManager integration")
struct DBManagerTests {

    @Test("fetchQueryList runs without throwing")
    func fetchKale() async throws {
        let manager = DatabaseManager()
        let results = try await manager.fetchQueryList(query: "Kale")
        // Currently your function returns an empty array; this at least verifies the call succeeds.
        let list = await results.foods
        for item in list{
            print(String(describing: item))
        }
        #expect(!results.foods.isEmpty)
        #expect(type(of:results.foods) == [Food].self)
    }
    @Test("Fetch details from an ID")
    func fetchKaleNutrients() async throws{
        let manager = DatabaseManager()
        let results = try await manager.queryItemDetails(fdcID: 1602525)
        
        let list = await results.foodNutrients
        
        for nutrient in list{
            print(String(describing: nutrient))
        }
    }
}
