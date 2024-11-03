//
//  ViewControllerFactory.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

enum StoryboardFileNames {
    
    case languageSwitcher
    case launchScreen
    case mainViewController
    case homeTabBarViewController
    
    var name: String {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        case .launchScreen:
            return "LaunchScreen"
        case .mainViewController:
            return "UMHMainViewController"
        case .homeTabBarViewController:
            return "HomeTabBarViewController"
        }
    }
    
    var identifier: String? {
        switch self {
        case .languageSwitcher:
            return "LanguageSwitcher"
        case .launchScreen:
            return "LaunchScreen"
        case .mainViewController:
            return "UMHMainViewController"
        case .homeTabBarViewController:
            return "HomeTabBarViewController"
        }
    }
}

class ViewControllerFactory {
    
    // MARK: - Langauge switcher
    class var languageSwitcher: LanguageSwitchViewController {
        return controllerFromNib(type: LanguageSwitchViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
    }
    
    // MARK: - Onboarding
    class var onboarding: OnboardingViewController {
        let returnable = controllerFromNib(type: OnboardingViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = OnboardingViewModel()
        return returnable
    }
    
    // MARK: - Login
    class var loginMain: LoginMainViewController {
        let returnable = controllerFromNib(type: LoginMainViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = LoginViewModel()
        return returnable
    }
    
    class var pinProviderLogin: PINProviderLoginViewController {
        let returnable = controllerFromNib(type: PINProviderLoginViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = LoginViewModel()
        return returnable
    }
    
    class var resetPassword: ResetPasswordViewController {
        let returnable = controllerFromNib(type: ResetPasswordViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = LoginViewModel()
        return returnable
    }
    
    // MARK: - SignUP
    class var signUp: SignUpViewController {
        let returnable = controllerFromNib(type: SignUpViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class var signUpPhone: SignUpCellPhoneViewController {
        let returnable = controllerFromNib(type: SignUpCellPhoneViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class func signUpVerificationCode(phoneNumber: String) -> SignUpVerificationCodeViewController {
        let returnable = controllerFromNib(type: SignUpVerificationCodeViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        returnable.phoneNumber = phoneNumber
        return returnable
    }
    
    class var signUpSecurityNumber: SignUpSocialSecurityNumberViewController {
        let returnable = controllerFromNib(type: SignUpSocialSecurityNumberViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class func signUpPasswordVerification() -> SignUpPasswordVerificationViewController {
        let returnable = controllerFromNib(type: SignUpPasswordVerificationViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    // MARK: - Search Account
    class func searchAccountGeneric(type: SearchAccountType, viewModel: SearchAccountViewModel, delegate: SearchAccountDelegate? = nil) ->  SearchAccountViewController {
        let returnable = controllerFromNib(type: SearchAccountViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.viewModel = viewModel
        returnable.delegate = delegate
        return returnable
    }
    
    // MARK: - Profile creation
    class var nameProfileCreation: ProfileCreationNameViewController {
        let returnable = controllerFromNib(type: ProfileCreationNameViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class var profileCreationBirthDay: ProfileCreationBirthdayViewController {
        let returnable = controllerFromNib(type: ProfileCreationBirthdayViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class var profileCreationPhoto: ProfileCreationPhotoViewController {
        let returnable = controllerFromNib(type: ProfileCreationPhotoViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.model = SignUpViewModel()
        return returnable
    }
    
    class func profileCreationPIN(type: PINCreationType) -> ProfileCreationPINViewController {
        let returnable = controllerFromNib(type: ProfileCreationPINViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = ProfileMainViewModel()
        returnable.type = type
        return returnable
    }
    
    // MARK: - Biometrics
    class func genericInformationWhiteModal(type: GenericInformationWhiteModalType) -> GenericInformationWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericInformationWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    // MARK: - PIN Verification for offline mode
    class var pinVerificatorForOnlineMode: OfflinePINModeViewController {
        let returnable = controllerFromNib(type: OfflinePINModeViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        return returnable
    }
    
    // MARK: - Generics modals
    class func genericErrorWhiteModal(type: ErrorwhiteModalType, delegate: GenericErrorWhiteModalDelegate? = nil) -> GenericErrorWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericErrorWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.delegate = delegate
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class func genericSuccessWhiteModal(type: SuccessWhiteModalType, userName: String? = nil, delegate: GenericSuccessWhiteModalDelegate? = nil) -> GenericSuccessWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericSuccessWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.userName = userName ?? ""
        returnable.delegate = delegate
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class func genericWhiteModal(type: GenericWhiteModalType, delegate: GenericWhiteModalDelegate? = nil) -> GenericWhiteModalViewController {
        let returnable = controllerFromNib(type: GenericWhiteModalViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.delegate = delegate
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    // MARK: - Main Navigation
    class var mainNavigationController: UMHMainViewController {
        let returnable = viewController(name: .mainViewController, type: UMHMainViewController.self)
        return returnable
    }
    
    // MARK: - Home
    class func homeTabBar() -> HomeTabBarViewController {
        let returnable = viewController(name: .homeTabBarViewController, type: HomeTabBarViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = HomeMainViewModel()
        return returnable
    }
    
    class func homeMainView() -> HomeMainViewController {
        let returnable = controllerFromNib(type: HomeMainViewController.self)
        returnable.viewModel = HomeMainViewModel()
        return returnable
    }
    
    class func newHomeView() -> NewHomeViewController {
        let returnable = controllerFromNib(type: NewHomeViewController.self)
        returnable.viewModel = HomeMainViewModel()
        return returnable
    }
    
    // MARK: - Profile
    class var profileMain: ProfileMainViewController {
        let returnable = controllerFromNib(type: ProfileMainViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = ProfileMainViewModel()
        returnable.modalPresentationStyle = .automatic
        return returnable
    }
    
    class func profileMainHelpOptions(delegate: ProfileMainHelpOptionsDelegate?) -> ProfileMainHelpOptionsViewController {
        let returnable = controllerFromNib(type: ProfileMainHelpOptionsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = ProfileMainViewModel()
        returnable.delegate = delegate
        returnable.modalPresentationStyle = .automatic
        return returnable
    }
    
    class var profileDetails: ProfileDetailsViewController {
        let returnable = controllerFromNib(type: ProfileDetailsViewController.self, isNavigationBarHidden: false, hidesBackButton: false)
        returnable.viewModel = ProfileMainViewModel()
        return returnable
    }
    
    class func legacyContactFlow(type: LegacyContactScreenType, legacyContactData: LegacyContactData) -> LegacyContactGenericViewController {
        let returnable = controllerFromNib(type: LegacyContactGenericViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.viewModel = ProfileMainViewModel()
        returnable.legacyContactData = legacyContactData
        return returnable
    }
    
    class func genericAlert(title: String, message: String, delegate: CustomGenericAlertViewControllerDelegate?) -> CustomGenericAlertViewController {
        let returnable = controllerFromNib(type: CustomGenericAlertViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.princpalTile = title
        returnable.secondaryTitle = message
        returnable.delegate = delegate
        return returnable
    }
    
    // MARK: - Cards or loved ones type of modal
    class func informationListTypeSelector(type: InformationListGenericType, delegate: InformationListGenericViewControllerDelegate?) -> InformationListGenericViewController {
        let returnable = controllerFromNib(type: InformationListGenericViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.type = type
        returnable.delegate = delegate
        returnable.viewModel = InformationListGenericViewModel()
        returnable.modalPresentationStyle = .overCurrentContext
        return returnable
    }
    
    class var cardsOrGiftsSelector: CardsOrGiftSelectorViewController {
        let returnable = controllerFromNib(type: CardsOrGiftSelectorViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class var favoritesOrNotes: FavoritesOrNotesSelectorViewController {
        let returnable = controllerFromNib(type: FavoritesOrNotesSelectorViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class var distributionsTabBarView: DistributionsTabBarOptionsViewController {
        let returnable = controllerFromNib(type: DistributionsTabBarOptionsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class var newCard1sthStep: NewCardInformationViewController {
        let returnable = controllerFromNib(type: NewCardInformationViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class func newCardSecondStep(cardTitle: String, cardDestinationName: String) -> NewCardViewController {
        let returnable = controllerFromNib(type: NewCardViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        returnable.cardTitle = cardTitle
        returnable.cardDestinationName = cardDestinationName
        return returnable
    }
    
    // MARK: - PDF Loader
    class func pdfViewer(url: URL?) -> PDFViewerViewController {
        let returnable = controllerFromNib(type: PDFViewerViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        returnable.pdfURL = url
        return returnable
    }
    
    // MARK: - ImageViewer
    class func imageViewer(image: UIImage?, completion: @escaping (String?) -> Void) -> ImageViewerViewController {
        let imageViewerVC = controllerFromNib(type: ImageViewerViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        imageViewerVC.viewModel = CardsAndNotesViewModel()
        imageViewerVC.image = image
        imageViewerVC.uploadCompletionHandler = completion
        return imageViewerVC
    }
    
    class func memberDetails(memberID: String, name: String, relationShip: String, phone: String, mail: String, hideAddressField: Bool, address: String? = nil, type: InformationListGenericType) -> MemberDetailsViewController {
        let returnable = controllerFromNib(type: MemberDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = InformationListGenericViewModel()
        returnable.memberFullName = name
        returnable.memberPhone = phone
        returnable.memberMail = mail
        returnable.currentMemberID = memberID
        returnable.memberRelationship = relationShip
        returnable.contactAddress = address
        returnable.hideAddressStack = hideAddressField
        returnable.flowType = type
        return returnable
    }
    
    class func cardDetails(currentCardID: String, cardFamiliarText: String, cardTitleText: String, cardFileURL: String, cardMessage: String) -> CardDetailsViewController {
        let returnable = controllerFromNib(type: CardDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = InformationListGenericViewModel()
        returnable.currentCardID = currentCardID
        returnable.cardFamiliarText = cardFamiliarText
        returnable.cardTitleText = cardTitleText
        returnable.cardFileURL =  cardFileURL
        returnable.cardMessage = cardMessage
        return returnable
    }
    
    class func giftDetails(giftID: String, lovedPersonToGift: String, giftType: String, giftDescription: String, giftLinkURL: String) -> GiftDetailsViewController {
        let returnable = controllerFromNib(type: GiftDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = InformationListGenericViewModel()
        returnable.giftID = giftID
        returnable.lovedPersonToGiftInfo = lovedPersonToGift
        returnable.giftSpecialOcassion = giftType
        returnable.giftDescription = giftDescription
        returnable.giftLinkURL = giftLinkURL
        return returnable
    }
    
    class var recordMemberLoved: RecordMemberViewController {
        let returnable = controllerFromNib(type: RecordMemberViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = RecordMemberViewmodel()
        return returnable
    }
    
    class var newContact: NewContactViewController {
        let returnable = controllerFromNib(type: NewContactViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = RecordMemberViewmodel()
        return returnable
    }
    
    // MARK: - New distribution
    class var newDistribution: NewDistributionViewController {
        let returnable = controllerFromNib(type: NewDistributionViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class func distributionDetails(distributionTo: String, distributionAmmount: String, distributionReason: String, distributionRelationShip: String) -> DistributionDetailsViewController {
        let returnable = controllerFromNib(type: DistributionDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = InformationListGenericViewModel()
        returnable.distributionTo = distributionTo
        returnable.distributionAmmount = distributionAmmount
        returnable.distributionReason = distributionReason
        returnable.distributionRelationShip = distributionRelationShip
        return returnable
    }
    
    // MARK: - Favorites creation
    class var newFavorite: NewFavoriteSelectionViewController {
        let returnable = controllerFromNib(type: NewFavoriteSelectionViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    class func favoriteOrDistributionDetails(idToDelete: String, zeroValue: String, firstValue: String, secondValue: String, thirdValue: String, fourthValue: String? = "", fiveValue: String? = "", type: InformationListGenericType) -> MyFavoritesOrDistributionsDetailsViewController {
        let returnable = controllerFromNib(type: MyFavoritesOrDistributionsDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.flowType = type
        returnable.viewModel = InformationListGenericViewModel()
        returnable.idToDeleteOrUpdate = idToDelete
        returnable.zeroValue = zeroValue
        returnable.firstValue = firstValue
        returnable.secondValue = secondValue
        returnable.thirdvalue = thirdValue
        returnable.fourthValue = fourthValue
        returnable.fiveValue = fiveValue
        return returnable
    }
    
    // MARK: - New gift
    class var newGift: NewGiftViewController {
        let returnable = controllerFromNib(type: NewGiftViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    // MARK: - Add note
    class var addNote: NewNoteViewController {
        let returnable = controllerFromNib(type: NewNoteViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    // MARK: - Dailly reflections
    class func daillyReflectionsDetail(noteID: String, titleText: String, message: String, fileURL: String) -> DaillyRefectionsDetailsViewController {
        let returnable = controllerFromNib(type: DaillyRefectionsDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = InformationListGenericViewModel()
        returnable.noteID = noteID
        returnable.titleText = titleText
        returnable.message = message
        returnable.fileURL = fileURL
        return returnable
    }
    
    // MARK: - New task
    class var newTask: NewTaskViewController {
        let returnable = controllerFromNib(type: NewTaskViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
    
    // MARK: - Task details
    class func taskDetails(taskID: String, taskTitleFromService: String, taskDescriptionFromService: String, taskDate: String, taskFileURL: String, taskCompleted: Bool) -> TaskDetailsViewController {
        let returnable = controllerFromNib(type: TaskDetailsViewController.self, isNavigationBarHidden: true, hidesBackButton: true)
        returnable.taskID = taskID
        returnable.taskTitleFromService = taskTitleFromService
        returnable.taskDescriptionFromService = taskDescriptionFromService
        returnable.taskDate = taskDate
        returnable.taskFileURL = taskFileURL
        returnable.taskCompleted = taskCompleted
        returnable.viewModel = CardsAndNotesViewModel()
        return returnable
    }
}

extension ViewControllerFactory {
    // MARK: - Methods to present views
    private class func controllerFromNib<T: UIViewController>(type: T.Type, isNavigationBarHidden: Bool = false, hidesBackButton: Bool = false) -> T {
        let viewController = T.init(nibName: type.className, bundle: nil)
        viewController.configureNavigationBar(isNavigationBarHidden: isNavigationBarHidden, hidesBackButton: hidesBackButton)
        return viewController
    }
    
    private class func viewController<T: UIViewController & Navigatable>(name storyboardName: StoryboardFileNames, type: T.Type, isNavigationBarHidden: Bool = false, hidesBackButton: Bool = false) -> T {
        let name = storyboardName.name
        let identifier = storyboardName.identifier
        let storyboard = UIStoryboard(name: name, bundle: nil)
        var viewController: T?
        if let identifier = identifier {
            viewController = storyboard.instantiateViewController(withIdentifier: identifier) as? T
        } else {
            viewController = storyboard.instantiateInitialViewController() as? T
        }
        guard let returnable = viewController else {
            preconditionFailure("Couldn't load initial view controller for " + name)
        }
        returnable.configureNavigationBar(isNavigationBarHidden: isNavigationBarHidden, hidesBackButton: hidesBackButton)
        return returnable
    }
}
