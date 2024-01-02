//
//  OnboardingViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

class OnboardingViewController: UIViewController {
    
    @IBOutlet weak var containerScroll: UIScrollView! {
        didSet {
            containerScroll.delegate = self
        }
    }
    
    @IBOutlet weak var pageControl: UIPageControl!
    
    var model:OnboardingViewModel!
    var slides: [OnboardingSlides] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        slides = setupUISlides()
    }
}

extension OnboardingViewController {
    private func setupUI() {
        
    }
    
    private func setupUISlides() -> [OnboardingSlides] {
        let modalStyles = model.getSlides()
        var slides: [OnboardingSlides] = []
        for onboardingSlides in modalStyles {
            let slideView = OnboardingSlides.loadFromNib()
            slideView.titleLabel.text = onboardingSlides.slideTitle
            slideView.subtitleLabel.text = onboardingSlides.slideDescription
            slideView.sliderImageView.image = onboardingSlides.slideImage
            slideView.pageControl.currentPage = onboardingSlides.pageControl
            slideView.pageControl.isHidden = true
            slides.append(slideView)
        }
        return slides
    }
}

extension OnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x / ScreenSize.width)
        pageControl.currentPage = Int(pageIndex)
        pageControl.pageIndicatorTintColor = UIColor(fromHex: "#80C4D3")
        pageControl.currentPageIndicatorTintColor = UIColor(fromHex: "D6D6D6")
    }
}
