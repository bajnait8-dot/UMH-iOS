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
    var slideTitle: String { "Guarda tus recuerdos en un lugar especial" }
    var slideDescription: String { "Crea tu perfil para almacenar información importante y momentos especiales." }
    var slideImage: UIImage? { UIImage(named: "OnboardingOne") }
    var pageControl: Int { 0 }
}

struct OnboardingSlideTwo: OnboardingSlidesStyle {
    var slideTitle: String { "Comunica con el corazón" }
    var slideDescription: String { "Escribe mensajes e instrucciones para tus seres queridos después de tu partida" }
    var slideImage: UIImage? { UIImage(named: "OnboardingTwo") }
    var pageControl: Int { 1 }
}

struct OnboardingSlideThree: OnboardingSlidesStyle {
    var slideTitle: String { "Construye tu legado" }
    var slideDescription: String { "Revive y comparte recuerdos especiales con tus seres queridos." }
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
    
    func getSlides() -> [OnboardingSlidesStyle] {
        let style: [OnboardingSlidesStyle] = [slides.slideOne, slides.slideTwo, slides.slideThree]
        return style
    }
}
