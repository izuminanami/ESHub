//
//  MiddleButtonLabelComponent.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/03.
//

import SwiftUI

struct MiddleButtonLabelComponent: View {
    let text: String

    var body: some View {
        RoundedRectangle(cornerRadius: 90)
            .fill(Color.primaryButton)
            .frame(width: UIScreen.main.bounds.size.width / 2.6, height: UIScreen.main.bounds.size.height / 15)
            .shadow(radius: 5)
            .overlay(Text(text).font(.title3))
            .foregroundColor(.white)
    }
}
