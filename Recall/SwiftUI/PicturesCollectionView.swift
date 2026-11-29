//
//  PicturesCollectionView.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import SwiftUI

struct PicturesCollectionView: View {
    @State private var picutresList: [PictureDTO]?
    var picturesService: PicturesService
    
    var body: some View {
        Group {
            if let picutresList {
                ScrollView {
                    ForEach(picutresList, id: \.id) { picture in
                        PictureView(picture: picture, picturesService: picturesService)
                    }
                }
            }
            else {
                ProgressView()
            }
        }
        .onAppear {
            picturesService.getImagesList() { result in
                DispatchQueue.main.async {
                    switch result {
                        case .success(let picturesList):
                        self.picutresList = picturesList
                    case .failure(let error):
                        print(error)
                    }
                }
            }
        }
    }
}
