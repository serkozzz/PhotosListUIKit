//
//  PictureView.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import SwiftUI

struct PictureView : View {
    @State private var image: UIImage?
    let picture: PictureDTO
    let picturesService: PicturesService
    
    var body: some View {
        VStack {
            if let image {
                Image(uiImage: image).resizable().aspectRatio(contentMode: .fit)
                    .frame(width: 300, height: 300)
            }
            else {
                ProgressView()
            }
            Text(picture.author)
        }
        .onAppear() {
            _ = picturesService.getImage(for: picture) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let image):
                        self.image = image
                    case .failure(let error):
                        print(error)
                    }
                }
            }
        }
        
    }
}
