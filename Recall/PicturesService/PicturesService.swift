//
//  PicturesService.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit


class PicturesService {
    
    typealias PictureID = String
    typealias JobID = UUID
    typealias Completion = (Result<UIImage, ServerAPIError>) -> Void
    
    private let imageRequestsPool = ImageRequestsPool()
    
    private let imagesCache = ImagesCache()
    
    private let serverAPI = ServerAPI()
    private let serialQueue = DispatchQueue(label: "pictures.images.state")
   
    func getImagesList(completion: @escaping (Result<[PictureDTO], ServerAPIError>) -> Void ) {
        let _ = serverAPI.sendJSONRequest(urlString: ServerAPI.endpoint, completion: completion)
    }

    func getImage(for pictureDTO: PictureDTO, completion: @escaping Completion) -> JobID {
        let jobID = UUID()

        serialQueue.async { [weak self] in
            guard let self else { return }
            
            if let cachedImage = imagesCache.get(for: pictureDTO.id) {
                DispatchQueue.main.async {
                    completion(.success(cachedImage))
                }
                return
            }
            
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
    
    func iconURL(for picture: PictureDTO) -> String {
        guard var url = URL(string: picture.download_url) else { return picture.download_url }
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
