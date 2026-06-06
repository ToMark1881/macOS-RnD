//
//  DragNDropView.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import SwiftUI

struct DragNDropView: View {
    @State private var isTargeted: Bool = false
    
    var callback: ((URL) -> Void)
    
    var body: some View {
        VStack {
            Text(isTargeted ? "Drop it!" : "Drag file here")
                .font(.headline)
                .foregroundColor(isTargeted ? .blue : .secondary)
                .frame(maxWidth: .infinity, minHeight: 200)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(isTargeted ? Color.blue : Color.gray, style: StrokeStyle(lineWidth: 2, dash: [5]))
                )
                .padding()
                .dropDestination(for: URL.self) { items, location in
                    callback(items.first!)
                    
                    return true
                } isTargeted: { targeting in
                    isTargeted = targeting
                }
        }
    }
}
