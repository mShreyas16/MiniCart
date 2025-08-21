//
//  ViewController.swift
//  MiniCart
//
//  Created by Shreyas Mandhare on 21/08/25.
//

import Foundation
import UIKit
import SwiftUI
import Combine

class LoginViewController: UIViewController {
    
    var viewModel = AuthenticationService()
    private var subscriptions : Set<AnyCancellable> = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        let hostingViewController = UIHostingController(rootView: AuthenticationView()  .environmentObject(viewModel))
        addChild(hostingViewController)
        hostingViewController.view.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(hostingViewController.view)
        
        NSLayoutConstraint.activate([
            hostingViewController.view.topAnchor.constraint(equalTo: self.view.topAnchor),
            hostingViewController.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            hostingViewController.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            hostingViewController.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
        
        hostingViewController.didMove(toParent: self)
        subscribeToPublishers()
        
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    
    func subscribeToPublishers() {
        viewModel.$isAuthenticated
            .sink(receiveValue: { isAuth in
                if isAuth {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "DashboardViewController") as! DashboardViewController
                    vc.authserviceObject = self.viewModel
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            })
            .store(in: &subscriptions)
        
        
    }
    
    
}





