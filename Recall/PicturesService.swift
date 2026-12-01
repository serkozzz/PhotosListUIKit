//
//  PicturesService.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit




class PicturesService {
    
    typealias JobID = UUID
    typealias Completion = (Result<UIImage, ServerAPIError>) -> Void
    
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
    
    class ImageRequestsPool {
        
        private var imageRequests: [ImageRequest] = []
        private var pictureIDToImageRequests: [String: ImageRequest] = [:]
        private var jobIDToImageRequest: [JobID: ImageRequest] = [:]
        
        
        func add(pictureID: String, task: URLSessionTask?, jobID: JobID, completion: @escaping Completion) {
            let requestToAdd = ImageRequest(pictureID: pictureID, task: task, completions: [jobID: completion])
            imageRequests.append(requestToAdd)
            pictureIDToImageRequests[pictureID] = requestToAdd
            jobIDToImageRequest[jobID] = requestToAdd
        }
        
        func addCompletion(pictureID: String, jobID: JobID, completion: @escaping Completion) {
            guard let req = pictureIDToImageRequests[pictureID] else { return }
            req.completions[jobID] = completion
            jobIDToImageRequest[jobID] = req
        }
        
        func remove(pictureID: String) {
            guard let requestToRemove = pictureIDToImageRequests[pictureID] else { return }
            
            imageRequests.removeAll(where: {$0.pictureID == pictureID})
            pictureIDToImageRequests[pictureID] = nil
            for jobID in requestToRemove.completions.keys {
                jobIDToImageRequest[jobID] = nil
            }
        }
        
        func removeCompletion(jobID: JobID) {
            guard let imageRequest = requestBy(jobID: jobID) else { return }
            imageRequest.completions.removeValue(forKey: jobID)
            jobIDToImageRequest[jobID] = nil
            
            if imageRequest.completions.isEmpty {
                imageRequest.task?.cancel()
                remove(pictureID: imageRequest.pictureID)
            }
        }
        
        func requestBy(jobID: JobID) -> ImageRequest? {
            jobIDToImageRequest[jobID]
        }
        
        func requestBy(pictureID: String) -> ImageRequest? {
            pictureIDToImageRequests[pictureID]
        }
    }

    private let imageRequestsPool = ImageRequestsPool()
    
    private let imagesCache = ImagesCache()
    
    private let serverAPI = ServerAPI()
    private let serialQueue = DispatchQueue(label: "pictures.images.state")
   

    
    func getImagesList(completion: @escaping (Result<[PictureDTO], ServerAPIError>) -> Void ) {
        let _ = serverAPI.sendJSONRequest(urlString: ServerAPI.endpoint, completion: completion)
    }

    
    func getImage(for pictureDTO: PictureDTO, completion: @escaping Completion) -> JobID? {
        let jobID = UUID()

        if let cachedImage = imagesCache.get(for: pictureDTO.id) {
            DispatchQueue.main.async {
                completion(.success(cachedImage))
            }
            return nil
        }
        
        serialQueue.async { [weak self] in
            guard let self else { return }
            
            if imageRequestsPool.requestBy(pictureID: pictureDTO.id) != nil {
                imageRequestsPool.addCompletion(pictureID: pictureDTO.id, jobID: jobID, completion: completion)
                return
            }
            
            imageRequestsPool.add(pictureID: pictureDTO.id, task: nil, jobID: jobID, completion: completion)

        
            let task = serverAPI.fetchImage(urlString: iconURL(for: pictureDTO)) { [weak self] result in
                guard let self else { return }
                
                serialQueue.async { [weak self] in
                    guard let self else { return }
                    defer {
                        imageRequestsPool.remove(pictureID: pictureDTO.id)
                    }
                    switch result {
                    case .success(let image):
                        imagesCache.add(image, for: pictureDTO.id)
                        guard let imageRequest = imageRequestsPool.requestBy(pictureID: pictureDTO.id) else { return }
                        imageRequest.completions.values.forEach { imgReqCompletion in
                            DispatchQueue.main.async {
                                imgReqCompletion(.success(image))
                            }
                        }
                    case .failure(let error):
                        guard let imageRequest = imageRequestsPool.requestBy(pictureID: pictureDTO.id) else { return }
                        imageRequest.completions.values.forEach { imgReqCompletion in
                            DispatchQueue.main.async {
                                imgReqCompletion(.failure(error))
                            }
                        }
                    }
                }
            }
            if let task {
                imageRequestsPool.requestBy(pictureID: pictureDTO.id)?.task = task
            }
        }
        return jobID
    }
    
    func iconURL(for picture: PictureDTO) -> String! {
        guard var url = URL(string: picture.download_url) else { return nil }
        url.deleteLastPathComponent()
        url.deleteLastPathComponent()
        url.appendPathComponent("800")
        url.appendPathComponent("600")
        return url.absoluteString
    }
    
    func cancelImageLoading(for jobID: JobID) {
        serialQueue.async { [weak self] in
            guard let self else { return }
            imageRequestsPool.removeCompletion(jobID: jobID)

        }
    }
}
