import UIKit

/// Added to sunniekapar/tabs: moves the pages the way the lens moves. The new page pushes the
/// old one out, edge to edge, so there is never a seam or a double exposure between them.
/// With Reduce Motion they cross-fade instead.
@available(iOS 26.0, *)
final class TabsSlide: NSObject, UITabBarControllerDelegate, UIViewControllerAnimatedTransitioning {
    private var running: UIViewPropertyAnimator?
    private var forward = true

    /// Jumps to the end, so a quick second tap is never kept waiting or dropped.
    func finish() {
        guard let running, running.state == .active else { return }
        running.stopAnimation(false)
        running.finishAnimation(at: .end)
    }

    func tabBarController(_ controller: UITabBarController, animationControllerForTransitionFrom from: UIViewController,
                          to: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        let order = controller.tabs.map(\.viewController)
        guard let start = order.firstIndex(where: { $0 === from }), let end = order.firstIndex(where: { $0 === to }) else { return nil }
        forward = end > start
        return self
    }

    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.38 }

    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        guard let from = context.view(forKey: .from), let to = context.view(forKey: .to),
              let arriving = context.viewController(forKey: .to) else { return context.completeTransition(true) }
        let still = UIAccessibility.isReduceMotionEnabled
        let side: CGFloat = forward ? 1 : -1
        to.frame = context.finalFrame(for: arriving)
        context.containerView.addSubview(to)
        to.layoutIfNeeded()
        // A page may draw past its edges (the category row does), so keep each on its own side.
        let clipped = (from.clipsToBounds, to.clipsToBounds)
        from.clipsToBounds = true
        to.clipsToBounds = true
        let distance = context.containerView.bounds.width * side
        if still { to.alpha = 0 } else { to.transform = CGAffineTransform(translationX: distance, y: 0) }

        let move = UISpringTimingParameters(duration: transitionDuration(using: context), bounce: 0)
        let animator = UIViewPropertyAnimator(duration: 0, timingParameters: move)
        animator.addAnimations {
            to.alpha = 1
            to.transform = .identity
            if !still { from.transform = CGAffineTransform(translationX: -distance, y: 0) }
        }
        animator.addCompletion { [weak self] _ in
            from.transform = .identity
            to.transform = .identity
            to.alpha = 1
            (from.clipsToBounds, to.clipsToBounds) = clipped
            self?.running = nil
            context.completeTransition(true)
        }
        running = animator
        animator.startAnimation()
    }
}
