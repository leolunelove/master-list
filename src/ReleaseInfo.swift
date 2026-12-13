import SwiftUI

enum InfoPanel: String, Identifiable, CaseIterable {
    case credits = "Credits"
    case changelog = "Changelog"
    var id: String { rawValue }
}

struct ReleaseInfo: Decodable {
    struct Entry: Decodable {
        let version, date, text: String
    }
    let credit: String
    let portfolio, coffee: URL
    let releases: [Entry]
    static let bundled: ReleaseInfo? = {
        guard let url = Bundle.main.url(forResource:"releases", withExtension:"json"),
              let data = try? Data(contentsOf:url) else { return nil }
        return try? JSONDecoder().decode(ReleaseInfo.self, from:data)
    }()
}

struct InfoSheet: View {
    let panel: InfoPanel
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment:.leading,spacing:18) {
            HStack {
                Text(panel.rawValue).font(.system(size:22,weight:.bold)).tracking(-0.6)
                Spacer()
                Button("Done"){dismiss()}.keyboardShortcut(.defaultAction)
            }
            if let info = ReleaseInfo.bundled {
                if panel == .credits {
                    VStack(spacing:7) {
                        artwork("dash").resizable().frame(width:90,height:81).accessibilityHidden(true)
                        Text("Master List").font(.system(size:28,weight:.bold)).tracking(-1)
                        HStack(spacing:4) {
                            Text("Made by").foregroundColor(muted)
                            Link(destination:info.portfolio) {
                                Text(String(info.credit.dropFirst("Made by ".count))).underline().foregroundColor(blue)
                            }.help(info.portfolio.absoluteString)
                        }.font(.system(size:16))
                        Link(destination:info.coffee) {
                            HStack(spacing:7) {
                                Image(systemName:"cup.and.saucer").accessibilityHidden(true)
                                Text("Buy me a coffee")
                            }.font(.system(size:14,weight:.medium)).foregroundColor(ink)
                                .padding(.horizontal,15).frame(height:36)
                                .background(Color(0xffefb8),in:Capsule()).contentShape(Capsule())
                        }.help(info.coffee.absoluteString).padding(.top,10)
                        Text("Version " + (info.releases.first?.version ?? "")).font(.system(size:13)).foregroundColor(muted).padding(.top,6)
                    }.frame(maxWidth:.infinity).padding(.bottom,18)
                } else {
                    ScrollView {
                        VStack(alignment:.leading,spacing:14) {
                            ForEach(info.releases,id:\.version) { release in
                                Divider()
                                VStack(alignment:.leading,spacing:5) {
                                    HStack {
                                        Text(verbatim:release.version).font(.system(size:16,weight:.semibold))
                                        Spacer()
                                        Text(verbatim:release.date).font(.system(size:13)).foregroundColor(muted)
                                    }
                                    Text(verbatim:release.text).font(.system(size:15)).lineSpacing(2).fixedSize(horizontal:false,vertical:true)
                                }
                            }
                        }
                    }.frame(height:314)
                }
            } else { Text("Release information unavailable.") }
        }.padding(26).frame(width:420).background(paper).foregroundColor(ink)
        .onExitCommand { dismiss() }
    }
}
