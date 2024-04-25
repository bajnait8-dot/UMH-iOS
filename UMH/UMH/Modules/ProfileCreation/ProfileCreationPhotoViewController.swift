//
//  ProfileCreationPhotoViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/04/24.
//

import UIKit
import Photos

class ProfileCreationPhotoViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var selectFromGallery: UIButton!
    @IBOutlet weak var selfie: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var back: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupU()
    }
    
    @IBAction func selectFromgalleryAction(_ sender: Any) {
        
    }
    
    @IBAction func takeSelfieAction(_ sender: Any) {
        
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        
    }
}

extension ProfileCreationPhotoViewController {
    private func setupU() {
        
    }
}
