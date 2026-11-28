//
//  UnderlineTextFieldStyleComponent.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/05.
//

import SwiftUI

struct UnderlineTextFieldStyleComponent: View {
    var title: String? = nil
    let placeholder: String
    @Binding var inputText: String

    var body: some View {
        VStack(alignment: .leading) {
            if let title {
                Text(title)
                    .font(.title2)
                    .foregroundColor(.text)
                    .padding(.leading)
            }

            TextField(placeholder, text: $inputText)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.text)
                }
        }
        .padding(.horizontal)
    }
}
