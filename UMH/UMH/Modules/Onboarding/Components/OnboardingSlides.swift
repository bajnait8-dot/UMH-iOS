//
//  OnboardingSlides.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

class OnboardingSlides: UIView {
    
    @IBOutlet weak var sliderImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var pageControl: UIPageControl!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    func configure(with style: OnboardingSlidesStyle) {
        titleLabel.text = style.slideTitle
        subtitleLabel.text = style.slideDescription
        pageControl.currentPage = style.pageControl
        
        if let gifName = style.slideImageName {
            sliderImageView.loadGIF(name: gifName)
        }
    }
}

extension OnboardingSlides {
    class func loadFromNib() -> OnboardingSlides {
        let nib = UINib(nibName: "OnboardingSlides", bundle: nil)
        return nib.instantiate(withOwner: self, options: nil).first as! OnboardingSlides
    }
    
    private func setupUI() {
        pageControl.isHidden = true
    }
}
