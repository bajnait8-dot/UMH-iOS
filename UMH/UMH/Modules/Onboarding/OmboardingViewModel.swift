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
    var slideImageName: String? { get }
    var pageControl: Int { get }
}

extension OnboardingSlidesStyle {
    var slideTitle: String { "" }
    var slideDescription: String { "" }
    var slideImageName: String? { nil }
    var pageControl: Int { 0 }
}

struct OnboardingSlideOne: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingGeneralTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("onboardingSlideOneMessage", comment: "") }
    var slideImageName: String? { "onboardingGift1" }
    var pageControl: Int { 0 }
}

struct OnboardingSlideTwo: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingSlideTwoTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("onboardingSlideTwoMessage", comment: "") }
    var slideImageName: String? { "onboardingGift1" }
    var pageControl: Int { 1 }
}

struct OnboardingSlideThree: OnboardingSlidesStyle {
    var slideTitle: String { NSLocalizedString("onboardingSlideThreeTitle", comment: "") }
    var slideDescription: String { NSLocalizedString("onboardingSlideThreeMessage", comment: "") }
    var slideImageName: String? { "onboardingGift1" }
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
        return [slides.slideOne, slides.slideTwo, slides.slideThree]
    }
    
    func fetchPrivacyLinks() {
        firebaseManager.fetchTermsAndConditions { [weak self] onboardingModel, error in
            if error != nil { return }
            if let onboardingModel = onboardingModel {
                self?.onboardingModel = onboardingModel
            } else {
                
            }
        }
    }
}
