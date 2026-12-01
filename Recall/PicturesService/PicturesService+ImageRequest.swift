//
//  ImageRequest 2.swift
//  PhotosListUIKit
//
//  Created by Sergey Kozlov on 01.12.2026.
//
import UIKit

extension PicturesService {
    class ImageRequest {
        var pictureID: String
        var task: URLSessionTask?
        var completions: [JobID: Completion]
        
        init(pictureID: String, task: URLSessionTask? = nil, completions: [JobID : Completion]) {
            self.pictureID = pictureID
            self.task = task
            self.completions = completions
        }
    }
}
