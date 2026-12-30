import AppKit
import ImageIO
import SwiftUI

final class PanelFileDropView: NSView {
    private static let imageTypes: [NSPasteboard.PasteboardType] = [.png, .tiff, .init("public.jpeg")]
    static let dragTypes: [NSPasteboard.PasteboardType] = [.fileURL] + imageTypes
    private static let fileOptions: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
    private let viewModel: AskViewModel

    init(viewModel: AskViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        let hosting = NSHostingView(rootView: AskView(vm: viewModel))
        hosting.autoresizingMask = [.width, .height]
        hosting.frame = bounds
        addSubview(hosting)
        registerForDraggedTypes(Self.dragTypes)
    }

    required init?(coder: NSCoder) { nil }

    func accepts(_ pasteboard: NSPasteboard) -> Bool {
        pasteboard.canReadObject(forClasses: [NSURL.self], options: Self.fileOptions) ||
            pasteboard.availableType(from: Self.imageTypes) != nil
    }

    private func updateTarget(_ sender: NSDraggingInfo) -> NSDragOperation {
        let accepting = sender.draggingSourceOperationMask.contains(.copy) && accepts(sender.draggingPasteboard)
        if viewModel.isReceivingFileDrop != accepting { viewModel.isReceivingFileDrop = accepting }
        return accepting ? .copy : []
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { updateTarget(sender) }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { updateTarget(sender) }
    override func draggingExited(_ sender: NSDraggingInfo?) { viewModel.isReceivingFileDrop = false }
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        accepts(sender.draggingPasteboard)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        defer { viewModel.isReceivingFileDrop = false }
        guard attach(from: sender.draggingPasteboard) else { return false }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        return true
    }

    @discardableResult
    func attach(from pasteboard: NSPasteboard) -> Bool {
        let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: Self.fileOptions) as? [URL] ?? []
        if !urls.isEmpty {
            for url in urls { viewModel.addAttachment(url) }
            return true
        }

        var attached = false
        for item in pasteboard.pasteboardItems ?? [] {
            guard let type = item.availableType(from: Self.imageTypes),
                  let data = item.data(forType: type),
                  let png = Self.prepareImage(data) else { continue }
            viewModel.attachments.append(AttachmentItem(droppedPNG: png))
            attached = true
        }
        return attached
    }

    private static func prepareImage(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 1_600
              ] as CFDictionary) else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }
}

// The native editor can win AppKit drag hit testing over the containing view.
class PanelTextView: NSTextView {
    private var panelDrop: PanelFileDropView? { window?.contentView as? PanelFileDropView }

    override var acceptableDragTypes: [NSPasteboard.PasteboardType] {
        super.acceptableDragTypes + PanelFileDropView.dragTypes
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        if let panelDrop, panelDrop.accepts(sender.draggingPasteboard) { return panelDrop.draggingEntered(sender) }
        return super.draggingEntered(sender)
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        if let panelDrop, panelDrop.accepts(sender.draggingPasteboard) { return panelDrop.draggingUpdated(sender) }
        return super.draggingUpdated(sender)
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        panelDrop?.draggingExited(sender)
        super.draggingExited(sender)
    }

    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        if let panelDrop, panelDrop.accepts(sender.draggingPasteboard) { return panelDrop.prepareForDragOperation(sender) }
        return super.prepareForDragOperation(sender)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        if let panelDrop, panelDrop.accepts(sender.draggingPasteboard) { return panelDrop.performDragOperation(sender) }
        return super.performDragOperation(sender)
    }
}
