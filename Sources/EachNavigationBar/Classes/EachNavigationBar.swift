//
//  EachNavigationBar.swift
//  EachNavigationBar
//
//  Created by Pircate(gao497868860@gmail.com) on 2018/3/28.
//  Copyright © 2018年 Pircate. All rights reserved.
//

import UIKit

open class EachNavigationBar: UINavigationBar {
    /// 记录修改过的属性
    var changed: Set<PartialKeyPath<EachNavigationBar>> = []
    
    /// automatically adjusts position when view layout
    open var automaticallyAdjustsPosition: Bool = true
    
    open override var barStyle: UIBarStyle {
        willSet {
            changed.insert(\.barStyle)
        }
    }
    
    /// Additional height for the navigation bar.
    open var additionalHeight: CGFloat = 0 {
        willSet {
            changed.insert(\.additionalHeight)
        }
        didSet {
            frame.size.height = barHeight + _additionalHeight
            viewController?.adjustsSafeAreaInsets()
        }
    }
    
    /// Hides shadow image
    open var isShadowHidden: Bool = false {
        willSet {
            changed.insert(\.isShadowHidden)
        }
        didSet {
            guard let background = barBackgroundView else { return }
            background.clipsToBounds = isShadowHidden
        }
    }
    
    open var statusBarStyle: UIStatusBarStyle = .default {
        willSet {
            changed.insert(\.statusBarStyle)
        }
        didSet {
            superNavigationBar?.barStyle = superBarStyle
        }
    }
    
    /// Bar button item to use for the back button in the child navigation item.
    open var backBarButtonItem: BackBarButtonItem? {
        willSet {
            changed.insert(\.backBarButtonItem)
        }
        didSet {
            backBarButtonItem?.navigationController = viewController?.navigationController
            
            viewController?._navigationItem.leftBarButtonItem = backBarButtonItem
        }
    }
    
    /// Padding of navigation bar content view.
    open var layoutPaddings: UIEdgeInsets {
        get { _layoutPaddings }
        set {
            _layoutPaddings = newValue
            changed.insert(\.layoutPaddings)
        }
    }
    
    /// Additional view at the bottom of the navigation bar
    open var additionalView: UIView? {
        didSet {
            guard let additionalView = additionalView else {
                oldValue?.removeFromSuperview()
                return
            }
            
            setupAdditionalView(additionalView)
        }
    }
    
    open var shadow: Shadow = .none {
        willSet { changed.insert(\.shadow) }
        didSet { layer.apply(shadow) }
    }
    
    @available(iOS 13.0, *)
    private var appearance: UINavigationBarAppearance {
        if let _appearance = _appearance as? UINavigationBarAppearance {
            return _appearance
        }
        
        let appearance = UINavigationBarAppearance()
        
        appearance.backgroundColor = self.barTintColor
        appearance.titleTextAttributes = self.titleTextAttributes ?? [:]
        appearance.largeTitleTextAttributes = self.largeTitleTextAttributes ?? [:]
        
        _appearance = appearance
        
        return appearance
    }
    
    private var _appearance: Any?
    
    private var _alpha: CGFloat = 1
    
    private var _layoutPaddings: UIEdgeInsets = .barLayoutPaddings
    
    private var _contentView: UIView?
    
    private weak var viewController: UIViewController?
    
    private lazy var positioningProxy: BarPositioningProxy = {
        let proxy = BarPositioningProxy()
        proxy.bar = self
        return proxy
    }()
    
    public convenience init(viewController: UIViewController) {
        self.init()
        self.viewController = viewController
        if self.delegate == nil {
            self.delegate = positioningProxy
        }
        setItems([viewController._navigationItem], animated: false)
    }
    
    open override func layoutSubviews() {
        super.layoutSubviews()
        
        _layoutSubviews()
    }
}

// MARK: - override
extension EachNavigationBar {
    
    open override var isHidden: Bool {
        willSet {
            changed.insert(\.isHidden)
        }
        didSet {
            viewController?.adjustsSafeAreaInsets()
        }
    }
    
    open override var isTranslucent: Bool {
        willSet {
            changed.insert(\.isTranslucent)
        }
        didSet {
            guard #available(iOS 13.0, *), !isTranslucent else { return }
            
            appearance.backgroundEffect = nil
            updateAppearance(appearance)
        }
    }
    
    open override var alpha: CGFloat {
        get { return super.alpha }
        set {
            _alpha = newValue
            
            layer.shadowOpacity = newValue < 1 ? 0 : shadow.opacity
            
            if let background = barBackgroundView {
                background.alpha = newValue
            }
            
            changed.insert(\.alpha)
        }
    }
    
    open override var tintColor: UIColor! {
        willSet {
            changed.insert(\.tintColor)
        }
    }
    
    open override var barTintColor: UIColor? {
        willSet {
            changed.insert(\.barTintColor)
        }
        didSet {
            guard #available(iOS 13.0, *) else { return }
            
            appearance.backgroundColor = barTintColor
            updateAppearance(appearance)
        }
    }
    
    /// map to barTintColor
    open override var backgroundColor: UIColor? {
        get { return super.backgroundColor }
        set { barTintColor = newValue }
    }
    
    open override var shadowImage: UIImage? {
        willSet {
            changed.insert(\.shadowImage)
        }
        didSet {
            guard #available(iOS 13.0, *) else { return }
            
            appearance.shadowImage = shadowImage
            updateAppearance(appearance)
        }
    }
    
    open override var titleTextAttributes: [NSAttributedString.Key : Any]? {
        willSet {
            changed.insert(\.titleTextAttributes)
        }
        didSet {
            guard #available(iOS 13.0, *) else { return }
            
            appearance.titleTextAttributes = titleTextAttributes ?? [:]
            updateAppearance(appearance)
        }
    }
    
    open override var prefersLargeTitles: Bool {
        get { return super.prefersLargeTitles }
        set {
            super.prefersLargeTitles = newValue
            
            superNavigationBar?.prefersLargeTitles = newValue
            
            changed.insert(\.prefersLargeTitles)
            
            guard #available(iOS 13.0, *) else { return }
            
            updateAppearance(appearance)
        }
    }
    
    open override var largeTitleTextAttributes: [NSAttributedString.Key : Any]? {
        get { return super.largeTitleTextAttributes }
        set {
            super.largeTitleTextAttributes = newValue
            
            viewController?.navigationItem.title = viewController?._navigationItem.title
            superNavigationBar?.largeTitleTextAttributes = newValue
            
            changed.insert(\.largeTitleTextAttributes)
            
            guard #available(iOS 13.0, *) else { return }
            
            appearance.largeTitleTextAttributes = newValue ?? [:]
            updateAppearance(appearance)
        }
    }
    
    open override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if super.point(inside: point, with: event) { return true }
        
        return additionalView?.frame.contains(point) ?? false
    }
    
    open override func setBackgroundImage(
        _ backgroundImage: UIImage?,
        for barPosition: UIBarPosition,
        barMetrics: UIBarMetrics
    ) {
        if #available(iOS 26.0, *), backgroundImage == nil {
            appearance.backgroundImage = nil
            updateAppearance(appearance)
            return
        }
        
        super.setBackgroundImage(backgroundImage, for: barPosition, barMetrics: barMetrics)
        
        guard #available(iOS 13.0, *) else { return }
        
        appearance.backgroundImage = backgroundImage
        updateAppearance(appearance)
    }
}

extension EachNavigationBar {
    
    var superBarStyle: UIBarStyle {
        return statusBarStyle == .lightContent ? .black : .default
    }
    
    var _additionalHeight: CGFloat {
        guard !isLargeTitleShown else {
            return 0
        }
        
        return additionalHeight
    }
    
    var barMinY: CGFloat {
        if isNonFullScreenModal {
            return 0
        }
        
        let superMinY = superNavigationBar?.frame.minY ?? 0
        
        if #available(iOS 13.0, *) {
            let resolvedWindow = window
                ?? viewController?.viewIfLoaded?.window
                ?? superNavigationBar?.window
                ?? UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap(\.windows)
                    .first(where: { $0.isKeyWindow && $0.windowLevel == .normal })
                ?? UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap(\.windows)
                    .first(where: \.isKeyWindow)
            let statusTop = resolvedWindow?.windowScene?.statusBarManager?.statusBarFrame.maxY ?? 0
            let safeTop = resolvedWindow?.safeAreaInsets.top ?? 0
            return max(superMinY, max(statusTop, safeTop))
        } else {
            return max(superMinY, UIApplication.shared.statusBarFrame.maxY)
        }
    }

    var isNonFullScreenModal: Bool {
        guard let vc = viewController else { return false }
        var rootCandidate: UIViewController = vc
        while let parent = rootCandidate.parent {
            rootCandidate = parent
        }
        guard rootCandidate.presentingViewController != nil else {
            return false
        }
        switch rootCandidate.modalPresentationStyle {
        case .fullScreen, .overFullScreen, .currentContext, .overCurrentContext:
            return false
        default:
            if let win = rootCandidate.viewIfLoaded?.window {
                let frameInWin = rootCandidate.view.convert(rootCandidate.view.bounds, to: win)
                if frameInWin.minY <= 0.5 && abs(frameInWin.height - win.bounds.height) <= 1.0 {
                    return false
                }
            }
            return true
        }
    }

    var resolvedStandardHeight: CGFloat {
        var baseHeight = superNavigationBar?.frame.height ?? .navigationBarHeight
        if #available(iOS 26.0, *) {
            var contentBottom: CGFloat = 0
            if let cv = contentView {
                contentBottom = max(0, cv.frame.height)
                if !isLargeTitleShown && additionalHeight == 0 {
                    contentBottom = max(contentBottom, cv.frame.maxY)
                }
                for sub in cv.subviews where !sub.isHidden && sub.alpha > 0.01 {
                    contentBottom = max(contentBottom, sub.frame.maxY)
                }
            }
            let fitWidth = bounds.width > 0
                ? bounds.width
                : (superNavigationBar?.frame.width ?? UIScreen.main.bounds.width)
            let fittedHeight = sizeThatFits(
                CGSize(width: fitWidth, height: .greatestFiniteMagnitude)
            ).height
            if isLargeTitleShown || fittedHeight <= 68.0 {
                baseHeight = max(baseHeight, fittedHeight)
            }
            baseHeight = max(baseHeight, contentBottom)
            if traitCollection.verticalSizeClass != .compact {
                baseHeight = max(54.0, baseHeight)
            }
        }
        return baseHeight
    }

    var restingVisualMaxY: CGFloat {
        let topY: CGFloat
        if automaticallyAdjustsPosition {
            topY = isNonFullScreenModal ? (superNavigationBar?.frame.minY ?? 0) : barMinY
        } else {
            topY = isNonFullScreenModal ? 0 : barMinY
        }
        let barH = frame.height > 0 ? frame.height : (resolvedStandardHeight + _additionalHeight)
        return topY + barH
    }
    
    func adjustsLayout() {
        guard let navigationBar = superNavigationBar else { return }
        
        var targetFrame = frame
        if automaticallyAdjustsPosition {
            targetFrame = navigationBar.frame
            // 针对非全屏模态弹出的页面（如 pageSheet），不去增加状态栏高度
            if !isNonFullScreenModal {
                targetFrame.origin.y = barMinY
            }
        } else {
            targetFrame.size = navigationBar.frame.size
        }
        
        targetFrame.size.height = resolvedStandardHeight + _additionalHeight
        
        if abs(frame.origin.x - targetFrame.origin.x) > 0.5
            || abs(frame.origin.y - targetFrame.origin.y) > 0.5
            || abs(frame.size.width - targetFrame.size.width) > 0.5
            || abs(frame.size.height - targetFrame.size.height) > 0.5 {
            frame = targetFrame
        }
    }
}

// MARK: - private
private extension EachNavigationBar {
    
    var superNavigationBar: UINavigationBar? {
        return viewController?.navigationController?.navigationBar
    }
    
    var contentView: UIView? {
        if let contentView = _contentView { return contentView }
        
        _contentView = subviews.first {
            String(describing: $0.classForCoder) == "_UINavigationBarContentView"
        }
        
        return _contentView
    }
    
    var isLargeTitleShown: Bool {
        return prefersLargeTitles && viewController?._navigationItem.largeTitleDisplayMode != .never
    }
    
    var barHeight: CGFloat {
        resolvedStandardHeight
    }
    
    var barBackgroundView: UIView? {
        guard let first = subviews.first,
              String(describing: first.classForCoder).contains("Background") else {
            return nil
        }
        return first
    }

    func _layoutSubviews() {
        if let background = barBackgroundView {
            background.alpha = _alpha
            background.clipsToBounds = isShadowHidden
            background.frame = CGRect(
                x: 0,
                y: -barMinY,
                width: bounds.width,
                height: bounds.height + barMinY
            )
        }
        
        adjustsLayoutMargins()
    }
    
    func adjustsLayoutMargins() {
        layoutMargins = .barLayoutMargins
        
        guard let contentView = contentView else { return }
        
        if #available(iOS 26.0, *) {
            let standardH = resolvedStandardHeight
            let needsVerticalCenter = !isLargeTitleShown
                && contentView.frame.height > 0
                && contentView.frame.height < standardH - 1.0
            if layoutPaddings == .barLayoutPaddings && additionalHeight == 0 && !needsVerticalCenter {
                return
            }
            let targetY: CGFloat
            if isLargeTitleShown {
                targetY = contentView.frame.origin.y
            } else if needsVerticalCenter {
                targetY = floor((standardH - contentView.frame.height) * 0.5) + additionalHeight
            } else {
                targetY = max(contentView.frame.origin.y, additionalHeight)
            }
            let targetX = layoutPaddings == .barLayoutPaddings
                ? contentView.frame.origin.x
                : (layoutPaddings.left - layoutMargins.left)
            let targetWidth = layoutPaddings == .barLayoutPaddings
                ? contentView.frame.width
                : (bounds.width
                    - layoutPaddings.left
                    - layoutPaddings.right
                    + layoutMargins.left
                    + layoutMargins.right)
            contentView.frame = CGRect(
                x: targetX,
                y: targetY,
                width: targetWidth,
                height: contentView.frame.height
            )
        } else if #available(iOS 13.0, *) {
            contentView.frame = CGRect(
                x: layoutPaddings.left - layoutMargins.left,
                y: isLargeTitleShown ? 0 : additionalHeight,
                width: layoutMargins.left
                    + layoutMargins.right
                    - layoutPaddings.left
                    - layoutPaddings.right
                    + contentView.frame.width,
                height: contentView.frame.height
            )
        } else {
            contentView.frame.origin.y = isLargeTitleShown ? 0 : additionalHeight
            contentView.layoutMargins = layoutPaddings
        }
    }
    
    func setupAdditionalView(_ additionalView: UIView) {
        addSubview(additionalView)
        additionalView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            additionalView.topAnchor.constraint(equalTo: bottomAnchor),
            additionalView.leftAnchor.constraint(equalTo: leftAnchor),
            additionalView.widthAnchor.constraint(equalTo: widthAnchor),
            additionalView.heightAnchor.constraint(equalToConstant: additionalView.frame.height)
        ])
    }
    
    @available(iOS 13.0, *)
    func updateAppearance(_ appearance: UINavigationBarAppearance) {
        self.standardAppearance = appearance
        self.compactAppearance = appearance
        if #available(iOS 26.0, *),
           isTranslucent,
           barTintColor == nil,
           appearance.backgroundImage == nil,
           shadowImage == nil {
            self.scrollEdgeAppearance = nil
        } else {
            self.scrollEdgeAppearance = appearance
        }
    }
}

private final class BarPositioningProxy: NSObject, UINavigationBarDelegate {
    weak var bar: EachNavigationBar?
    
    func position(for bar: UIBarPositioning) -> UIBarPosition {
        guard let eachBar = self.bar else { return .topAttached }
        return eachBar.isNonFullScreenModal ? .top : .topAttached
    }
}
