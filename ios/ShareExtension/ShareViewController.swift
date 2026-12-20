import UIKit

final class ShareViewController: UIViewController, UITableViewDataSource,
                                 UITableViewDelegate, UISearchBarDelegate {
    private let table = UITableView(frame: .zero, style: .plain)
    private let search = UISearchBar()
    private let navItem = UINavigationItem()
    private let service = ShareChatService()
    private var chats: [ShareChat] = []
    private var link: URL?
    private var sending = false
    private var finished = false
    private var visible: [ShareChat] {
        let query = (search.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? chats : chats.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
                $0.context.localizedCaseInsensitiveContains(query)
        }
    }

    override func loadView() {
        view = UIView()
        view.backgroundColor = .systemBackground
        view.tintColor = UIColor(red: 0.75, green: 0.08, blue: 0.12, alpha: 1)
        view.semanticContentAttribute = SharingSessionStore.isArabic ? .forceRightToLeft : .forceLeftToRight
        let bar = UINavigationBar()
        navItem.title = ShareStrings.title
        navItem.leftBarButtonItem = UIBarButtonItem(title: ShareStrings.cancel,
            style: .plain, target: self, action: #selector(cancel))
        bar.items = [navItem]
        table.dataSource = self
        table.delegate = self
        search.delegate = self
        search.placeholder = ShareStrings.text("Search conversations", "ابحث عن محادثة")
        for child in [bar, search, table] {
            child.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(child)
        }
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            search.topAnchor.constraint(equalTo: bar.bottomAnchor),
            search.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            search.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            table.topAnchor.constraint(equalTo: search.bottomAnchor),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        ShareMapInput.read(extensionContext) { [weak self] link in
            guard let self = self, !self.finished else { return }
            self.link = link
            guard link != nil else { self.status(ShareStrings.invalid); return }
            self.loadChats()
        }
    }

    @objc private func cancel() {
        guard !sending else { return }
        finished = true
        service.cancel()
        extensionContext?.cancelRequest(withError: NSError(domain: NSCocoaErrorDomain,
                                                           code: NSUserCancelledError))
    }

    @objc private func loadChats() {
        guard !finished else { return }
        guard SharingSessionStore.token != nil else { status(ShareStrings.login); return }
        navItem.rightBarButtonItem = nil
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.startAnimating()
        table.backgroundView = spinner
        service.recipients { [weak self] result in
            guard let self = self, !self.finished else { return }
            switch result {
            case .success(let chats):
                let preferred = SharingSessionStore.preferredReference
                self.chats = chats.sorted {
                    if $0.reference == preferred { return true }
                    if $1.reference == preferred { return false }
                    return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }
                self.table.backgroundView = nil
                self.table.reloadData()
                if chats.isEmpty { self.status(ShareStrings.empty) }
            case .failure(ShareServiceError.signedOut): self.status(ShareStrings.login)
            case .failure:
                self.status(ShareStrings.failed)
                self.navItem.rightBarButtonItem = UIBarButtonItem(title: ShareStrings.retry,
                    style: .plain, target: self, action: #selector(self.loadChats))
            }
        }
    }

    private func status(_ text: String) {
        let label = UILabel()
        label.text = text
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        table.backgroundView = label
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visible.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let chat = visible[indexPath.row]
        cell.textLabel?.text = chat.name
        cell.detailTextLabel?.text = chat.context
        cell.textLabel?.font = .preferredFont(forTextStyle: .body)
        cell.textLabel?.adjustsFontForContentSizeCategory = true
        cell.detailTextLabel?.numberOfLines = 2
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        table.reloadData()
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        table.deselectRow(at: indexPath, animated: true)
        guard !sending, let link = link else { return }
        let chat = visible[indexPath.row]
        let preview = UIAlertController(title: chat.name, message: link.absoluteString,
                                        preferredStyle: .alert)
        preview.addAction(UIAlertAction(title: ShareStrings.cancel, style: .cancel))
        preview.addAction(UIAlertAction(title: ShareStrings.send, style: .default) { [weak self] _ in
            self?.send(link, to: chat)
        })
        present(preview, animated: true)
    }
    private func send(_ link: URL, to chat: ShareChat) {
        sending = true
        table.isUserInteractionEnabled = false
        navItem.leftBarButtonItem?.isEnabled = false
        service.send(link.absoluteString, to: chat) { [weak self] result in
            guard let self = self, !self.finished else { return }
            self.sending = false
            self.table.isUserInteractionEnabled = true
            self.navItem.leftBarButtonItem?.isEnabled = true
            switch result {
            case .success:
                self.finished = true
                SharingSessionStore.defaults?.removeObject(forKey: "preferredReference")
                self.extensionContext?.completeRequest(returningItems: nil)
            case .failure(let error):
                let message: String
                switch error {
                case ShareServiceError.signedOut: message = ShareStrings.login
                default: message = ShareStrings.sendFailed
                }
                let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: ShareStrings.cancel, style: .cancel))
                self.present(alert, animated: true)
            }
        }
    }
}
