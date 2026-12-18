// 
//  UINavigationController+EachNavigationBar.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2018/10/27
//  Copyright © 2018年 Pircate. All rights reserved.
//

import UIKit

extension UINavigationController {
    
    open override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        
        guard _configuration.isEnabled else { return }
        
        sendNavigationBarToBack()
        
        guard let bar = topViewController?._navigationBar else { return }
        
        isNavigationBarHidden = false
        navigationBar.isHidden = bar.isHidden
        
        bar.adjustsLayout()
        
        topViewController?.adjustsSafeAreaInsets()
    }
    
    open override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        guard _configuration.isEnabled else { return }
        
        topViewController?._navigationBar.adjustsLayout()
        topViewController?.adjustsSafeAreaInsets()
    }
    
    func sendNavigationBarToBack() {
        navigationBar.tintColor = UIColor.clear
        if #available(iOS 26.0, *) {
            // iOS 26+ Liquid Glass 下不再对系统底层 navigationBar 调用旧版 `setBackgroundImage(UIImage(), for: .default)`，
            // 避免 UIKit 将底层栏降级回 44pt 高度导致页面 safeAreaInsets.top 比可见的 Liquid Glass 导航栏（54pt+）少算一截。
            if navigationBar.alpha != 0 || navigationBar.isUserInteractionEnabled {
                let transparentAppearance = UINavigationBarAppearance()
                transparentAppearance.configureWithTransparentBackground()
                navigationBar.standardAppearance = transparentAppearance
                navigationBar.scrollEdgeAppearance = transparentAppearance
                navigationBar.compactAppearance = transparentAppearance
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
