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
                     self.navigationController?.pushViewController(ViewControllerFactory.genericSuccessWhiteModal(type: .accountFoundAfterCheckAccountExistence), animated: true)
                case .failure(let error):
                    print(error.localizedDescription)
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
        switch type {
        case .email:
            label.text = NSLocalizedString("searchAccountEnterMail", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEmailPlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        case .phone:
            label.text = NSLocalizedString("searchAccountEnterPhone", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterPhonePlaceholder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        case .name:
            label.text = NSLocalizedString("searchAccountEnterYourName", comment: "")
            textField.placeholder = NSLocalizedString("searchAccountEnterYourNamePlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("searchButton", comment: ""), for: .normal)
            back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        }
    }
    
    private func populateTextField() {
        if let text = viewModel?.searchData[type] {
            textField.text = text
        }
    }
}
