// Draws the made-up app screens used in example/. Run: swift tools/make-example.swift
import SwiftUI
import AppKit

struct Habit: Identifiable { let id: Int; let icon: String; let name: [String: String]; let days: Int; let color: Color }
let habits = [
    Habit(id: 0, icon: "figure.walk", name: ["en": "Walk 30 minutes", "de": "30 Minuten gehen"], days: 6, color: .orange),
    Habit(id: 1, icon: "book.fill", name: ["en": "Read ten pages", "de": "Zehn Seiten lesen"], days: 4, color: .indigo),
    Habit(id: 2, icon: "drop.fill", name: ["en": "Drink water", "de": "Wasser trinken"], days: 7, color: .cyan),
    Habit(id: 3, icon: "moon.fill", name: ["en": "Asleep by eleven", "de": "Um elf im Bett"], days: 3, color: .purple),
    Habit(id: 4, icon: "leaf.fill", name: ["en": "Eat vegetables", "de": "Gemüse essen"], days: 5, color: .green),
]

struct ListScreen: View {
    let l: String
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Text("9:41").bold(); Spacer(); Image(systemName: "wifi"); Image(systemName: "battery.100") }
                .font(.system(size: 16)).padding(.horizontal, 22).padding(.top, 18)
            Text(l == "de" ? "Heute" : "Today").font(.system(size: 38, weight: .bold)).padding(.top, 26)
            ForEach(habits) { h in
                HStack(spacing: 14) {
                    Image(systemName: h.icon).font(.system(size: 21)).foregroundStyle(.white)
                        .frame(width: 48, height: 48).background(h.color, in: RoundedRectangle(cornerRadius: 13))
                    VStack(alignment: .leading, spacing: 7) {
                        Text(h.name[l]!).font(.system(size: 18, weight: .semibold))
                        HStack(spacing: 5) { ForEach(0..<7) { d in
                            Circle().fill(d < h.days ? h.color : Color.gray.opacity(0.22)).frame(width: 11, height: 11) } }
                    }
                    Spacer()
                }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 19))
            }
            Spacer()
        }.padding(.horizontal, 18).foregroundStyle(.black).background(Color(red: 0.95, green: 0.95, blue: 0.97))
    }
}

struct ChartScreen: View {
    let l: String
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack { Text("9:41").bold(); Spacer(); Image(systemName: "wifi"); Image(systemName: "battery.100") }
                .font(.system(size: 16)).padding(.horizontal, 22).padding(.top, 18)
            Text(l == "de" ? "Verlauf" : "Progress").font(.system(size: 38, weight: .bold)).padding(.top, 26)
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(Array([0.35, 0.5, 0.45, 0.7, 0.62, 0.85, 0.95].enumerated()), id: \.offset) { i, v in
                    RoundedRectangle(cornerRadius: 9).fill(i == 6 ? Color.indigo : Color.indigo.opacity(0.35)).frame(height: 300 * v)
                }
            }.frame(height: 300, alignment: .bottom).padding(20).background(.white, in: RoundedRectangle(cornerRadius: 22))
            HStack { Text(l == "de" ? "Beste Serie" : "Best streak"); Spacer(); Text(l == "de" ? "23 Tage" : "23 days").bold() }
                .font(.system(size: 19)).padding(20).background(.white, in: RoundedRectangle(cornerRadius: 19))
            Spacer()
        }.padding(.horizontal, 18).foregroundStyle(.black).background(Color(red: 0.95, green: 0.95, blue: 0.97))
    }
}

struct Backdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [.pink, .purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
            ForEach(0..<6) { i in
                Circle().stroke(.white.opacity(0.18), lineWidth: 26).frame(width: 180 + CGFloat(i) * 190)
            }.offset(x: 290, y: 60)
        }
    }
}

@MainActor func save<V: View>(_ v: V, _ size: CGSize, _ scale: CGFloat, _ path: String) {
    let r = ImageRenderer(content: v.frame(width: size.width, height: size.height).environment(\.colorScheme, .light))
    r.scale = scale
    let rep = NSBitmapImageRep(cgImage: r.cgImage!)
    try! FileManager.default.createDirectory(atPath: (path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
await MainActor.run {
    save(Backdrop(), CGSize(width: 1434, height: 660), 0.6, "example/backdrop.png")
    for l in ["en", "de"] {
        for (id, size, scale) in [("iphone-6.9", CGSize(width: 440, height: 956), 3.0), ("ipad-13", CGSize(width: 1032, height: 1376), 2.0)] {
            save(ListScreen(l: l), size, scale, "example/raw/\(l)/\(id)/list.png")
            save(ChartScreen(l: l), size, scale, "example/raw/\(l)/\(id)/chart.png")
        }
    }
}
