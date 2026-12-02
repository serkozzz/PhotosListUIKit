//
//  PicturesCollectionCell.swift
//  Recall
//
//  Created by Sergey Kozlov on 29.11.2026.
//

import UIKit

class PicturesCollectionCell: UICollectionViewCell {
    
    private enum ImageState {
        case idle
        case loading(PicturesService.JobID)
        case loaded(UIImage)
        case failed(ServerAPIError)
    }
    
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    private var pictureDTO: PictureDTO?
    private var picturesService: PicturesService?
    private var imageState: ImageState = .idle
    
    override func awakeFromNib() {
        super.awakeFromNib()
        let onTapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapImage))
        imageView.addGestureRecognizer(onTapGesture)
    }
    
    func configure(_ pictureDTO: PictureDTO, picturesService: PicturesService) {
        self.pictureDTO = pictureDTO
        self.picturesService = picturesService
        authorLabel.text = pictureDTO.author
        loadImage(for: pictureDTO, using: picturesService)
    }
    
    private func loadImage(for pictureDTO: PictureDTO, using picturesService: PicturesService) {

        let requestedPictureID = pictureDTO.id
        let imageLoadingJobID = picturesService.getImage(for: pictureDTO) {  [weak self] result in
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }

                guard self.pictureDTO?.id == requestedPictureID else { return }
                switch result {
                case .success(let image):
                    updateUI(for: .loaded(image))
                case .failure(let error):
                    print(error)
                    updateUI(for: .failed(error))
                }
            }
        }
        updateUI(for: .loading(imageLoadingJobID))
    }
    
    private func updateUI(for state: ImageState) {
        
        switch state {
        case .idle:
            activityIndicator.isHidden = true
        case .loading:
            activityIndicator.isHidden = false
        case .loaded(let image):
            activityIndicator.isHidden = true
            imageView.image = image
        case .failed(.cancellation):
            activityIndicator.isHidden = true
        case .failed(_):
            activityIndicator.isHidden = true
            imageView.image = UIImage(systemName: "exclamationmark.triangle")
        }
        self.imageState = state
    }
    
    @objc func didTapImage() {
        if case let .failed(serverAPIError) = imageState {
            if serverAPIError != .cancellation {
                loadImage(for: pictureDTO!, using: picturesService!)
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        if case let .loading(jobID) = imageState {
            picturesService?.cancelImageLoading(for: jobID)
        }
        updateUI(for: .idle)
        pictureDTO = nil
        picturesService = nil
        authorLabel.text = nil
        imageView.image = nil
        activityIndicator.isHidden = true
    }
}
