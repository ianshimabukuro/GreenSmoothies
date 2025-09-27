//
//  DatabaseManager.swift
//  GreenSmoothies
//
//  Created by Ian Shimabukuro on 9/26/25.
//

import Combine
import Foundation


final class DatabaseManager : ObservableObject {
    
    func fetchQueryList(query: String) async throws -> SearchItem {
        var components = URLComponents(string: "https://api.nal.usda.gov/fdc/v1/foods/search")
        components?.queryItems = [
            URLQueryItem(name:"api_key",value: "vrh1uorb8hqTzQqzjhXbgaF1hqp07i8ITNOBFAZK"),
            URLQueryItem(name:"query",value:query)
        ]
        guard let url = components?.url else{
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(SearchItem.self, from: data)
        } catch {
            // Re-throw the underlying decoding/network error instead of trying to construct `Error`
            throw error
        }
    }
    
    func queryItemDetails(fdcID: Int) async throws -> CompleteFood{
        var components = URLComponents(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcID)")
        components?.queryItems = [
            URLQueryItem(name:"api_key",value: "vrh1uorb8hqTzQqzjhXbgaF1hqp07i8ITNOBFAZK"),
        ]
        guard let url = components?.url else{
            throw URLError(.badURL)
        }
        
        let (data,response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else{
            throw URLError(.badServerResponse)
        }
        
        do{
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(CompleteFood.self, from: data)
        }
        catch{
            throw error
        }
    }
    
}
