import Foundation

/// Saves bookmarks on the device and mirrors them through iCloud's key-value store,
/// so they still work when the reader is signed out of iCloud.
struct BookmarkStore {
    let defaults: UserDefaults
    let cloud: NSUbiquitousKeyValueStore

    init(defaults: UserDefaults = SharedDefaults.store, cloud: NSUbiquitousKeyValueStore = .default) {
        self.defaults = defaults
        self.cloud = cloud
    }

    var local: [Story.ID] {
        defaults.array(forKey: SharedDefaults.bookmarksKey) as? [Story.ID] ?? []
    }

    /// Nil until iCloud has a copy.
    var remote: [Story.ID]? {
        cloud.array(forKey: SharedDefaults.bookmarksKey) as? [Story.ID]
    }

    func save(_ ids: [Story.ID]) {
        defaults.set(ids, forKey: SharedDefaults.bookmarksKey)
        cloud.set(ids, forKey: SharedDefaults.bookmarksKey)
    }

    /// A change made on another device wins outright. The first sync, or a new iCloud account,
    /// merges instead, so bookmarks made on this device beforehand aren't lost.
    func resolve(local: [Story.ID], remote: [Story.ID], reason: Int?) -> [Story.ID] {
        if reason == NSUbiquitousKeyValueStoreServerChange { return remote }
        return local + remote.filter { !local.contains($0) }
    }
}
