// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import Flutter
import LinkPresentation
import UIKit

/// The system share sheet for a picture made in the app
/// (`lib/core/share/image_sharer.dart`).
///
/// `shareImage` takes `png` (bytes), an optional `text` and an optional
/// `origin` ([x, y, width, height] in points, where the iPad anchors its
/// popover). The picture goes to iOS as a `UIImage`, not as a file: with a
/// file next to a text iOS treats both as documents and leaves out
/// "Save Image". The call completes when the sheet closes. Nothing is
/// written to disk.
enum ShareSheet {
  static let channelName = "com.bognerchess.mobile/share"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "shareImage" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let png = args["png"] as? FlutterStandardTypedData,
        let image = UIImage(data: png.data)
      else {
        result(FlutterError(code: "badArguments", message: nil, details: nil))
        return
      }
      guard let presenter = topViewController() else {
        result(FlutterError(code: "noWindow", message: nil, details: nil))
        return
      }
      let text = args["text"] as? String
      var items: [Any] = [ImageItem(image: image, title: text)]
      if let text { items.append(text) }
      let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
      if let popover = sheet.popoverPresentationController {
        popover.sourceView = presenter.view
        if let r = args["origin"] as? [Double], r.count == 4 {
          popover.sourceRect = CGRect(x: r[0], y: r[1], width: r[2], height: r[3])
        } else {
          let bounds = presenter.view.bounds
          popover.sourceRect = CGRect(x: bounds.midX, y: bounds.midY, width: 0, height: 0)
        }
      }
      // Answer once, even if iOS calls the handler again.
      var answered = false
      sheet.completionWithItemsHandler = { _, _, _, _ in
        guard !answered else { return }
        answered = true
        result(nil)
      }
      presenter.present(sheet, animated: true)
    }
  }

  /// The view controller on top of the key window, so the sheet opens above
  /// a Flutter modal route's native presentation, if any.
  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}

/// The picture with a preview for the sheet's header: without it iOS shows
/// the text there, not the picture.
private final class ImageItem: NSObject, UIActivityItemSource {
  let image: UIImage
  let title: String?

  init(image: UIImage, title: String?) {
    self.image = image
    self.title = title
  }

  func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any {
    image
  }

  func activityViewController(
    _ controller: UIActivityViewController,
    itemForActivityType activityType: UIActivity.ActivityType?
  ) -> Any? {
    image
  }

  func activityViewControllerLinkMetadata(_ controller: UIActivityViewController)
    -> LPLinkMetadata?
  {
    let metadata = LPLinkMetadata()
    metadata.title = title
    metadata.imageProvider = NSItemProvider(object: image)
    return metadata
  }
}
