//
//  ViewController.swift
//  Recall
//
//  Created by Sergey Kozlov on 28.11.2026.
//

import UIKit
import SwiftUI

class ViewController: UIViewController {

    let picturesService = PicturesService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let hostingController = UIHostingController(rootView: PicturesCollectionView(picturesService: picturesService))
        view.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            self.view.leadingAnchor.constraint(equalTo: hostingController.view.leadingAnchor),
            self.view.trailingAnchor.constraint(equalTo: hostingController.view.trailingAnchor),
            self.view.topAnchor.constraint(equalTo: hostingController.view.topAnchor),
            self.view.bottomAnchor.constraint(equalTo: hostingController.view.bottomAnchor)
        ])
        hostingController.didMove(toParent: self)
    }
}

