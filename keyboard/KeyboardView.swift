//
//  KeyboardView.swift
//  keyboard
//
//  Created by Oleksandr Koryttsev on 20.09.2025.
//

import SwiftUI

struct KeyboardView: View {
  
  let symbols: [String]
  let onTapSymbol: (String) -> Void
  
  let onSpace: () -> Void
  let onLeft: () -> Void
  let onRight: () -> Void
  let onBackspace: () -> Void
  let onSettings: () -> Void
  
  var body: some View {
    VStack(spacing: 0)  {
      SymbolsGridView(symbols: symbols, onTapSymbol: onTapSymbol)
      Spacer()
      KeyboardToolbarView(onSpace: onSpace,
                          onLeft: onLeft,
                          onRight: onRight,
                          onBackspace: onBackspace,
                          onSettings: onSettings).padding(.horizontal)
    }
  }
}
