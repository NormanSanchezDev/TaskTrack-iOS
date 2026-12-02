import Foundation

struct DeleteTaskUseCase {
    let repository: any TaskRepository

    func callAsFunction(id: UUID) async throws {
        try await repository.delete(id: id)
    }
}
