//
//  PicturesCollectionViewController.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit
import Combine

private let reuseIdentifier = "PictureCell"
private let cellSide = CGFloat(300)
private let cellSpacing = CGFloat(30)
private let topPanelPadding = CGFloat(15)

class PicturesCollectionViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var loadingOverlay: UIView!
    private var viewModel = PicturesCollectionViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    private lazy var dataSource =
    UICollectionViewDiffableDataSource<Section, String>(
        collectionView: collectionView
    ) { [weak self] collectionView, indexPath, id in
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PictureCell", for: indexPath) as! PicturesCollectionCell
        
        guard let self else { return cell }
        guard let picture = viewModel.picture(with: id) else { return cell }        
        
        cell.configure(picture, picturesService: viewModel.picturesService)
        return cell
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        collectionView.register(
            UINib(nibName: "PicturesCollectionCell", bundle: nil),
            forCellWithReuseIdentifier: "PictureCell"
        )
        collectionView.collectionViewLayout = createLayout()
        
        viewModel.$pictureIDs.sink { [weak self] _ in
            guard let self else { return }
            applySnapshot()
        }.store(in: &cancellables)
        
        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .idle, .loading:
                    loadingOverlay.isHidden = false
                case .loaded:
                    loadingOverlay.isHidden = true
                case .error(let error):
                    self.showError(error: error)
                    loadingOverlay.isHidden = true
                }
            }.store(in: &cancellables)
        
        viewModel.load()
    }
    
    func applySnapshot() {
        
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            var snapshot = NSDiffableDataSourceSnapshot<Section, String>()
            snapshot.appendSections([.main])
            snapshot.appendItems(viewModel.pictureIDs)
            dataSource.apply(snapshot)
        }
    }
    
    func showError(error: ServerAPIError) {
        present(UIAlertController(title: "error", message: error.userMessage, preferredStyle: .alert), animated: true)
    }
}


extension PicturesCollectionViewController {
    
    func createLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { [unowned self] _, env in

            let sectionInsets = NSDirectionalEdgeInsets(top: cellSpacing, leading: cellSpacing, bottom: cellSpacing, trailing: cellSpacing)
            
            let cols = numberOfColumns(for: env,
                                       sectionInsets: sectionInsets)

            var items = [NSCollectionLayoutItem]()
            let itemSize = NSCollectionLayoutSize(widthDimension: .absolute(cellSide), heightDimension: .absolute(cellSide))

            for i in 0..<cols {
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                let leadSpacing: NSCollectionLayoutSpacing? = (i == 0) ? .flexible(0) : nil
                let trailSpacing: NSCollectionLayoutSpacing? = (i == cols - 1) ? .flexible(0) : nil
                item.edgeSpacing = NSCollectionLayoutEdgeSpacing(leading: leadSpacing, top: nil, trailing: trailSpacing, bottom: nil)
                items.append(item)
            }

            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .absolute(cellSide)),
                subitems: items)
            group.interItemSpacing = .fixed(cellSpacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = cellSpacing
            section.contentInsets = sectionInsets
            return section
        }
    }
    
    private func numberOfColumns(for env: NSCollectionLayoutEnvironment,
                                 sectionInsets: NSDirectionalEdgeInsets) -> Int {
        let containerWidth = env.container.effectiveContentSize.width
        let availableWidth = max(0, containerWidth - sectionInsets.leading - sectionInsets.trailing)
        let cols = max(1, Int(floor((availableWidth + cellSpacing) / (cellSide + cellSpacing))))
        return cols
    }
}
