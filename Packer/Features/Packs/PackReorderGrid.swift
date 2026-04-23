import SwiftUI
import UIKit

struct PackReorderGrid: UIViewRepresentable {
    let packs: [Pack]
    var topInset: CGFloat = 4
    var onSelect: (Pack) -> Void
    var onReorder: ([Pack]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = Self.makeLayout(topInset: topInset)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.clipsToBounds = false
        // Disable the 150ms touch delay so press feedback fires on touch-down.
        collectionView.delaysContentTouches = false
        collectionView.dragInteractionEnabled = true
        collectionView.dragDelegate = context.coordinator
        collectionView.dropDelegate = context.coordinator
        collectionView.delegate = context.coordinator
        collectionView.register(PackCardCell.self, forCellWithReuseIdentifier: PackCardCell.reuseID)
        context.coordinator.setUp(collectionView: collectionView)
        return collectionView
    }

    private static func makeLayout(topInset: CGFloat) -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { _, _ in
            let item = NSCollectionLayoutItem(layoutSize: .init(
                widthDimension: .fractionalWidth(0.5),
                heightDimension: .estimated(220)
            ))
            item.contentInsets = .init(top: 0, leading: 6, bottom: 0, trailing: 6)

            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: .init(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(220)),
                subitems: [item]
            )

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 12
            section.contentInsets = .init(top: topInset, leading: 18, bottom: 96, trailing: 18)
            return section
        }
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.apply(packs: packs)
    }

    final class Coordinator: NSObject, UICollectionViewDragDelegate, UICollectionViewDropDelegate, UICollectionViewDelegate {
        var parent: PackReorderGrid
        private var dataSource: UICollectionViewDiffableDataSource<Int, UUID>!
        private var packsByID: [UUID: Pack] = [:]

        init(parent: PackReorderGrid) {
            self.parent = parent
        }

        func setUp(collectionView: UICollectionView) {
            dataSource = UICollectionViewDiffableDataSource<Int, UUID>(
                collectionView: collectionView
            ) { [weak self] cv, indexPath, id in
                let cell = cv.dequeueReusableCell(withReuseIdentifier: PackCardCell.reuseID, for: indexPath) as! PackCardCell
                if let pack = self?.packsByID[id] {
                    cell.configure(with: pack)
                }
                return cell
            }

            dataSource.reorderingHandlers.canReorderItem = { _ in true }
            dataSource.reorderingHandlers.didReorder = { [weak self] transaction in
                guard let self else { return }
                let newIDs = transaction.finalSnapshot.itemIdentifiers
                let reorderedPacks = newIDs.compactMap { self.packsByID[$0] }
                self.parent.onReorder(reorderedPacks)
            }
        }

        func apply(packs: [Pack]) {
            packsByID = Dictionary(uniqueKeysWithValues: packs.map { ($0.id, $0) })
            var snapshot = NSDiffableDataSourceSnapshot<Int, UUID>()
            snapshot.appendSections([0])
            snapshot.appendItems(packs.map(\.id))
            dataSource.apply(snapshot, animatingDifferences: true)
        }

        // MARK: - UICollectionViewDragDelegate

        func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
            guard let id = dataSource.itemIdentifier(for: indexPath) else { return [] }
            let provider = NSItemProvider(object: id.uuidString as NSString)
            let dragItem = UIDragItem(itemProvider: provider)
            dragItem.localObject = id
            return [dragItem]
        }

        func collectionView(_ collectionView: UICollectionView, dragPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
            roundedPreviewParameters(for: collectionView, at: indexPath)
        }

        // MARK: - UICollectionViewDropDelegate

        func collectionView(_ collectionView: UICollectionView, canHandle session: UIDropSession) -> Bool {
            session.localDragSession != nil
        }

        func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
            UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
        }

        func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
            let destination = coordinator.destinationIndexPath
                ?? IndexPath(item: collectionView.numberOfItems(inSection: 0) - 1, section: 0)
            for item in coordinator.items {
                coordinator.drop(item.dragItem, toItemAt: destination)
            }
        }

        func collectionView(_ collectionView: UICollectionView, dropPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
            roundedPreviewParameters(for: collectionView, at: indexPath)
        }

        // MARK: - UICollectionViewDelegate

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            collectionView.deselectItem(at: indexPath, animated: true)
            guard let id = dataSource.itemIdentifier(for: indexPath),
                  let pack = packsByID[id] else { return }
            parent.onSelect(pack)
        }

        func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
            guard let cell = collectionView.cellForItem(at: indexPath) else { return }
            animatePress(on: cell, pressed: true)
        }

        func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
            guard let cell = collectionView.cellForItem(at: indexPath) else { return }
            animatePress(on: cell, pressed: false)
        }

        private func animatePress(on cell: UICollectionViewCell, pressed: Bool) {
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            let targetTransform: CGAffineTransform = (pressed && !reduceMotion)
                ? CGAffineTransform(scaleX: 0.96, y: 0.96)
                : .identity
            let targetAlpha: CGFloat = (pressed && reduceMotion) ? 0.9 : 1.0
            UIView.animate(
                withDuration: pressed ? 0.08 : 0.12,
                delay: 0,
                options: [.beginFromCurrentState, .allowUserInteraction, .curveEaseOut]
            ) {
                cell.alpha = targetAlpha
                cell.transform = targetTransform
            }
        }

        // Round the lift / drop preview to match PackCard's background.
        private func roundedPreviewParameters(for collectionView: UICollectionView, at indexPath: IndexPath) -> UIDragPreviewParameters? {
            guard let cell = collectionView.cellForItem(at: indexPath) else { return nil }
            let parameters = UIDragPreviewParameters()
            parameters.visiblePath = UIBezierPath(
                roundedRect: cell.bounds,
                cornerRadius: Constants.Shape.cornerRadius
            )
            parameters.backgroundColor = .clear
            return parameters
        }
    }
}

// Hosts PackCard via UIHostingController. User interaction disabled so taps and drags reach the collection view.
private final class PackCardCell: UICollectionViewCell {
    static let reuseID = "PackCardCell"

    private var hosting: UIHostingController<PackCard>?

    override func prepareForReuse() {
        super.prepareForReuse()
        transform = .identity
        alpha = 1.0
    }

    func configure(with pack: Pack) {
        if let hosting {
            hosting.rootView = PackCard(pack: pack)
            return
        }

        let controller = UIHostingController(rootView: PackCard(pack: pack))
        controller.view.backgroundColor = .clear
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        controller.view.isUserInteractionEnabled = false
        contentView.addSubview(controller.view)
        NSLayoutConstraint.activate([
            controller.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        hosting = controller
    }
}
