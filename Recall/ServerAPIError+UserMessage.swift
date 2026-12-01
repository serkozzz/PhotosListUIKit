//
//  ServerAPIError+UserMessage.swift
//  PhotosListUIKit
//
//  Created by Sergey Kozlov on 01.12.2026.
//

import Foundation

extension ServerAPIError {
    var userMessage: String {
        switch self {
        case .noInternet:
            return "Проверьте подключение к интернету."
        case .timeout:
            return "Сервер слишком долго не отвечает."
        case .invalidBodyData:
            return "Не удалось обработать ответ сервера."
        default:
            return "Произошла неизвестная ошибка."
        }
    }
}
