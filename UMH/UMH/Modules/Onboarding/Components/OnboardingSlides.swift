//
//  OnboardingSlides.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class OnboardingSlides: UIView {
    
    @IBOutlet weak var about: UIButton!
    @IBOutlet weak var contact: UIButton!
    @IBOutlet weak var sliderImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var createAccount: UIButton!
    @IBOutlet weak var login: UIButton!
    @IBOutlet weak var searchAccount: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
}

extension OnboardingSlides {
    class func loadFromNib() -> OnboardingSlides {
        let nib = UINib(nibName: "OnboardingSlides", bundle: nil)
        return nib.instantiate(withOwner: self, options: nil).first as! OnboardingSlides
    }
    
    private func setupUI() {
        
    }
}
