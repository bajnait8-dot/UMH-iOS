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
    @IBOutlet weak var about: UIButton!
    @IBOutlet weak var contact: UIButton!
    @IBOutlet weak var createAccount: UIButton!
    @IBOutlet weak var login: UIButton!
    @IBOutlet weak var searchAccount: UIButton!
    
    var model: OnboardingViewModel!
    private var slides: [OnboardingSlides] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        model.fetchPrivacyLinks()
    }
    
    @IBAction func aboutAction(_ sender: Any) {
        openPrivacyAndTerms()
    }
    
    @IBAction func contactAction(_ sender: Any) {
        openContactURL()
    }
    
    @IBAction func createAccountAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.signUp, animated: true)
    }
    
    @IBAction func loginAction(_ sender: Any) {
//        self.navigationController?.pushViewController(ViewControllerFactory.loginMain, animated: true)
        
        self.navigationController?.pushViewController(ViewControllerFactory.genericErrorWhiteModal(type: .modalErrorFaill), animated: true)
    }
    
    @IBAction func searchAccountAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.genericWhiteModal(type: .searchFamiliarAccount, delegate: self), animated: true)
    }
}

extension OnboardingViewController {
    private func setupUI() {
        navigationItem.setHidesBackButton(true, animated: false)
        
        pageControl.isHidden = false
        pageControl.numberOfPages = model.getSlides().count
        pageControl.pageIndicatorTintColor = UIColor(fromHex: "#D6D6D6")
        pageControl.currentPageIndicatorTintColor = UIColor(fromHex: "#273B80")
        
        slides = setupUISlides()
        setupSlideScrollView(slides: slides)
        pageControl.currentPage = 0
        
        createAccount.layer.cornerRadius = 20
        login.layer.cornerRadius = 20
        
        about.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        about.tintColor = UIColor(fromHex: "#273B80")
        about.setTitle(NSLocalizedString("onBoardingAboutButton", comment: ""), for: .normal)
        
        contact.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        contact.tintColor = UIColor(fromHex: "#273B80")
        contact.setTitle(NSLocalizedString("onBoardingContactButton", comment: ""), for: .normal)
        
        searchAccount.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        searchAccount.tintColor = UIColor(fromHex: "#273B80")
        searchAccount.setTitle(NSLocalizedString("onboardingSearchAccountButton", comment: ""), for: .normal)
        
        createAccount.setTitle(NSLocalizedString("onboardingCreateAccount", comment: ""), for: .normal)
        createAccount.backgroundColor = UIColor(fromHex: "#E1E8FB")
        createAccount.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        login.setTitle(NSLocalizedString("onboardingLogin", comment: ""), for: .normal)
        login.backgroundColor = UIColor(fromHex: "#E1E8FB")
        login.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
    }
    
    private func setupUISlides() -> [OnboardingSlides] {
        let modalStyles = model.getSlides()
        var slides: [OnboardingSlides] = []
        for onboardingSlides in modalStyles {
            let slideView = OnboardingSlides.loadFromNib()
            slideView.titleLabel.text = onboardingSlides.slideTitle
            slideView.subtitleLabel.text = onboardingSlides.slideDescription
            slideView.sliderImageView.image = onboardingSlides.slideImage
            slides.append(slideView)
        }
        return slides
    }
    
    private func setupSlideScrollView(slides: [OnboardingSlides]) {
        containerScroll.frame = CGRect(x: 0, y: 0, width: ScreenSize.width, height: containerScroll.frame.height)
        containerScroll.contentSize = CGSize(width: ScreenSize.width * CGFloat(slides.count), height: containerScroll.frame.height)
        containerScroll.isPagingEnabled = true
        containerScroll.isScrollEnabled = true
        
        for (index, slide) in slides.enumerated() {
            slide.frame = CGRect(x: ScreenSize.width * CGFloat(index), y: 0, width: ScreenSize.width, height: containerScroll.frame.height)
            containerScroll.addSubview(slide)
        }
    }
    
    @objc func pageControlSelectionAction(_ sender: UIPageControl) {
        let currentPage = sender.currentPage
        let xOffset = ScreenSize.width * CGFloat(currentPage)
        let contentRect = CGRect(x: xOffset, y: 0, width: ScreenSize.width, height: containerScroll.frame.height)
        containerScroll.scrollRectToVisible(contentRect, animated: true)
    }
    
    private func openPrivacyAndTerms() {
        if let url = URL(string: model.onboardingModel.privacyURL ?? Constants.PrivacyAndContactURL.privacyURL) {
            UIApplication.shared.open(url)
        }
    }
    
    private func openContactURL() {
        if let url = URL(string: model.onboardingModel.termsAndConditionsURL ?? Constants.PrivacyAndContactURL.contactURL) {
            UIApplication.shared.open(url)
        }
    }
}

extension OnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x / ScreenSize.width)
        pageControl.currentPage = Int(pageIndex)
    }
}

extension OnboardingViewController: GenericWhiteModalDelegate {
    func continueButton(_ viewController: GenericWhiteModalViewController) {
        switch viewController.type {
        case .noInternet:
            break
        case .searchFamiliarAccount:
            self.navigationController?.pushViewController(ViewControllerFactory.searchAccountGeneric(type: .email, viewModel: SearchAccountViewModel()), animated: true)
        case .signUserToAccessAtYourInformation:
            break
        }
    }
}
