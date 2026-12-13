import SwiftUI
import UniformTypeIdentifiers

extension Color {
    init(_ hex: Int) { self.init(.sRGB,red: Double((hex >> 16) & 255)/255,green: Double((hex >> 8) & 255)/255,blue: Double(hex & 255)/255) }
}
let ink = Color(0x20201e), muted = Color(0x696963), blue = Color(0x345df6), rule = Color(0xe4e3dc), paper = Color(0xfaf9f6)
let levels = ["Low","Medium","High"]
let fronts = [Color(0x2856b4),Color(0x935900),Color(0xbf3e2e)]
let backs = [Color(0xe3edff),Color(0xfff0d0),Color(0xffe7e3)]
let listURL = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Master List/tasks.json")

@main struct MasterListApp: App {
    var body: some Scene {
        Window("Master List",id:"main") {
            ListView().preferredColorScheme(.light)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width:810,height:770)
        .commands {
            CommandGroup(after:.appInfo) {
                ForEach(InfoPanel.allCases) { panel in
                    Button(panel.rawValue + "…") {
                        NotificationCenter.default.post(name:Notification.Name("masterCommand"),object:panel)
                    }
                }
            }
            CommandGroup(replacing:.newItem) {
                command("New Task","n","draft")
                command("Find…","f","search")
                Divider()
                command("Import List…","i","import", [.shift,.command])
                command("Export List…","e","export", [.shift,.command])
            }
        }
    }
    func command(_ title:String,_ key:KeyEquivalent,_ value:String,_ mods:EventModifiers = .command) -> some View {
        Button(title) { NotificationCenter.default.post(name:Notification.Name("masterCommand"),object:value) }
            .keyboardShortcut(key,modifiers:mods)
    }
}

struct Pill: View {
    let value: Int
    var arrow = false
    var flat = false
    @State private var hover = false
    var body: some View {
        HStack(spacing:6) {
            HStack(alignment:.bottom,spacing:2) {
                ForEach(0..<3) { i in
                    RoundedRectangle(cornerRadius:1).frame(width:3,height:CGFloat(5+i*4)).opacity(i <= value ? 1 : 0.27)
                }
            }
            Text(levels[value]).font(.system(size:14,weight:flat ? .medium:.semibold)).foregroundColor(flat ? muted:fronts[value])
            if arrow { Image(systemName:"chevron.down").font(.system(size:9,weight:.semibold)) }
        }.padding(.horizontal,flat ? 8:11).frame(height:flat ? 34:29)
        .foregroundColor(fronts[value]).background(flat && !hover ? Color.clear : backs[value],in:Capsule())
        .contentShape(Rectangle()).onHover { hover=$0 }
    }
}

func artwork(_ name:String) -> Image {
    guard let url = Bundle.main.url(forResource:name,withExtension:"png"),
          let image = NSImage(contentsOf:url) else {return Image(systemName:"checkmark.circle")}
    return Image(nsImage:image)
}
struct PriorityMenu: View {
    let value:Int
    var arrow = false
    let choose:(Int)->Void
    @State private var show=false
    var body: some View {
        Button { show.toggle() } label: { Pill(value:value,arrow:arrow,flat:true) }
        .buttonStyle(.plain).fixedSize()
        .help("Change priority").accessibilityLabel("\(levels[value]) priority")
        .popover(isPresented:$show,arrowEdge:.bottom) {
            VStack(alignment:.leading, spacing:4) {
                Text("Priority").foregroundColor(.secondary).padding(.leading,7).padding(.bottom,3)
                ForEach([2,1,0],id:\.self) { i in
                    Button {
                        show=false
                        choose(i)
                    } label: {
                        HStack {
                            Pill(value:i)
                            Spacer()
                            if i==value { Image(systemName:"checkmark").fontWeight(.semibold) }
                        }.padding(5).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel(levels[i])
                }
            }.padding(11).frame(width:169)
        }
    }
}

struct TaskRow: View {
    let item:Item
    let toggle:()->Void
    let edit:()->Void
    let priority:(Int)->Void
    @State private var hovering = false
    @State private var checking = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        let done = item.completed != nil
        let filled = done != checking
        VStack(spacing:0) {
            HStack(spacing:12) {
                Button {
                    if checking { return }
                    if reduceMotion {toggle(); return}
                    withAnimation(.easeOut(duration:0.14)){ checking=true }
                    DispatchQueue.main.asyncAfter(deadline:.now()+0.19) {
                        toggle()
                        checking=false
                    }
                } label: {
                    ZStack {
                        if filled {
                            Circle().fill(blue)
                            Image(systemName:"checkmark").font(.system(size:12,weight:.bold)).foregroundColor(.white)
                        } else {
                            Circle().strokeBorder(hovering ? blue : Color(0xb9bab3),lineWidth:1.8)
                        }
                    }.frame(width:23,height:23).frame(width:32,height:34).contentShape(Rectangle())
                }.onHover { hovering=$0 }.accessibilityLabel((done ? "Restore " : "Complete ")+item.text)
                Button(action:edit) {
                    Text(verbatim:item.text).font(.system(size:18)).tracking(-0.25)
                        .strikethrough(filled).foregroundColor(filled ? muted : ink)
                        .multilineTextAlignment(.leading).fixedSize(horizontal:false,vertical:true)
                        .frame(maxWidth:.infinity,minHeight:35,alignment:.leading).contentShape(Rectangle())
                }.help("Edit task")
                PriorityMenu(value:item.priority,choose:priority)
            }.padding(.vertical,14.5).padding(.trailing,4)
            rule.frame(height:1)
        }.buttonStyle(.plain).disabled(checking)
    }
}

struct EditTask: View {
    @State var item:Item
    let save:(Item)->Void
    let remove:()->Void
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment:.leading,spacing:21) {
            Text("Edit task").font(.system(size:21,weight:.bold))
            TextField("Task name",text:$item.text,axis:.vertical).lineLimit(1...6)
                .font(.system(size:17)).textFieldStyle(.roundedBorder)
            HStack(spacing:12) {
                ForEach([2,1,0],id:\.self){ p in
                    Button { item.priority=p } label: {
                        Pill(value:p).saturation(p==item.priority ? 1 : 0)
                            .overlay(Capsule().stroke(fronts[p],lineWidth:p==item.priority ? 1.5:0))
                    }.buttonStyle(.plain)
                }
            }
            HStack {
                Button("Delete",role:.destructive,action:remove).foregroundColor(.red)
                Spacer()
                Button("Cancel"){dismiss()}.keyboardShortcut(.cancelAction)
                Button("Save"){save(item)}.keyboardShortcut(.defaultAction).disabled(item.text.cleaned.isEmpty)
            }.controlSize(.large)
        }.padding(26).frame(width:426)
    }
}

struct ListView: View {
    @State private var data = ListFile()
    @State private var draft = ""
    @State private var priority = 1
    @State private var expanded = false
    @State private var searching = false
    @State private var query = ""
    @State private var infoPanel:InfoPanel?
    @State private var editing:Item?
    @State private var error:String?
    @State private var blocked = true
    @State private var notice = ""
    @State private var event = UUID()
    @State private var revert:(()->Void)?
    @FocusState private var focus:Field?
    @Environment(\.accessibilityReduceMotion) var reduced
    enum Field { case draft,search }

    func load() {
        do {
            try FileManager.default.createDirectory(at:listURL.deletingLastPathComponent(),withIntermediateDirectories:true)
            if FileManager.default.fileExists(atPath:listURL.path) {data=try ListFile.read(listURL)}
            blocked=false
        } catch { self.error="Couldn’t open your list. The original file has been preserved. "+error.localizedDescription }
    }
    @discardableResult func commit(_ next:ListFile) -> Bool {
        guard !blocked else { error="Your list couldn’t be opened. Reopen the app to try again.";return false }
        do {
            try next.write(listURL)
            withAnimation(reduced ? nil:.easeInOut(duration:0.2)) {data=next}
            return true
        } catch { self.error="Couldn’t save changes. "+error.localizedDescription;return false }
    }
    func message(_ text:String, undo:(()->Void)?=nil) {
        let id=UUID()
        event=id;revert=undo;notice=text
        DispatchQueue.main.asyncAfter(deadline:.now()+5) { if id==event {notice="";revert=nil} }
    }
    func add(){
        focus = .draft
        guard !draft.cleaned.isEmpty else {return}
        var next=data
        let item=Item(text:draft.cleaned,priority:priority)
        next.items.insert(item,at:0)
        if commit(next){
            if searching {search(false)}
            if next.rows(false,"").prefix(6).allSatisfy({$0.id != item.id}) {message("Task added")}
            draft="";priority=1
        }
    }
    @discardableResult func change(_ id:String, _ modify:(inout Item)->Void) -> Bool {
        guard let i=data.items.firstIndex(where:{$0.id==id}) else {return false}
        var next=data
        modify(&next.items[i]);next.items[i].updated=timestamp()
        return commit(next)
    }
    func toggle(_ t:Item){
        let when=t.completed
        if change(t.id,{$0.completed=when==nil ? timestamp():nil}) {
            message(when == nil ? "Task completed":"Task restored") { change(t.id){$0.completed=when} }
        }
    }
    func remove(_ t:Item){
        var next=data
        next.items.removeAll{$0.id==t.id}
        editing=nil
        if commit(next) {
            message("Task deleted"){
                guard !data.items.contains(where:{$0.id==t.id}) else{return}
                var restored=data
                restored.items.append(t)
                commit(restored)
            }
        }
    }
    func search(_ on:Bool){
        searching=on
        if !on { query="";expanded=false }
        DispatchQueue.main.async {focus=on ? .search:.draft}
    }
    func exportList(){
        let panel=NSSavePanel()
        panel.allowedContentTypes=[.json];panel.nameFieldStringValue="Master List.json"
        guard panel.runModal() == .OK,let url=panel.url else{return}
        do {try data.write(url);message("List exported")} catch {self.error=error.localizedDescription}
    }
    func importList(){
        let panel=NSOpenPanel()
        panel.allowedContentTypes=[.json]
        guard panel.runModal() == .OK,let url=panel.url else{return}
        do {
            let (merged,n)=data.merge(try ListFile.read(url))
            guard n>0 else { message("List already up to date");return }
            let alert=NSAlert()
            alert.messageText="Add or update \(n) task\(n==1 ? "" : "s")?"
            alert.informativeText="The newest edit wins. Other tasks stay on your list."
            alert.addButton(withTitle:"Import");alert.addButton(withTitle:"Cancel")
            if alert.runModal() == .alertFirstButtonReturn,commit(merged) {search(false);message("List imported")}
        } catch { self.error="Choose a valid Master List JSON file." }
    }
    var header: some View {
        HStack(spacing:14){
            artwork("dash").resizable().frame(width:82,height:73.8).padding(.leading,-5).accessibilityHidden(true)
            HStack(spacing:6) {
                Text("Master")
                Text("List").overlay(alignment:.bottom) {
                    artwork("swoop").resizable().frame(width:79,height:9).offset(x:2,y:5).accessibilityHidden(true)
                }
            }.font(.system(size:46,weight:.bold)).tracking(-2.1)
            Spacer()
            Button{search(!searching)} label:{Image(systemName:"magnifyingglass").frame(width:32,height:36).contentShape(Rectangle())}
                .help("Search tasks (⌘F)").accessibilityLabel("Search tasks")
            Menu {
                Text("Saved on this Mac")
                Button("Export list…",action:exportList)
                Button("Import list…",action:importList)
                Divider()
                ForEach(InfoPanel.allCases){panel in
                    Button(panel.rawValue + "…"){ infoPanel=panel }
                }
            } label:{ Image(systemName:"ellipsis").frame(width:32,height:36).contentShape(Rectangle()) }
            .accessibilityLabel("More options").menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        }.font(.system(size:19,weight:.medium)).padding(.bottom,29)
    }
    var entry:some View {
        HStack(spacing:14){
            TextField("Add a task…",text:$draft).font(.system(size:18)).textFieldStyle(.plain)
                .focused($focus,equals:.draft).onSubmit(add)
            PriorityMenu(value:priority,arrow:true) {priority=$0;focus = .draft}
            Button(action:add){
                Image(systemName:"plus").font(.system(size:21,weight:.medium)).foregroundColor(.white)
                    .frame(width:44,height:44).background(blue,in:RoundedRectangle(cornerRadius:12))
            }.help("Add task (Return)").accessibilityLabel("Add task")
        }.padding(11).padding(.leading,11)
        .background(RoundedRectangle(cornerRadius:16).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius:16).stroke(focus == .draft ? Color(0x96abff):Color(0xdfdfd9)))
    }
    func count(_ n:Int)->some View{
        Text("\(n)").font(.system(size:13,weight:.medium)).foregroundColor(muted)
            .monospacedDigit()
    }
    func row(_ t:Item)->some View{
        TaskRow(item:t,toggle:{toggle(t)},edit:{editing=t},priority:{p in change(t.id){$0.priority=p}})
            .contextMenu {
                Button("Edit…"){editing=t}
                Button(t.completed == nil ? "Complete":"Restore"){toggle(t)}
                Divider()
                Button("Delete",role:.destructive){remove(t)}
            }
    }
    func content(_ active:[Item],_ done:[Item]) -> some View {
        LazyVStack(alignment:.leading,spacing:0) {
            HStack(spacing:9){
                Text("To do").font(.system(size:19,weight:.semibold)).tracking(-0.5)
                count(active.count)
                Spacer()
                Menu {
                    ForEach(["Priority","Newest first"],id:\.self){ mode in
                        Button {var next=data;next.sort=mode;commit(next)} label:{
                            if data.sort==mode{Label(mode,systemImage:"checkmark")}else{Text(mode)}
                        }
                    }
                } label:{
                    HStack(spacing:7){
                        
                        Text(data.sort)
                        Image(systemName:"chevron.down").font(.system(size:10,weight:.semibold))
                    }.font(.system(size:14,weight:.medium)).foregroundColor(muted)
                }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().help("Sort tasks")
            }.frame(height:34).padding(.bottom,5).padding(.horizontal,2)
            ForEach(active){t in row(t)}
            if active.isEmpty && (query.cleaned.isEmpty || done.isEmpty) {
                VStack(spacing:7){
                    artwork("plane").resizable().frame(width:158,height:79).padding(.bottom,8).accessibilityHidden(true)
                    Text(!query.cleaned.isEmpty ? "No matches":done.isEmpty ? "Your list is clear":"All caught up!")
                        .font(.system(size:19,weight:.semibold))
                    Text(!query.cleaned.isEmpty ? "Try a different search.":done.isEmpty ? "Type a task above and press Return to add it.":"Everything on your list is done.")
                        .font(.system(size:15)).foregroundColor(muted)
                }.frame(maxWidth:.infinity).padding(.top,55).padding(.bottom,64)
                rule.frame(height:1)
            }
            if !done.isEmpty {
                Button {withAnimation(reduced ? nil:.easeOut(duration:0.18)){expanded.toggle()}} label:{
                    HStack(spacing:10){
                        Image(systemName:"chevron.right").font(.system(size:12,weight:.semibold)).rotationEffect(.degrees(expanded ? 90 : 0))
                        Text("Completed").font(.system(size:17,weight:.semibold))
                        count(done.count)
                    }.foregroundColor(muted).padding(.horizontal,5).padding(.vertical,7)
                }.padding(.top,23)
                if expanded {ForEach(done){t in row(t)}}
            }
        }
    }
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment:.leading,spacing:0){
                    Color.clear.frame(height:1).id("start")
                    header.padding(.top,35)
                    if searching {
                        HStack {
                            Image(systemName:"magnifyingglass")
                            TextField("Search all tasks",text:$query).textFieldStyle(.plain).focused($focus,equals:.search)
                                .onChange(of:query){new in expanded = !new.isEmpty}
                            Button {search(false)} label:{Image(systemName:"xmark")}
                        }.font(.system(size:16)).padding(.horizontal,6).frame(height:42)
                        rule.frame(height:1).padding(.bottom,21)
                    }
                    entry.padding(.bottom,35)
                    content(data.rows(false,query.cleaned),data.rows(true,query.cleaned))
                }.frame(maxWidth:708).padding(.horizontal,32).padding(.bottom,95).frame(maxWidth:.infinity)
            }.onReceive(NotificationCenter.default.publisher(for:Notification.Name("masterCommand"))){ note in
                guard editing==nil, infoPanel==nil else{return}
                if let panel=note.object as? InfoPanel {infoPanel=panel;return}
                switch note.object as? String {
                case "draft":proxy.scrollTo("start",anchor:.top);search(false)
                case "search":proxy.scrollTo("start",anchor:.top);search(true)
                case "export":exportList()
                case "import":importList()
                default:break
                }
            }
        }.background(paper.ignoresSafeArea()).buttonStyle(.plain).foregroundColor(ink)
        .frame(minWidth:500,minHeight:410)
        .onAppear {load()}
        .onExitCommand {if searching{search(false)}else{focus=nil}}
        .overlay(alignment:.bottom){
            if !notice.isEmpty {
                HStack(spacing:18) {
                    Text(notice)
                    if let action=revert {
                        Button("Undo"){notice="";revert=nil;action()}.buttonStyle(.plain).foregroundColor(Color(0xbbceff)).fontWeight(.semibold)
                    }
                }.font(.system(size:15)).foregroundColor(.white).padding(.horizontal,19).padding(.vertical,14)
                    .background(ink,in:RoundedRectangle(cornerRadius:14)).padding(.bottom,25)
            }
        }
        .sheet(item:$infoPanel){ section in InfoSheet(panel:section) }
        .sheet(item:$editing){ task in
            EditTask(item:task,save:{edited in
                editing=nil
                change(edited.id){$0.text=edited.text.cleaned;$0.priority=edited.priority}
            },remove:{remove(task)})
        }
        .alert("Master List",isPresented:Binding(get:{error != nil},set:{if !$0 {error=nil}})){
            Button("OK"){error=nil}
        } message:{Text(error ?? "")}
    }
}
