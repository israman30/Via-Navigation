#if canImport(UIKit)
import SwiftUI
import UIKit
import Via

// MARK: - UIKit setup + 20-row table sample

@available(iOS 16.0, *)
/// A UIKit-first sample that uses `ViaNavigatorViewController` as the navigation host.
/// Tapping a table row pushes a SwiftUI detail screen through `ViaNavigator`.
public enum UIKitSetupSample {
    @MainActor
    public static func makeRootViewController() -> UIViewController {
        ViaNavigatorViewController(coordinator: SomeCoordinator())
    }
}

// MARK: - SceneDelegate

@available(iOS 16.0, *)
public final class UIKitSetupSceneDelegate: UIResponder, UIWindowSceneDelegate {
    public var window: UIWindow?

    public func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIKitSetupSample.makeRootViewController()
        self.window = window
        window.makeKeyAndVisible()
    }
}

// MARK: - Via route and coordinator

@available(iOS 16.0, *)
private enum SomeRoute: Hashable {
    case detail(id: Int)
}

@available(iOS 16.0, *)
@MainActor
private final class SomeCoordinator: ViaNavigator<SomeRoute> {
    override init() {
        super.init()

        // Incoming URLs such as myapp://item/10 replace the stack with Item 10.
        urlRouter.register("myapp://item/:id") { request in
            guard let value = request.pathParameters["id"],
                  let id = Int(value),
                  (1...20).contains(id) else { return nil }
            return .replace(with: .detail(id: id))
        }
    }

    override func rootView() -> AnyView {
        AnyView(SomeRootView())
    }

    override func destinationView(for route: SomeRoute) -> AnyView {
        switch route {
        case .detail(let id):
            AnyView(SomeDetailView(id: id))
        }
    }
}

// MARK: - SwiftUI views

@available(iOS 16.0, *)
private struct SomeRootView: View {
    @EnvironmentObject private var coordinator: SomeCoordinator

    var body: some View {
        SomeTableViewControllerHost(coordinator: coordinator)
            .navigationTitle("Items")
    }
}

@available(iOS 16.0, *)
private struct SomeDetailView: View {
    @EnvironmentObject private var coordinator: SomeCoordinator
    let id: Int

    var body: some View {
        List {
            Section("Selected item") {
                Text("Item \(id)")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Index: \(id)")
                    .foregroundStyle(.secondary)
            }

            Section("Deep link") {
                Button("Open Item 10") {
                    _ = coordinator.handle(url: "myapp://item/10")
                }
            }

            Section("Navigation") {
                Button("Pop") {
                    coordinator.navigateBack()
                }

                Button("Pop to table") {
                    coordinator.navigateToRoot()
                }
            }
        }
        .navigationTitle("Detail \(id)")
    }
}

// MARK: - UIKit table bridge

@available(iOS 16.0, *)
private struct SomeTableViewControllerHost: UIViewControllerRepresentable {
    @ObservedObject var coordinator: SomeCoordinator

    func makeUIViewController(context: Context) -> UITableViewController {
        SomeItemsTableViewController(coordinator: coordinator)
    }

    func updateUIViewController(_ uiViewController: UITableViewController, context: Context) {}
}

@available(iOS 16.0, *)
@MainActor
private final class SomeItemsTableViewController: UITableViewController {
    private enum Constants {
        static let cellReuseIdentifier = "ViaItemCell"
    }

    private let coordinator: SomeCoordinator
    private let items = Array(1...20)

    init(coordinator: SomeCoordinator) {
        self.coordinator = coordinator
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Constants.cellReuseIdentifier)
        tableView.allowsSelection = true
        configureDeepLinkHeader()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard let header = tableView.tableHeaderView else { return }
        let targetWidth = tableView.bounds.width
        if header.frame.width != targetWidth {
            header.frame = CGRect(x: 0, y: 0, width: targetWidth, height: 64)
            tableView.tableHeaderView = header
        }
    }

    private func configureDeepLinkHeader() {
        let header = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 64))

        var configuration = UIButton.Configuration.borderedProminent()
        configuration.title = "Open Deep Link: Item 10"

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(openDeepLink), for: .touchUpInside)
        header.addSubview(button)

        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 16),
            button.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -16),
            button.topAnchor.constraint(equalTo: header.topAnchor, constant: 8),
            button.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -8)
        ])

        tableView.tableHeaderView = header
    }

    @objc private func openDeepLink() {
        _ = coordinator.handle(url: "myapp://item/10")
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: Constants.cellReuseIdentifier,
            for: indexPath
        )
        let id = items[indexPath.row]

        var configuration = cell.defaultContentConfiguration()
        configuration.text = "Item \(id)"
        configuration.secondaryText = "Tap to navigate via Via"
        cell.contentConfiguration = configuration
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let id = items[indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
        coordinator.navigate(to: .detail(id: id))
    }
}

// MARK: - Preview

@available(iOS 16.0, *)
private struct UIKitSetupSamplePreview: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        UIKitSetupSample.makeRootViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

@available(iOS 16.0, *)
struct UIKitSetupSample_Previews: PreviewProvider {
    static var previews: some View {
        UIKitSetupSamplePreview()
            .previewDisplayName("UIKit Table + Deep Link")
    }
}
#endif
