import AppKit

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
// Menu bar only, also when run with `swift run` where there is no Info.plist.
app.setActivationPolicy(.accessory)
app.run()
