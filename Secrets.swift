//
//  Secrets.swift
//  travel-planner-app
//
//  Created by Natalia Kiriachek on 30/11/2026.
//

import Foundation

enum Secrets {
    private static func value(for key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              !value.isEmpty else {
            fatalError("Missing \(key) in Info.plist. Check Secrets.xcconfig")
        }
        return value
    }

    static var weatherAPIKey: String { value(for: "WeatherAPIKey") }
    static var forexAppID: String { value(for: "ForexAppID") }
}

