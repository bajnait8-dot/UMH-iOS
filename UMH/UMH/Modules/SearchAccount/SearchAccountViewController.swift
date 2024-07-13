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
        setupLoaderView()
        textField.delegate = self
    }
    
    @IBAction func continueAction(_ sender: Any) {
        searchAccount()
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
            textField.keyboardType = .emailAddress
        case .phone:
            label.text = NSLocalizedString("searchAccountEnterPhone", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterPhonePlaceholder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SearchAccountPhone")
            textField.keyboardType = .numberPad
        case .name:
            label.text = NSLocalizedString("searchAccountEnterYourName", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterYourNamePlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SearchAccountBye")
            textField.keyboardType = .default
        }
    }
    
    private func searchAccount() {
        viewModel?.searchData[type] = textField.text ?? ""
        switch type {
        case .email:
            self.navigationController?.pushViewController(ViewControllerFactory.searchAccountGeneric(type: .phone, viewModel: viewModel ?? SearchAccountViewModel()), animated: true)
        case .phone:
            self.navigationController?.pushViewController(ViewControllerFactory.searchAccountGeneric(type: .name, viewModel: viewModel ?? SearchAccountViewModel()), animated: true)
        case .name:
            showLoader()
            viewModel?.searchSpecificUser { error in
                DispatchQueue.main.async {
                    self.hideLoader()
                    if error != nil {
                        let modal = ViewControllerFactory.genericErrorWhiteModal(type: .accountNotFound)
                        modal.delegate = self
                        self.navigationController?.pushViewController(modal, animated: true)
                    } else {
                        let modal = ViewControllerFactory.genericSuccessWhiteModal(type: .accountFoundAfterCheckAccountExistence)
                        modal.delegate = self
                        self.navigationController?.pushViewController(modal, animated: true)
                    }
                }
            }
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
        showLoader()
        viewModel?.temporaryFetchMeInfo(completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.viewModel?.temporaryFetchMeInfo(completion: { error in
                        DispatchQueue.main.async {
                            if let error = error {
                                self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                            } else {
                                self.viewModel?.loginWithAccount(email: self.viewModel?.meInfoResponseModel.first?.email ?? "", password: self.viewModel?.meInfoResponseModel.first?.password ?? "", completion: { success, error in
                                    if success {
                                        self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
                                    } else if let error = error {
                                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                                    }
                                })
                            }
                        }
                    })
                }
            }
        })
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do something
    }
}

extension SearchAccountViewController: GenericErrorWhiteModalDelegate {
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController) {
        switch viewController.type {
        case .modalErrorFaill:
            switch type {
            case .name:
                searchAccount()
            default:
                self.navigationController?.popToRootViewController(animated: true)
            }
        case .accountNotFound:
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    func supportContactAction(_ viewcontroller: GenericErrorWhiteModalViewController) {
        openPrivacyAndTerms()
    }
}

extension SearchAccountViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if type == .phone {
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            return updatedText.count <= 10
        }
        return true
    }
}
