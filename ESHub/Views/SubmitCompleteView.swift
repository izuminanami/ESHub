//
//  SubmitCompleteView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/22.
//

import SwiftUI

struct SubmitCompleteView: View {
    var body: some View {
        NavigationStack {
            ScreenContainer {
                VStack(spacing: 30) {
                    Text("提出完了")
                        .font(.title)

                    BackToHomeLink()
                }
            }
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    SubmitCompleteView()
        .environmentObject(Store())
        .environmentObject(AppRouter())
}
