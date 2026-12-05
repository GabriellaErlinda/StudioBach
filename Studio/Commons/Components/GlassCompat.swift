//
//  GlassCompat.swift
//  Studio
//
//  Liquid Glass on iOS 26+, a translucent background on earlier versions.
//
import SwiftUI

extension View {
    /// Glass effect clipped to `shape`. Uses Liquid Glass on iOS 26+ and a translucent background below.
    @ViewBuilder
    func studioGlass<S: Shape>(in shape: S, regular: Bool = false, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            let base: Glass = regular ? .regular : .clear
            self.glassEffect(interactive ? base.interactive() : base, in: shape)
        } else {
            if regular {
                self.background(.ultraThinMaterial, in: shape)
            } else {
                self.background(Color.white.opacity(0.06), in: shape)
            }
        }
    }

    /// Capsule-shaped glass effect (the default shape of `glassEffect`).
    func studioGlass(regular: Bool = false, interactive: Bool = false) -> some View {
        studioGlass(in: Capsule(), regular: regular, interactive: interactive)
    }
}
