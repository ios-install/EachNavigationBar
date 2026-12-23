// 
//  UIViewController+Swizzling.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2018/11/22
//  Copyright © 2018年 Pircate. All rights reserved.
//

import UIKit

infix operator <=>

extension UIViewController {
    
    static let methodSwizzling: Void = {
        #selector(viewDidLoad) <=> #selector(navigation_viewDidLoad)
        #selector(viewWillAppear(_:)) <=> #selector(navigation_viewWillAppear(_:))
        #selector(setNeedsStatusBarAppearanceUpdate) <=> #selector(navigation_setNeedsStatusBarAppearanceUpdate)
        #selector(viewDidLayoutSubviews) <=> #selector(navigation_viewDidLayoutSubviews)
        if #available(iOS 11.0, *) {
            #selector(viewSafeAreaInsetsDidChange) <=> #selector(navigation_viewSafeAreaInsetsDidChange)
        }
    }()
    
    private var isNavigationBarEnabled: Bool {
        guard let navigationController = navigationController,
              navigationController.navigation.configuration.isEnabled,
              navigationController.viewControllers.contains(self) else {
            return false
        }
        
        return true
    }
    
    @objc private func navigation_viewDidLoad() {
        navigation_viewDidLoad()
        
        guard isNavigationBarEnabled else { return }
        
        setupNavigationBarWhenViewDidLoad()
        
        if let tableViewController = self as? UITableViewController {
            tableViewController.observeContentOffset()
        }
    }
    
    @objc private func navigation_viewWillAppear(_ animated: Bool) {
        navigation_viewWillAppear(animated)
        
        guard isNavigationBarEnabled else { return }
        
        updateNavigationBarWhenViewWillAppear()
    }
    
    @objc private func navigation_setNeedsStatusBarAppearanceUpdate() {
        navigation_setNeedsStatusBarAppearanceUpdate()
        
        guard isNavigationBarEnabled else { return }
        
        adjustsNavigationBarLayout()
    }
    
    @objc private func navigation_viewDidLayoutSubviews() {
        navigation_viewDidLayoutSubviews()
        
        guard isNavigationBarEnabled else { return }
        
        _navigationBar.adjustsLayout()
        adjustsSafeAreaInsets()
        view.bringSubviewToFront(_navigationBar)
    }
    
    @available(iOS 11.0, *)
    @objc private func navigation_viewSafeAreaInsetsDidChange() {
        navigation_viewSafeAreaInsetsDidChange()
        
        guard isNavigationBarEnabled else { return }
        
        _navigationBar.adjustsLayout()
        adjustsSafeAreaInsets()
    }
}

private extension Selector {
    
    static func <=> (left: Selector, right: Selector) {
        if let originalMethod = class_getInstanceMethod(UIViewController.self, left),
            let swizzledMethod = class_getInstanceMethod(UIViewController.self, right) {
            method_exchangeImplementations(originalMethod, swizzledMethod)
        }
    }
}
