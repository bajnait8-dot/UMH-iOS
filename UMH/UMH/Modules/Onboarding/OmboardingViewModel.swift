//
//  OmboardingViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

protocol OnboardingSlidesStyle {
    var slideTitle: String { get }
    var slideDescription: String { get }
    var slideImage: UIImage? { get }
    var pageControl: Int { get }
}

extension OnboardingSlidesStyle {
    var slideTitle: String { "" }
    var slideDescription: String { "" }
    var slideImage: UIImage? { UIImage(named: "") }
    var pageControl: Int { 0 }
}

struct OnboardingSlideOne: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingGeneralTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("", comment: "") }
//    var slideImage: UIImage? { UIImage(named: "OnboardingOne") }
    var slideImage: UIImage? { UIImage(named: "OnboardingThree") }
    var pageControl: Int { 0 }
}

struct OnboardingSlideTwo: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingSlideTwoTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("onboardingSlideTwoMessage", comment: "") }
    var slideImage: UIImage? { UIImage(named: "OnboardingTwo") }
    var pageControl: Int { 1 }
}

struct OnboardingSlideThree: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingSlideThreeTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("onboardingSlideThreeMessage", comment: "") }
    var slideImage: UIImage? { UIImage(named: "OnboardingThree") }
    var pageControl: Int { 2 }
}

struct StylesSlides {
    let slideOne = OnboardingSlideOne()
    let slideTwo = OnboardingSlideTwo()
    let slideThree = OnboardingSlideThree()
}

class OnboardingViewModel {
    
    let slides = StylesSlides()
    let firebaseManager = FirebaseManager()
    var onboardingModel = PrivacyLinksModel()

    func getSlides() -> [OnboardingSlidesStyle] {
        let style: [OnboardingSlidesStyle] = [slides.slideOne, slides.slideTwo, slides.slideThree]
        return style
    }
    
    func fetchPrivacyLinks() {
        firebaseManager.fetchTermsAndConditions { [weak self] onboardingModel, error in
            if error != nil { return }
            if let onboardingModel = onboardingModel {
                self?.onboardingModel = onboardingModel
            } else {
                // Manage error here
            }
        }
    }
}
