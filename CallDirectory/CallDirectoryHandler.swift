import CallKit
import Foundation

/// iOS llama a esta extensión para cargar la lista de bloqueo.
/// Las entradas deben ir en orden ascendente y sin repetir.
final class CallDirectoryHandler: CXCallDirectoryProvider {

    override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        context.delegate = self

        let numbers = Array(Set(NumberStore.load())).sorted()

        // Los métodos removeAll solo son válidos en cargas incrementales.
        // En cargas completas iOS ya limpia las listas: solo se añaden las entradas.
        if context.isIncremental {
            context.removeAllBlockingEntries()
            context.removeAllIdentificationEntries()
        }
        for number in numbers {
            context.addBlockingEntry(withNextSequentialPhoneNumber: number)
        }

        // Etiqueta "Spam" para cada número de la lista (también en Recientes e identificación).
        for number in numbers {
            context.addIdentificationEntry(withNextSequentialPhoneNumber: number, label: "Spam")
        }

        context.completeRequest()
    }
}

extension CallDirectoryHandler: CXCallDirectoryExtensionContextDelegate {
    func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        // iOS reintentará la carga en la siguiente recarga.
    }
}
