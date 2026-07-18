import Foundation

enum TempoIntentError: Error, CustomLocalizedStringResourceConvertible {
    case emptyTitle
    case notFound
    case noDuration

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .emptyTitle:
            return "标题不能为空"
        case .notFound:
            return "未找到该待办"
        case .noDuration:
            return "该待办没有预估耗时，无法开始计时"
        }
    }
}
