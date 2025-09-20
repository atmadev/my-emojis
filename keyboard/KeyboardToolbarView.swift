//
//  KeyboardToolbarView.swift
//  keyboard
//
//  Created by Oleksandr Koryttsev on 20.09.2025.
//

import SwiftUI

struct KeyboardToolbarView: View {
  let onSpace: () -> Void
  let onLeft: () -> Void
  let onRight: () -> Void
  let onBackspace: () -> Void
  let onSettings: () -> Void

  var body: some View {
    HStack {
      Spacer().frame(width: 44)
      Spacer()
      Button(action: onSpace) {
        RoundedRectangle(cornerSize: .init(width: 8, height: 8), style: .continuous).frame(width: 100).foregroundStyle(.background)
      }
      
      Button(action: onLeft) {
        Image(systemName: "arrow.left")
          .frame(maxHeight: .infinity)
          .frame(width: 44)
          .background(.background)
          .cornerRadius(8)
      }
      
      Button(action: onRight) {
        Image(systemName: "arrow.right")
          .frame(maxHeight: .infinity)
          .frame(width: 44)
          .background(.background)
          .cornerRadius(8)
      }
      
      Button(action: onBackspace) {
        Image(systemName: "delete.left")
          .frame(maxHeight: .infinity)
          .frame(width: 44)
          .background(.background)
          .cornerRadius(8)
      }
      Spacer()
      Button(action: onSettings) {
        Image(systemName: "gear")
      }
    }.frame(height: 44).foregroundStyle(.primary)
  }
}
