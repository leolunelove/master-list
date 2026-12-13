# Master List 1.0.3

One local list and a collapsible Completed archive. Press Return to add a task. Select the text to edit it or its priority badge to change its level. Tick the circle to complete a task. Open Completed and tick again to restore it.

## Mac

The native SwiftUI app targets macOS 13 or later on Apple silicon and Intel. Run `bash build.sh` from this folder with the Swift toolchain and macOS SDK installed. The script creates an ad hoc signed Master List.app in the parent directory. It has no automatic updater. This local build has no Developer ID signature or Apple notarization.

Use Command-N to focus the task field, Command-F to search and Escape to close search. The app saves to ~/Library/Application Support/Master List/tasks.json.

## Browser

Run `node build-web.cjs` from this folder to create a standalone HTML file in the parent directory. The HTML has no network dependencies. Browser storage is specific to the browser profile and origin. Keep the file at a stable path and export a backup before moving the file, clearing browser data or changing browsers.

## Moving a list

Use the three-dot menu to export a JSON file. Import it on the other device or in the other version. Tasks match by ID and the most recently edited copy wins. Unrelated tasks stay in place. A deleted task can return if you import an older backup. Files include completed items and contain plain text. There is no account, cloud service or automatic sync.

## Artwork

The vector sources, rendered PNGs and compiled app icon are included. The icon set is generated locally. To regenerate the artwork with Node and the sharp module available, run `node art.cjs` followed by `node icns.cjs`. No image dependencies are needed for regular builds.
