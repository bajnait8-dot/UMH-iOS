//
//  ImageViewerViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/01/24.
//

import UIKit

class ImageViewerViewController: UIViewController {
    
    @IBOutlet weak var fileNameLabel: UILabel!
    @IBOutlet weak var closeOutlet: UIButton!
    @IBOutlet weak var imageViewer: UIImageView!
    @IBOutlet weak var continueButtonOutlet: UIButton!
    
    var image: UIImage?
    var viewModel: CardsAndNotesViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @IBAction func closeAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func uploadFileAction(_ sender: Any) {
        
    }
}

extension ImageViewerViewController {
    private func setupUI() {
        fileNameLabel.isHidden = true
        imageViewer.enableZoom()
        continueButtonOutlet.setTitle(NSLocalizedString("yourCardsUploadFile", comment: ""), for: .normal)
        continueButtonOutlet.layer.cornerRadius = 20.0
    }
    
    private func loadImage() {
        if let image = image {
            imageViewer.image = image
            let imageName = ""
            if let imageExtension = (image.accessibilityIdentifier as NSString?)?.pathExtension.uppercased() {
                let formattedImageName = imageName + "." + imageExtension
                fileNameLabel.text = formattedImageName
                fileNameLabel.isHidden = false
            }
        }
    }
}
