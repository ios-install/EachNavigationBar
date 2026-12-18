// 
//  UINavigationController+EachNavigationBar.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2018/10/27
//  Copyright © 2018年 Pircate. All rights reserved.
//

import UIKit

extension UINavigationController {
    
    static let navMethodSwizzling: Void = {
        swizzleNavigationMethod(
            on: UINavigationController.self,
            original: #selector(UINavigationController.viewWillLayoutSubviews),
            swizzled: #selector(UINavigationController.each_nav_viewWillLayoutSubviews)
        )
        swizzleNavigationMethod(
            on: UINavigationController.self,
            original: #selector(UINavigationController.viewDidLayoutSubviews),
            swizzled: #selector(UINavigationController.each_nav_viewDidLayoutSubviews)
        )
    }()
    
    @objc private func each_nav_viewWillLayoutSubviews() {
        each_nav_viewWillLayoutSubviews()
        
        guard _configuration.isEnabled else { return }
        
        sendNavigationBarToBack()
        
        guard let bar = topViewController?._navigationBar else { return }
        
        isNavigationBarHidden = false
        navigationBar.isHidden = bar.isHidden
        
        bar.adjustsLayout()
        
        topViewController?.adjustsSafeAreaInsets()
    }
    
    @objc private func each_nav_viewDidLayoutSubviews() {
        each_nav_viewDidLayoutSubviews()
        
        guard _configuration.isEnabled else { return }
        
        topViewController?._navigationBar.adjustsLayout()
        topViewController?.adjustsSafeAreaInsets()
    }
    
    func sendNavigationBarToBack() {
        navigationBar.tintColor = UIColor.clear
        if #available(iOS 26.0, *) {
            // iOS 26+ Liquid Glass 下保留底层系统栏原生 Appearance，仅将其设为全透明并禁用交互，
            // 让 UIKit 原生 viewWillLayoutSubviews 计算出真实的 iOS 26/27 导航栏高度（54pt+）与灵动岛安全区（总计约 116pt）。
            if navigationBar.alpha != 0 || navigationBar.isUserInteractionEnabled {
                let empty = UIImage()
                navigationBar.backIndicatorImage = empty
                navigationBar.backIndicatorTransitionMaskImage = empty
                navigationBar.alpha = 0
                navigationBar.isUserInteractionEnabled = false
            }
        } else if navigationBar.shadowImage == nil {
            let image = UIImage()
            navigationBar.setBackgroundImage(image, for: .default)
            navigationBar.shadowImage = image
            navigationBar.backIndicatorImage = image
            navigationBar.backIndicatorTransitionMaskImage = image
        }
        view.sendSubviewToBack(navigationBar)
    }
}

func swizzleNavigationMethod(on cls: AnyClass, original: Selector, swizzled: Selector) {
    guard let originalMethod = class_getInstanceMethod(cls, original),
          let swizzledMethod = class_getInstanceMethod(cls, swizzled) else {
        return
    }
    let didAdd = class_addMethod(
        cls,
        original,
        method_getImplementation(swizzledMethod),
        method_getTypeEncoding(swizzledMethod)
    )
    if didAdd {
        class_replaceMethod(
            cls,
            swizzled,
            method_getImplementation(originalMethod),
            method_getTypeEncoding(originalMethod)
        )
    } else {
        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
}
