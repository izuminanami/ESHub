//
//  LargeButtonLabelComponent.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/03.
//

import SwiftUI

struct LargeButtonLabelComponent: View {
    let text: String
    let systemName: String
    var fillColor: Color = .primaryButton
    var textColor: Color = .white

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 90)
                .fill(fillColor)
                .frame(width: UIScreen.main.bounds.size.width / 1.2, height: UIScreen.main.bounds.size.height / 10)
                .shadow(radius: 5)
            HStack {
                Image(systemName: systemName)
                    .font(.title)
                Text(text.count > 7 ? text : text + "　　")
                    .font(.title2)
            }
            .foregroundColor(textColor)
        }
    }
}
