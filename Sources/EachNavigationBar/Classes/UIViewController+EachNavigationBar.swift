//
//  UIViewController+EachNavigationBar.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2018/3/26.
//  Copyright © 2018年 Pircate. All rights reserved.
//

import UIKit

public extension UIViewController {
    
    func adjustsNavigationBarLayout() {
        _navigationBar.adjustsLayout()
        _navigationBar.setNeedsLayout()
    }
    
    @objc
    func adjustsNavigationBarConfiguration() {
        guard let navigationController = navigationController else { return }
        _navigationItem.update(navigationController._configuration)
        _navigationBar.update(navigationController._configuration)
    }
}

public extension UINavigationController {
    
    @objc
    override func adjustsNavigationBarConfiguration() {
        viewControllers.forEach {
            $0.adjustsNavigationBarConfiguration()
        }
    }
}

extension UIViewController {

    func setupNavigationBarWhenViewDidLoad() {
        guard let navigationController = navigationController else { return }
        
        navigationController.sendNavigationBarToBack()
        view.addSubview(_navigationBar)
        
        _navigationItem.update(navigationController._configuration)
        _navigationBar.update(navigationController._configuration)
        if #available(iOS 11.0, *) {
            navigationItem.largeTitleDisplayMode = _navigationItem.largeTitleDisplayMode
        }
        _navigationBar.adjustsLayout()
        adjustsSafeAreaInsets()
        syncFromSystemNavigationItemIfNeeded()
        
        let viewControllers = navigationController.viewControllers
        
        guard viewControllers.count > 1 else { return }
        
        guard _navigationItem.leftBarButtonItem == nil
                && (_navigationItem.leftBarButtonItems?.isEmpty ?? true) else {
            return
        }
        
        guard let backItem = navigationController._configuration.backItem else {
            _navigationBar.backBarButtonItem = buildBackBarButtonItem(viewControllers)
            _navigationBar.syncBarButtonSharedBackgroundIfNeeded()
            return
        }
        
        _navigationBar.backBarButtonItem = BackBarButtonItem(from: backItem)
        _navigationBar.syncBarButtonSharedBackgroundIfNeeded()
    }
    
    func syncFromSystemNavigationItemIfNeeded() {
        let savedChanged = _navigationItem.changed
        if (_navigationItem.title == nil || _navigationItem.title?.isEmpty == true),
           let sysTitle = navigationItem.title, !sysTitle.isEmpty {
            _navigationItem.title = sysTitle
        }
        if !savedChanged.contains(\.titleView),
           _navigationItem.titleView == nil,
           let sysTitleView = navigationItem.titleView {
            navigationItem.titleView = nil
            _navigationItem.titleView = sysTitleView
        }
        if !savedChanged.contains(\.rightBarButtonItem),
           !savedChanged.contains(\.rightBarButtonItems),
           _navigationItem.rightBarButtonItem == nil,
           (_navigationItem.rightBarButtonItems?.isEmpty ?? true),
           let sysRight = navigationItem.rightBarButtonItems, !sysRight.isEmpty {
            navigationItem.rightBarButtonItems = nil
            _navigationItem.rightBarButtonItems = sysRight
        }
        if !savedChanged.contains(\.leftBarButtonItem),
           !savedChanged.contains(\.leftBarButtonItems),
           _navigationItem.leftBarButtonItem == nil,
           (_navigationItem.leftBarButtonItems?.isEmpty ?? true),
           let sysLeft = navigationItem.leftBarButtonItems, !sysLeft.isEmpty {
            navigationItem.leftBarButtonItems = nil
            _navigationItem.leftBarButtonItems = sysLeft
        }
        _navigationItem.changed = savedChanged
        _navigationBar.syncBarButtonSharedBackgroundIfNeeded()
    }
    
    func updateNavigationBarWhenViewWillAppear() {
        syncFromSystemNavigationItemIfNeeded()
        guard let navigationBar = navigationController?.navigationBar else { return }
        navigationBar.barStyle = _navigationBar.superBarStyle
        navigationBar.isHidden = _navigationBar.isHidden
        adjustsSafeAreaInsets()
        navigationItem.title = _navigationItem.title
        navigationItem.largeTitleDisplayMode = _navigationItem.largeTitleDisplayMode
        navigationBar.prefersLargeTitles = _navigationBar.prefersLargeTitles
        navigationBar.largeTitleTextAttributes = _navigationBar.largeTitleTextAttributes
        view.bringSubviewToFront(_navigationBar)
        navigationController?.setNeedsStatusBarAppearanceUpdate()
    }
    
    func adjustsSafeAreaInsets() {
        let extraViewHeight = _navigationBar.additionalView?.frame.height ?? 0
        guard let navigationController = navigationController else {
            additionalSafeAreaInsets.top = _navigationBar.isHidden
                ? 0
                : _navigationBar._additionalHeight + extraViewHeight
            return
        }

        let currentSystemSafeTop = max(0, view.safeAreaInsets.top - additionalSafeAreaInsets.top)
        let navContainerSafeTop = navigationController.view.safeAreaInsets.top
        let navSystemBarMaxY = max(navContainerSafeTop, navigationController.navigationBar.frame.maxY)
        let effectiveBaseSafeTop = currentSystemSafeTop > 0 ? currentSystemSafeTop : navSystemBarMaxY

        let targetAdditionalTop: CGFloat
        if _navigationBar.isHidden {
            // 隐藏导航栏时仅抵消系统底层导航栏占据的高度，保留顶部状态栏/灵动岛安全区，且基于不变量幂等计算，彻底消除多次布局时的跳变
            if effectiveBaseSafeTop > navContainerSafeTop {
                targetAdditionalTop = navContainerSafeTop - effectiveBaseSafeTop
            } else {
                targetAdditionalTop = 0
            }
        } else {
            let desiredSafeTop = _navigationBar.restingVisualMaxY + extraViewHeight
            targetAdditionalTop = max(
                _navigationBar._additionalHeight + extraViewHeight,
                desiredSafeTop - effectiveBaseSafeTop
            )
        }

        if abs(additionalSafeAreaInsets.top - targetAdditionalTop) > 0.5 {
            additionalSafeAreaInsets.top = targetAdditionalTop
        }
    }
}

private extension UIViewController {
    
    func buildBackBarButtonItem(_ viewControllers: [UIViewController]) -> BackBarButtonItem {
        let count = viewControllers.count
        
        let backButton = UIButton(type: .system)
        let image = UIImage(named: "navigation_back_default", in: Bundle.current, compatibleWith: nil)
        backButton.setImage(image, for: .normal)
        
        if let title = viewControllers[count - 2]._navigationItem.title {
            let maxWidth = min(UIScreen.main.bounds.width, UIScreen.main.bounds.height) / 3
            let width = (title as NSString).boundingRect(
                with: CGSize(width: maxWidth, height: 20),
                options: NSStringDrawingOptions.usesFontLeading,
                attributes: [.font: UIFont.boldSystemFont(ofSize: 17)],
                context: nil
            ).size.width
            backButton.setTitle(width < maxWidth ? title : "Back", for: .normal)
        } else {
            backButton.setTitle("Back", for: .normal)
        }
        backButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        backButton.contentEdgeInsets = .init(top: 0, left: -8, bottom: 0, right: 8)
        backButton.sizeToFit()
    
        return BackBarButtonItem(style: .custom(backButton))
    }
}

private extension EachNavigationBar {
    
    func apply(_ configuration: UINavigationController.Configuration) {
        isHidden = configuration.isHidden
        alpha = configuration.alpha
        isTranslucent = configuration.isTranslucent
        barTintColor = configuration.barTintColor
        tintColor = configuration.tintColor
        
        titleTextAttributes = configuration.titleTextAttributes
        shadowImage = configuration.shadowImage
        if #available(iOS 26.0, *), configuration.background.image == nil {
            // iOS 26+ 未配置自定义背景图时不调用旧版 setBackgroundImage(nil, ...)，保留原生 Liquid Glass 尺寸与外观
        } else {
            setBackgroundImage(
                configuration.background.image,
                for: configuration.background.barPosition,
                barMetrics: configuration.background.barMetrics
            )
        }
        
        barStyle = configuration.barStyle
        statusBarStyle = configuration.statusBarStyle
        
        additionalHeight = configuration.additionalHeight
        
        isShadowHidden = configuration.isShadowHidden
        
        if let shadow = configuration.shadow {
            self.shadow = shadow
        }
        
        layoutPaddings = configuration.layoutPaddings
        prefersLargeTitles = configuration.prefersLargeTitles
        largeTitleTextAttributes = configuration.largeTitle.textAttributes
        
        // 清空修改记录
        changed.removeAll()
    }
    
    func update(_ configuration: UINavigationController.Configuration) {
        let original = changed
        
        if !changed.contains(\.isHidden) {
            isHidden = configuration.isHidden
        }
        if !changed.contains(\.alpha) {
            alpha = configuration.alpha
        }
        if !changed.contains(\.isTranslucent) {
            isTranslucent = configuration.isTranslucent
        }
        if !changed.contains(\.barTintColor) {
            barTintColor = configuration.barTintColor
        }
        if !changed.contains(\.tintColor) {
            tintColor = configuration.tintColor
        }
        if !changed.contains(\.titleTextAttributes) {
            titleTextAttributes = configuration.titleTextAttributes
        }
        if !changed.contains(\.shadowImage) {
            shadowImage = configuration.shadowImage
        }
        let backgroundImage = backgroundImage(
            for: configuration.background.barPosition,
            barMetrics: configuration.background.barMetrics
        )
        if backgroundImage == nil {
            if #available(iOS 26.0, *), configuration.background.image == nil {
                // 保持原生 Liquid Glass 外观
            } else {
                setBackgroundImage(
                    configuration.background.image,
                    for: configuration.background.barPosition,
                    barMetrics: configuration.background.barMetrics
                )
            }
        }
        if !changed.contains(\.barStyle) {
            barStyle = configuration.barStyle
        }
        if !changed.contains(\.statusBarStyle) {
            statusBarStyle = configuration.statusBarStyle
        }
        if !changed.contains(\.additionalHeight) {
            additionalHeight = configuration.additionalHeight
        }
        if !changed.contains(\.isShadowHidden) {
            isShadowHidden = configuration.isShadowHidden
        }
        if !changed.contains(\.shadow) {
            if let shadow = configuration.shadow {
                self.shadow = shadow
            }
        }
        
        if !changed.contains(\.layoutPaddings) {
            layoutPaddings = configuration.layoutPaddings
        }
        if !changed.contains(\.prefersLargeTitles) {
            prefersLargeTitles = configuration.prefersLargeTitles
        }
        if !changed.contains(\.largeTitleTextAttributes) {
            largeTitleTextAttributes = configuration.largeTitle.textAttributes
        }
        
        // 恢复原始记录
        changed = original
    }
}

private extension EachNavigationItem {
    
    func apply(_ configuration: UINavigationController.Configuration) {
        largeTitleDisplayMode = configuration.largeTitle.displayMode
        
        // 清空修改记录
        changed.removeAll()
    }
    
    func update(_ configuration: UINavigationController.Configuration) {
        let original = changed
        
        if !changed.contains(\.largeTitleDisplayMode) {
            largeTitleDisplayMode = configuration.largeTitle.displayMode
        }
        
        // 恢复原始记录
        changed = original
    }
}

private extension Bundle {
    
    static var current: Bundle? {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        guard let resourcePath = Bundle(for: EachNavigationBar.self).resourcePath,
              let bundle = Bundle(path: "\(resourcePath)/EachNavigationBar.bundle") else {
            return nil
        }
        return bundle
        #endif
    }
}

private extension BackBarButtonItem {
    
    convenience init(from backItem: UINavigationController.Configuration.BackItem) {
        switch backItem.style {
        case .title(let title):
            self.init(style: .title(title), tintColor: backItem.tintColor)
        case .image(let image):
            self.init(style: .image(image), tintColor: backItem.tintColor)
        }
    }
}
