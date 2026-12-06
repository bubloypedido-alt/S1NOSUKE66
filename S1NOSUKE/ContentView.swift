import SwiftUI
import UIKit
import UniformTypeIdentifiers
import ZIPFoundation

struct ContentView: View {
    @State private var showImporter = false
    @State private var files: [URL] = []
    @State private var message = ""
    @State private var showAlert = false
    @State private var currentFolder: URL?

    private let fm = FileManager.default

    private var documents: URL {
        fm.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }

    private var folder: URL {
        currentFolder ?? documents
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 15) {
                Image(systemName: "folder.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                Text("S1NOSUKE XIT7")
                    .font(.largeTitle)
                    .bold()

                Button {
                    showImporter = true
                } label: {
                    Label(
                        "Importar archivos",
                        systemImage: "plus.circle.fill"
                    )
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.blue)
                    .cornerRadius(12)
                }

                Text("Archivos: \(files.count)")
                    .foregroundColor(.secondary)
Button {
    showImporter = true
} label: {
    Label("Explorar archivos", systemImage: "folder.fill")
        .padding()
}
                if currentFolder != nil {
                    Button("Volver") {
                        let parent = folder
                            .deletingLastPathComponent()
                        currentFolder = parent == documents
                            ? nil : parent
                        loadFiles()
                    }
                }

                List {
                    ForEach(files, id: \.self) { file in
                        Button {
                            openFile(file)
                        } label: {
                            Label(
                                file.lastPathComponent,
                                systemImage: isFolder(file)
                                    ? "folder.fill"
                                    : "doc.fill"
                            )
                        }
                    }
                    .onDelete(perform: deleteFiles)
                }
            }
            .navigationTitle("Mis archivos")
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.data, .zip, .folder],
            allowsMultipleSelection: true
        ) { result in
            importFiles(result)
        }
        .alert("S1NOSUKE", isPresented: $showAlert) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(message)
        }
        .onAppear {
            loadFiles()
        }
    }

    private func importFiles(
        _ result: Result<[URL], Error>
    ) {
        do {
            let urls = try result.get()
            var count = 0
            var errors: [String] = []

            for url in urls {
                let access = url
                    .startAccessingSecurityScopedResource()

                defer {
                    if access {
                        url.stopAccessingSecurityScopedResource()
                    }
                }

                do {
                    let destination = uniqueURL(
                        folder.appendingPathComponent(
                            url.lastPathComponent
                        )
                    )

                    try fm.copyItem(
                        at: url,
                        to: destination
                    )

                    if destination.pathExtension
                        .lowercased() == "zip" {
                        try extractZIP(destination)
                    }

                    count += 1
                } catch {
                    errors.append(
                        url.lastPathComponent + ": "
                        + error.localizedDescription
                    )
                }
            }

            loadFiles()

            message = "\(count) archivo(s) procesado(s)."

            if !errors.isEmpty {
                message += "\n" + errors.joined(
                    separator: "\n"
                )
            }

            showAlert = true
        } catch {
            message = error.localizedDescription
            showAlert = true
        }
    }

    private func extractZIP(_ url: URL) throws {
        let destination = uniqueURL(
            url.deletingPathExtension()
        )

        try fm.createDirectory(
            at: destination,
            withIntermediateDirectories: true,
            attributes: nil
        )

        do {
            try fm.unzipItem(
                at: url,
                to: destination
            )
        } catch {
            try? fm.removeItem(at: destination)
            throw error
        }
    }

    private func uniqueURL(_ url: URL) -> URL {
        if !fm.fileExists(atPath: url.path) {
            return url
        }

        return url.deletingLastPathComponent()
            .appendingPathComponent(
                String(UUID().uuidString.prefix(8))
                + "-" + url.lastPathComponent
            )
    }

    private func isFolder(_ url: URL) -> Bool {
        var directory: ObjCBool = false

        fm.fileExists(
            atPath: url.path,
            isDirectory: &directory
        )

        return directory.boolValue
    }

    private func openFile(_ url: URL) {
        if isFolder(url) {
            currentFolder = url
            loadFiles()
        } else {
            shareFile(url)
        }
    }

    private func loadFiles() {
        files = (try? fm.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []

        files.sort {
            $0.lastPathComponent < $1.lastPathComponent
        }
    }

    private func deleteFiles(at offsets: IndexSet) {
        for index in offsets {
            do {
                try fm.removeItem(at: files[index])
            } catch {
                message = error.localizedDescription
                showAlert = true
            }
        }

        loadFiles()
    }

    private func shareFile(_ url: URL) {
        let controller = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )

        guard let scene = UIApplication.shared
            .connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: {
                $0.activationState == .foregroundActive
            }),
            let root = scene.windows
                .first(where: { $0.isKeyWindow })?
                .rootViewController
        else {
            return
        }

        var presenter = root

        while let next = presenter.presentedViewController {
            presenter = next
        }

        if let popover = controller
            .popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(
                x: presenter.view.bounds.midX,
                y: presenter.view.bounds.midY,
                width: 1,
                height: 1
            )
        }

        presenter.present(controller, animated: true)
    }
}
