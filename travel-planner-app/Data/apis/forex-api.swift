//
//  forex-api .swift
//  travel-nomads-app
//
//  Created by Natalia Kiriachek on 10/04/2026.
//

import Foundation


struct Forex: Codable {
    let disclaimer: String?
    let license: String?
    let timestamp: Int
    let base: String
    let rates: [String: Double]
}

@MainActor
class ForexAPIService {
    private let baseURL = "https://openexchangerates.org/api/latest.json"
    private let apiKey = Secrets.forexAppID
    
    func fetchForexAPI(currency: String) async throws -> Forex {
        guard var urlComponents = URLComponents(string: baseURL) else {
            throw NetworkError.invalidURL
        }
        
        urlComponents.queryItems = [
            URLQueryItem(name: "app_id", value: apiKey)
        ]
        
        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 404 {
                throw NetworkError.currencyNotFound
            } else {
                throw NetworkError.invalidResponse
            }
        }
        
        do {
            return try JSONDecoder().decode(Forex.self, from: data)
        } catch {
            throw NetworkError.decodingError
        }
    }
}
enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case invalidData
    case decodingError
    case currencyNotFound
}
