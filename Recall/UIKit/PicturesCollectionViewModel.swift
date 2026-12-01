//
//  PicturesCollectionViewModel.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit
import Combine

nonisolated enum Section: Hashable, Sendable {
    case main
}



class PicturesCollectionViewModel {
    
    enum State {
        case idle
        case loading
        case loaded
        case error(ServerAPIError)
    }
    
    @Published private(set) var state: State = .idle
    @Published private(set) var pictureIDs: [String] = []
    
    private var picturesByID: [String: PictureDTO] = [:]
    let picturesService = PicturesService()
    
    func load() {
        state = .loading
        picturesService.getImagesList { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let pictures):
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    for pic in pictures {
                        picturesByID[pic.id] = pic
                    }
                    pictureIDs = pictures.map(\.id)
                    state = .loaded
                }
            case .failure(let error):
                print("failure: \(error)")
                state = .error(error)
            }
        }
    }
    
    func picture(with id: String) -> PictureDTO? {
        picturesByID[id]
    }
}
