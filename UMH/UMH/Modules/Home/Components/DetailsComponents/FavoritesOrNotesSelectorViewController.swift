//
//  FavoritesOrNotesSelectorViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import UIKit

class FavoritesOrNotesSelectorViewController: UIViewController {
    
    @IBOutlet weak var navigationBarMain: UINavigationBar!
    @IBOutlet weak var helpButton: UIButton!
    @IBOutlet weak var mainStack: UIStackView!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var favoritesOutlet: UIButton!
    @IBOutlet weak var notesOutlet: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func helpAction(_ sender: Any) {
        navigationbarOptions()
    }
    
    @IBAction func favoritesAction(_ sender: Any) {
        
    }
    
    @IBAction func notesAction(_ sender: Any) {
        
    }
}

extension FavoritesOrNotesSelectorViewController {
    private func setupUI() {
        navigationBarMain.setBackgroundImage(UIImage(), for: .default)
        navigationBarMain.shadowImage = UIImage()
        navigationBarMain.isTranslucent = true
        navigationBarMain.backgroundColor = .clear
    }
    
    private func navigationbarOptions() {
        let profileMainHelpOptionsVC = ViewControllerFactory.profileMainHelpOptions
        addChild(profileMainHelpOptionsVC)
        profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        self.view.addSubview(profileMainHelpOptionsVC.view)
        profileMainHelpOptionsVC.didMove(toParent: self)
        let swipeUpGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeUp(_:)))
        swipeUpGesture.direction = .up
        profileMainHelpOptionsVC.view.addGestureRecognizer(swipeUpGesture)
        UIView.animate(withDuration: 0.5, animations: {
            profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height)
        })
    }
    
    @objc func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard let swipedView = gesture.view else { return }
        UIView.animate(withDuration: 0.5, animations: {
            swipedView.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        }, completion: { _ in
            swipedView.removeFromSuperview()
        })
    }

}
