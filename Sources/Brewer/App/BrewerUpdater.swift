import SwiftUI
import KunAppKit
import KunUpdateKit

struct BrewerUpdateButton: View {
    @Environment(BrewerModel.self) private var model

    var body: some View {
        Button(model.appUpdater.status ?? "Check for Brewer Updates…") {
            model.checkForAppUpdates()
        }
        .disabled(model.appUpdater.status != nil)
    }
}

@MainActor @Observable
final class BrewerUpdater {
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    private(set) var status: String?
    private(set) var installing = false

    nonisolated static func availableUpdate(_ data: Data, current: String) throws -> ReleaseInfo? {
        let release = try JSONDecoder().decode(ReleaseInfo.self, from: data)
        guard VersionComparator.isNewer(tag: release.tagName, than: current) else { return nil }
        let expected = "https://github.com/m-tkg/brewapp/releases/download/\(release.tagName)/Brewer.zip"
        guard release.tagName.wholeMatch(of: /v[0-9]+\.[0-9]+\.[0-9]+/) != nil,
              let asset = release.assets.first(where: { $0.name == "Brewer.zip" && $0.browserDownloadUrl == expected })
        else { throw URLError(.badServerResponse) }
        return ReleaseInfo(tagName: release.tagName, htmlUrl: release.htmlUrl, assets: [asset])
    }

    func check(canRestart: () -> Bool) async {
        guard status == nil else { return }
        status = "Checking Brewer…"
        defer { status = nil; installing = false }
        do {
            let fetcher = GitHubReleaseFetcher(repoFullName: "m-tkg/brewapp", userAgent: "Brewer")
            let data = try await fetcher.fetchLatestReleaseData()
            guard let release = try Self.availableUpdate(data, current: Self.version) else {
                show("Brewer is up to date", "Installed version: \(Self.version)")
                return
            }
            guard show("Brewer \(release.tagName) is available",
                       "Update from \(Self.version) and restart Brewer?", confirm: true) else { return }
            guard canRestart() else {
                show("Homebrew is busy", "Check again after the queued operations finish.")
                return
            }
            installing = true
            status = "Updating Brewer…"
            try await SelfUpdater(appName: "Brewer").performUpdate(to: release)
        } catch let error as GitHubReleaseFetcher.HTTPStatusError where error.status == 404 {
            show("No Brewer release available", "No public release was found on GitHub.")
        } catch {
            show("Brewer update failed", error.localizedDescription)
        }
    }

    @discardableResult
    private func show(_ title: String, _ message: String, confirm: Bool = false) -> Bool {
        NSApp.activate()
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: confirm ? "Install and Restart" : "OK")
        if confirm { alert.addButton(withTitle: "Later") }
        return alert.runModal() == .alertFirstButtonReturn
    }
}
