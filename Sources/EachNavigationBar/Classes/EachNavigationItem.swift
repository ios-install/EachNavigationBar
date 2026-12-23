// 
//  EachNavigationItem.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2019/12/18.
//  Copyright © 2019年 Pircate. All rights reserved.
//

import UIKit

class EachNavigationItem: UINavigationItem {
    
    /// 记录修改过的属性
    var changed: Set<PartialKeyPath<UINavigationItem>> = []
    
    private weak var viewController: UIViewController?
    weak var navigationBar: EachNavigationBar?
    
    convenience init(viewController: UIViewController?) {
        self.init()
        self.changed = []
        self.viewController = viewController
    }
    
    override var title: String? {
        didSet { viewController?.navigationItem.title = title }
    }
    
    override var titleView: UIView? {
        didSet {
            changed.insert(\.titleView)
        }
    }
    
    override var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode {
        get { super.largeTitleDisplayMode }
        set {
            super.largeTitleDisplayMode = newValue
            
            viewController?.navigationItem.largeTitleDisplayMode = newValue
            
            changed.insert(\.largeTitleDisplayMode)
        }
    }
    
    override var leftBarButtonItem: UIBarButtonItem? {
        didSet {
            changed.insert(\.leftBarButtonItem)
            navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
        }
    }
    
    override var leftBarButtonItems: [UIBarButtonItem]? {
        didSet {
            changed.insert(\.leftBarButtonItems)
            navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
        }
    }
    
    override var rightBarButtonItem: UIBarButtonItem? {
        didSet {
            changed.insert(\.rightBarButtonItem)
            navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
        }
    }
    
    override var rightBarButtonItems: [UIBarButtonItem]? {
        didSet {
            changed.insert(\.rightBarButtonItems)
            navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
        }
    }
    
    override func setLeftBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        super.setLeftBarButton(item, animated: animated)
        changed.insert(\.leftBarButtonItem)
        navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
    }
    
    override func setLeftBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        super.setLeftBarButtonItems(items, animated: animated)
        changed.insert(\.leftBarButtonItems)
        navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
    }
    
    override func setRightBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        super.setRightBarButton(item, animated: animated)
        changed.insert(\.rightBarButtonItem)
        navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
    }
    
    override func setRightBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        super.setRightBarButtonItems(items, animated: animated)
        changed.insert(\.rightBarButtonItems)
        navigationBar?.syncBarButtonSharedBackgroundIfNeeded()
    }
}
