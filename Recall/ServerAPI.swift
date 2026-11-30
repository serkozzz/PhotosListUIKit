//
//  API.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import Foundation
import UIKit

class ServerAPI {
    static let endpoint = "https://picsum.photos/v2/list"
    
    func sendJSONRequest<T: Decodable> (urlString: String, completion: @escaping (Result<T, ServerAPIError>) -> Void) -> URLSessionTask? {
        
        return sendGET(urlString) { result in
            switch result {
            case .success(let data):
                do {
                    let decoder =  JSONDecoder()
                    let dto = try decoder.decode(T.self, from: data)
                    completion(.success(dto))
                }
                catch {
                    completion(.failure(.invalidBodyData))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func fetchImage(urlString: String, completion: @escaping (Result<UIImage, ServerAPIError>) -> Void) -> URLSessionTask? {
        
        return sendGET(urlString) { result in
            switch result
            {
            case .success(let data):
                let image = UIImage(data: data)!
                completion(.success(image))
            case .failure(let error):
                completion(.failure(error))
            }
        }
        
    }
    
    func sendGET(_ urlString: String, completion: @escaping (Result<Data, ServerAPIError>) -> Void) -> URLSessionTask? {
       
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return nil
        }
        
        let request = URLRequest(url: url)
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error as? URLError {
                completion(.failure(ServerAPIError(urlError: error)))
                return
            }
            if error != nil {
                completion(.failure(ServerAPIError.unknown))
                return
            }
            let httpResponse = response as? HTTPURLResponse
            guard let httpResponse else {
                completion(.failure(ServerAPIError.unknown))
                return
            }
            guard (200..<300).contains(httpResponse.statusCode) else {
                completion(.failure(ServerAPIError(fromStatusCode: httpResponse.statusCode)))
                return
            }
            guard let data else {
                completion(.failure(ServerAPIError.invalidBodyData))
                return
            }
            completion(.success(data))
        }
        task.resume()
        return task
    }
}
