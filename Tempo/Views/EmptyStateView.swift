import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 10) {
            Text("暂无待办")
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(TempoTheme.primaryText)

            Text("轻点右上角添加，或用快捷指令创建")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(TempoTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 32)
    }
}
