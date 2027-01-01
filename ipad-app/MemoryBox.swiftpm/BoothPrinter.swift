import UIKit

/// Prints straight to the printer chosen in the settings. With none chosen, the iPad's print window opens.
@MainActor
final class BoothPrinter: NSObject, UIPrintInteractionControllerDelegate {
    private let store = UserDefaults.standard
    private var saved: UIPrinter? { store.url(forKey: "printer").map { UIPrinter(url: $0) } }
    var name: String { store.string(forKey: "printerName") ?? "" }

    func choose(in view: UIView) async {
        let picker = UIPrinterPickerController(initiallySelectedPrinter: saved)
        let middle = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            let shown = picker.present(from: middle, in: view, animated: true) { picker, picked, _ in
                if picked, let printer = picker.selectedPrinter {
                    self.store.set(printer.url, forKey: "printer")
                    self.store.set(printer.displayName, forKey: "printerName")
                }
                done.resume()
            }
            if !shown { done.resume() }
        }
    }

    /// True once the picture went to the printer, false if someone closed the print window.
    func print(_ picture: Data) async throws -> Bool {
        let info = UIPrintInfo.printInfo()
        info.jobName = "The Memory Box"
        info.outputType = .photo
        info.orientation = .portrait
        info.duplex = .none
        let job = UIPrintInteractionController.shared
        job.printInfo = info
        job.delegate = self
        job.printingItem = picture

        if let printer = saved {
            guard await printer.contactPrinter() else { throw Album.Problem(errorDescription: "The printer isn’t answering") }
            return try await withCheckedThrowingContinuation { (done: CheckedContinuation<Bool, Error>) in
                let started = job.print(to: printer) { _, finished, error in
                    if let error = error { done.resume(throwing: error) } else { done.resume(returning: finished) }
                }
                if !started { done.resume(throwing: Album.Problem(errorDescription: "The printer didn’t start")) }
            }
        }
        return try await withCheckedThrowingContinuation { (done: CheckedContinuation<Bool, Error>) in
            let shown = job.present(animated: true) { _, finished, error in
                if let error = error { done.resume(throwing: error) } else { done.resume(returning: finished) }
            }
            if !shown { done.resume(throwing: Album.Problem(errorDescription: "The print window didn’t open")) }
        }
    }

    /// Postcard, 100 x 148 mm, in points.
    func printInteractionController(_ controller: UIPrintInteractionController, choosePaper papers: [UIPrintPaper]) -> UIPrintPaper {
        UIPrintPaper.bestPaper(forPageSize: CGSize(width: 283.5, height: 419.5), withPapersFrom: papers)
    }
}
