//
//  ImageRequestsPool.swift
//  PhotosListUIKit
//
//  Created by Sergey Kozlov on 01.12.2026.
//
import UIKit


extension PicturesService {
    
    // Not thread-safe. PicturesService must access it only from serialQueue.
    class ImageRequestsPool {
        
        private var activeRequests: [PictureID: ImageRequest] = [:]
        private var jobIndex: [JobID: PictureID] = [:]
        
        
        func add(pictureID: PictureID, task: URLSessionTask?, jobID: JobID, completion: @escaping Completion) {
            let requestToAdd = ImageRequest(pictureID: pictureID, task: task, completions: [jobID: completion])
            activeRequests[pictureID] = requestToAdd
            jobIndex[jobID] = pictureID
        }
        
        func addCompletion(pictureID: String, jobID: JobID, completion: @escaping Completion) {
            guard let request = activeRequests[pictureID] else { return }
            request.completions[jobID] = completion
            jobIndex[jobID] = pictureID
        }
        
        func remove(pictureID: String) {
            guard let requestToRemove = activeRequests[pictureID] else { return }
            activeRequests[pictureID] = nil
            for jobID in requestToRemove.completions.keys {
                jobIndex[jobID] = nil
            }
        }
        
        func removeCompletion(jobID: JobID) {
            guard let imageRequest = requestBy(jobID: jobID) else { return }
            imageRequest.completions.removeValue(forKey: jobID)
            jobIndex[jobID] = nil
            
            if imageRequest.completions.isEmpty {
                imageRequest.task?.cancel()
                remove(pictureID: imageRequest.pictureID)
            }
        }
        
        func requestBy(jobID: JobID) -> ImageRequest? {
            guard let picID = jobIndex[jobID] else { return nil }
            return activeRequests[picID]
        }
        
        func requestBy(pictureID: String) -> ImageRequest? {
            activeRequests[pictureID]
        }
    }
}
