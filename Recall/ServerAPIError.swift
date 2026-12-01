//
//  ServerAPIError.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import Foundation

enum ServerAPIError : Error {
    case invalidURL
    case invalidBodyData
    case noInternet
    case timeout
    case networkError
    case unknown
    case cancellation
}


extension ServerAPIError {
    init(urlError: URLError) {
        switch urlError.code {
        case .notConnectedToInternet,
             .networkConnectionLost,
             .cannotFindHost,
             .cannotConnectToHost:
            self = .noInternet
        case .cancelled:
            self = .cancellation
        case .timedOut:
            self = .timeout
        default:
            self = .unknown
        }
    }
}


extension ServerAPIError {
    init(fromStatusCode statusCode: Int) {
        switch statusCode {
        case 401...404:
            self = .unknown
            
        case 500..<600:
            self = .unknown
            
        default:
            self = .unknown
        }
    }
}

