//
//  PicturesCollectionCell.swift
//  Recall
//
//  Created by Sergey Kozlov on 29.11.2026.
//

import UIKit

class PicturesCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    private var pictureDTO: PictureDTO?
    private var picturesService: PicturesService?
    private var imageLoadingJobID: PicturesService.JobID?
    
    
    func configure(_ pictureDTO: PictureDTO, picturesService: PicturesService) {
        self.pictureDTO = pictureDTO
        self.picturesService = picturesService
        authorLabel.text = pictureDTO.author
        loadImage(for: pictureDTO, using: picturesService)
    }
    
    private func loadImage(for pictureDTO: PictureDTO, using picturesService: PicturesService) {
        activityIndicator.isHidden = false
        activityIndicator.startAnimating()
        let requestedPictureID = pictureDTO.id
        imageLoadingJobID = picturesService.getImage(for: pictureDTO) {  [weak self] result in
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }

                guard self.pictureDTO?.id == requestedPictureID else { return }
                defer {
                    activityIndicator.stopAnimating()
                    activityIndicator.isHidden = true
                }
                switch result {
                case .success(let image):
                    self.imageView.image = image
                case .failure(let error):
                    print(error)
                }
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        if let imageLoadingJobID {
            picturesService?.cancelImageLoading(for: imageLoadingJobID)
        }
        imageLoadingJobID = nil
        pictureDTO = nil
        picturesService = nil
        authorLabel.text = nil
        imageView.image = nil
        activityIndicator.stopAnimating()
        activityIndicator.isHidden = true
    }
}
