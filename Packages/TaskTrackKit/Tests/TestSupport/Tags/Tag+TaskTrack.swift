//
//  Tag+TaskTrack.swift
//  TaskTrackKit
//
//  Created by Norman Sánchez on 01/12/26.
//

import Testing

/// Tags shared by every TaskTrack test target.
///
/// Test plans filter on these names, so renaming one breaks the plans in `TestPlans/`.
nonisolated public extension Tag {
    @Tag static var domain: Self
    @Tag static var data: Self
    @Tag static var presentation: Self

    @Tag static var useCase: Self
    @Tag static var repository: Self
    @Tag static var viewModel: Self
    @Tag static var persistence: Self

    @Tag static var tasks: Self
    @Tag static var projects: Self
    @Tag static var pomodoro: Self
    @Tag static var milestones: Self

    /// Marks tests that touch SwiftData or wait on time. The Fast test plans skip them.
    @Tag static var slow: Self
}
