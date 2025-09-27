//
//  SwiftUIView.swift
//  GreenSmoothies
//
//  Created by Ian Shimabukuro on 9/26/25.
//

import SwiftUI

struct SwiftUIView: View {
    @State var query: String = ""
    @State var searchResult: [Food] = []
    @State var selectedFood: CompleteFood?
    @StateObject var databaseManager = DatabaseManager()

    var body: some View {
        VStack {
            TextField("Search", text: $query)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(searchResult) { item in
                        Button{
                            Task{
                               let result = try await databaseManager.queryItemDetails(fdcID: item.fdcId)
                                selectedFood = result
                            }
                        }label:{
                            HStack{
                                Text(item.description)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text("\(item.fdcId)")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .sheet(item: $selectedFood){item in
            ScrollView{
                VStack{
                    ForEach(item.foodNutrients){nutrient in
                        HStack{
                            Text(nutrient.name)
                            Text(String(nutrient.amount!))
                            Text(nutrient.unitName)
                        }
                        
                    }
                }
            }
            
        }
        // Re-runs whenever `query` changes, cancelling any in-flight task automatically.
        .task(id: query) {
            await search(for: query)
        }
    }

    @MainActor
    private func search(for query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        // Avoid hitting the API for empty queries.
        guard !trimmed.isEmpty else {
            searchResult = []
            return
        }

        do {
            let searchItem = try await databaseManager.fetchQueryList(query: trimmed)
            searchResult = searchItem.foods
        } catch {
            // Optionally clear results on error to reflect the failure state.
            searchResult = []
            print("Fetch failed: \(error)")
        }
    }
}

#Preview {
    SwiftUIView()
}
