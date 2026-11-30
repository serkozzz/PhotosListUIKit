//
//  PicturesService.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit

class PicturesService {
    typealias JobID = UUID
    private var picturesCache: [String: UIImage] = [:]
    
    private let serverAPI = ServerAPI()
    private let serialQueue = DispatchQueue(label: "pictures.images.state")
    private var jobIdToTask: [JobID: URLSessionTask] = [:]
    
    func getImagesList(completion: @escaping (Result<[PictureDTO], ServerAPIError>) -> Void ) {
        let _ = serverAPI.sendJSONRequest(urlString: ServerAPI.endpoint, completion: completion)
    }
    
    func getImage(for pictureDTO: PictureDTO, completion: @escaping (Result<UIImage, ServerAPIError>) -> Void) -> JobID {
        
        let jobID = UUID()
        serialQueue.async { [weak self] in
            guard let self else { return }
            if let cachedImage = picturesCache[pictureDTO.id] {
                DispatchQueue.main.async {
                    completion(.success(cachedImage))
                }
                return
            }
            let task = serverAPI.fetchImage(urlString: pictureDTO.download_url) { [weak self] result in
                guard let self else { return }
                serialQueue.async { [weak self] in
                    guard let self else { return }
                    defer { jobIdToTask.removeValue(forKey: jobID) }
                    switch result {
                    case .success(let image):
                        picturesCache[pictureDTO.id] = image
                        DispatchQueue.main.async {
                            completion(.success(image))
                        }
                    case .failure(let error):
                        DispatchQueue.main.async {
                            completion(.failure(error))
                        }
                    }
                    
                }
            }
            jobIdToTask[jobID] = task
        }
        return jobID
    }
    
    func cancelImageLoading(for jobID: JobID) {
        serialQueue.async { [weak self] in
            guard let self else { return }
            if let task = jobIdToTask[jobID] {
                task.cancel()
            }
        }
    }
}
