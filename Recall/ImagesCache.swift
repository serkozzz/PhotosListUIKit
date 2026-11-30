//
//  ImagesCache.swift
//  PhotosListUIKit
//
//  Created by Sergey Kozlov on 30.11.2026.
//

import UIKit


class ImagesCache {
    private let picturesCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 100
        cache.totalCostLimit = 100 * 1024 * 1024 * 10 // примерно 1000 МБ
        return cache
    }()
    
    func get(for key: String) -> UIImage? {
        picturesCache.object(forKey: key as NSString)
    }
    
    func add(_ image: UIImage, for key: String) {
        let cost = image.cgImage.map {
            $0.bytesPerRow * $0.height
        } ?? 0

        picturesCache.setObject(
            image,
            forKey: key as NSString,
            cost: cost
        )
    }
}
