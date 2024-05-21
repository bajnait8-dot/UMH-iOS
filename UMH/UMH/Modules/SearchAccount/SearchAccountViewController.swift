//
//  SearchAccountViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import UIKit

protocol SearchAccountDelegate: AnyObject {
    func didTapContinueButton(_ viewController: SearchAccountViewController, type: SearchAccountType)
    func didTapBackButton(_ viewControlelr: SearchAccountViewController, type: SearchAccountType)
}

enum SearchAccountType {
    case email, phone, name
}

class SearchAccountViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var back: UIButton!
    
    var type: SearchAccountType = .email
    weak var delegate: SearchAccountDelegate?
    var viewModel: SearchAccountViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateTextField()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        viewModel?.searchData[type] = textField.text ?? ""
        switch type {
        case .email:
            self.navigationController?.pushViewController(ViewControllerFactory.searchAccountGeneric(type: .phone, viewModel: viewModel ?? SearchAccountViewModel()), animated: true)
        case .phone:
            self.navigationController?.pushViewController(ViewControllerFactory.searchAccountGeneric(type: .name, viewModel: viewModel ?? SearchAccountViewModel()), animated: true)
        case .name:
            viewModel?.searchSpecificUser { result in
                switch result {
                case .success(_):
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                        let modal = ViewControllerFactory.genericSuccessWhiteModal(type: .accountFoundAfterCheckAccountExistence)
                        modal.delegate = self
                        self.navigationController?.pushViewController(modal, animated: true)
                    })
                case .failure(_):
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                        let modal = ViewControllerFactory.genericErrorWhiteModal(type: .accountNotFound)
                        modal.delegate = self
                        self.navigationController?.pushViewController(modal, animated: true)
                    })
                }
            }
        }
    }
    
    @IBAction func backAction(_ sender: Any) {
        switch type {
        case .email:
            self.navigationController?.popToRootViewController(animated: true)
        case .phone:
            self.navigationController?.popToRootViewController(animated: true)
        case .name:
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
}

extension SearchAccountViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        continueButton.layer.cornerRadius = 20.0
        imageView.contentMode = .scaleAspectFit
        switch type {
        case .email:
            label.text = NSLocalizedString("searchAccountEnterMail", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEmailPlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SearchAccountEmail")
        case .phone:
            label.text = NSLocalizedString("searchAccountEnterPhone", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterPhonePlaceholder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SearchAccountPhone")
        case .name:
            label.text = NSLocalizedString("searchAccountEnterYourName", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterYourNamePlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SearchAccountBye")
        }
    }
    
    private func populateTextField() {
        if let text = viewModel?.searchData[type] {
            textField.text = text
        }
    }
    
    private func openPrivacyAndTerms() {
        if let url = URL(string: Constants.PrivacyAndContactURL.privacyURL) {
            UIApplication.shared.open(url)
        }
    }
}

extension SearchAccountViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        self.viewModel?.credentialsManager.userComesFromSignUp = false
        self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do something
    }
}

extension SearchAccountViewController: GenericErrorWhiteModalDelegate {
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    func supportContactAction(_ viewcontroller: GenericErrorWhiteModalViewController) {
        // MARK: Remove this
        openPrivacyAndTerms()
    }
}
